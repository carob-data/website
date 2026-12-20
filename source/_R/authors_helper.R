# Shared author / contributor resolution helpers for Carob website pages
# Used by both contributors.rmd and done.rmd so counts and filtered dataset lists always match.

norm_ascii <- function(x) {
	s <- iconv(x, from = "UTF-8", to = "ASCII//TRANSLIT")
	s[is.na(s)] <- x[is.na(s)]
	tolower(trimws(gsub("\\s+", " ", gsub("[^a-zA-Z0-9 ]+", " ", s))))
}

clean_orcid_vec <- function(x) {
	x <- trimws(as.character(x))
	x[is.na(x) | !nzchar(x) | tolower(x) == "na"] <- ""
	m <- regexpr("([0-9]{4}-){3}[0-9]{3}[0-9X]", toupper(x))
	out <- rep("", length(x))
	ok <- m > 0
	if (any(ok)) out[ok] <- regmatches(toupper(x), m)
	out
}

format_first_last <- function(canon_name) {
	sub("^([^,]+),\\s*(.+)$", "\\2 \\1", canon_name)
}

load_author_index <- function(misc_path) {
	aut_tbl <- read.csv(file.path(misc_path, "authors.csv"), stringsAsFactors = FALSE, encoding = "UTF-8")
	ign_tbl <- read.csv(file.path(misc_path, "authors_ignore.csv"), stringsAsFactors = FALSE, encoding = "UTF-8")

	exact_map <- setNames(aut_tbl$name, aut_tbl$name)
	syn_keys <- character(0)
	syn_vals <- character(0)
	has_syn <- which(nzchar(aut_tbl$synonyms))
	for (k in has_syn) {
		sv <- trimws(strsplit(aut_tbl$synonyms[k], ";", fixed = TRUE)[[1]])
		sv <- sv[nzchar(sv)]
		if (length(sv) > 0) {
			syn_keys <- c(syn_keys, sv)
			syn_vals <- c(syn_vals, rep(aut_tbl$name[k], length(sv)))
		}
	}
	if (length(syn_keys) > 0) {
		exact_map <- c(exact_map, setNames(syn_vals, syn_keys))
		exact_map <- exact_map[!duplicated(names(exact_map))]
	}

	nm_keys <- norm_ascii(names(exact_map))
	nm_pairs <- unique(data.frame(k = nm_keys, v = unname(exact_map), stringsAsFactors = FALSE))
	dup_k <- unique(nm_pairs$k[duplicated(nm_pairs$k)])
	nm_pairs <- nm_pairs[!(nm_pairs$k %in% dup_k) & nzchar(nm_pairs$k), ]
	norm_map <- setNames(nm_pairs$v, nm_pairs$k)

	has_orc <- nzchar(aut_tbl$orcid)
	orcid_to_name <- setNames(aut_tbl$name[has_orc], aut_tbl$orcid[has_orc])
	name_to_orcid <- setNames(aut_tbl$orcid[has_orc], aut_tbl$name[has_orc])

	ign_exact <- trimws(ign_tbl$name)
	ign_norm <- unique(norm_ascii(ign_exact))

	list(
		aut_tbl = aut_tbl,
		exact_map = exact_map,
		norm_map = norm_map,
		orcid_to_name = orcid_to_name,
		name_to_orcid = name_to_orcid,
		ign_exact = ign_exact,
		ign_norm = ign_norm
	)
}

resolve_people_rows <- function(d, var, idx, orcid_var = NULL) {
	vals <- d[[var]]
	has_orc_col <- !is.null(orcid_var) && (orcid_var %in% names(d))
	orcs <- if (has_orc_col) d[[orcid_var]] else rep(NA_character_, nrow(d))

	rows <- lapply(seq_len(nrow(d)), \(i) {
		v <- vals[i]
		if (is.na(v) || !nzchar(trimws(v))) return(NULL)
		pv <- trimws(strsplit(v, ";", fixed = TRUE)[[1]])
		ov <- rep("", length(pv))
		if (has_orc_col && !is.na(orcs[i]) && nzchar(trimws(orcs[i]))) {
			ov_raw <- trimws(strsplit(orcs[i], ";", fixed = TRUE)[[1]])
			if (length(ov_raw) == length(pv)) ov <- clean_orcid_vec(ov_raw)
		}
		if (any(pv == "George, Mike, McCloy, Bede, O'Hara, Mark")) {
			j <- which(pv == "George, Mike, McCloy, Bede, O'Hara, Mark")
			pv <- c(pv[-j], "George, Mike", "McCloy, Bede", "O'Hara, Mark")
			ov <- c(ov[-j], "", "", "")
		}
		data.frame(id = i, raw = pv, orcid = ov, stringsAsFactors = FALSE)
	})
	p <- do.call(rbind, rows)
	if (is.null(p) || nrow(p) == 0) {
		return(list(
			pairs = data.frame(id = integer(0), canon = character(0), stringsAsFactors = FALSE),
			per_row = replicate(nrow(d), character(0), simplify = FALSE),
			unmatched = NULL
		))
	}
	p <- p[nzchar(p$raw), , drop = FALSE]

	# Drop ignored non-person entries
	raw_norm <- norm_ascii(p$raw)
	is_ign <- (p$raw %in% idx$ign_exact) | (raw_norm %in% idx$ign_norm) | grepl("not applicable", p$raw, ignore.case = TRUE)
	p <- p[!is_ign, , drop = FALSE]

	# 1) Exact match against canonical name or synonym
	res <- unname(idx$exact_map[p$raw])

	# 2) ASCII/punctuation-normalized match (also stripping Dr./Prof. titles)
	miss <- is.na(res)
	if (any(miss)) {
		s <- gsub("(^|,\\s*)(Dr|Prof)\\.\\s+", "\\1", p$raw[miss])
		res[miss] <- unname(idx$norm_map[norm_ascii(s)])
	}

	# 3) Reversed "First Last" -> "Last, First" normalized match
	miss <- is.na(res)
	if (any(miss)) {
		s <- p$raw[miss]
		no_comma <- !grepl(",", s, fixed = TRUE)
		if (any(no_comma)) {
			parts <- strsplit(s[no_comma], " \\s*(?=[^ ]+$)", perl = TRUE)
			rev_s <- vapply(parts, \(w) paste0(rev(w), collapse = ", "), character(1))
			res[which(miss)[no_comma]] <- unname(idx$norm_map[norm_ascii(rev_s)])
		}
	}

	# 4) ORCID fallback for unmatched spelling variants (only when name itself didn't match)
	miss <- is.na(res)
	if (any(miss & nzchar(p$orcid))) {
		k <- which(miss & nzchar(p$orcid))
		orc_hit <- unname(idx$orcid_to_name[p$orcid[k]])
		ok <- !is.na(orc_hit)
		if (any(ok)) res[k[ok]] <- orc_hit[ok]
	}

	# Collect any remaining unmatched entries for maintenance review
	unmatched_idx <- which(is.na(res))
	unmatched_df <- NULL
	if (length(unmatched_idx) > 0) {
		um_raw <- p$raw[unmatched_idx]
		um_orc <- p$orcid[unmatched_idx]
		um_tab <- as.data.frame(table(raw = um_raw), stringsAsFactors = FALSE)
		um_tab$orcid <- vapply(um_tab$raw, \(r) {
			os <- unique(um_orc[um_raw == r & nzchar(um_orc)])
			paste(os, collapse = "; ")
		}, character(1))
		um_tab$suggested <- vapply(um_tab$raw, \(r) {
			dists <- utils::adist(norm_ascii(r), norm_ascii(idx$aut_tbl$name))
			idx$aut_tbl$name[which.min(dists)]
		}, character(1))
		um_tab$field <- var
		unmatched_df <- um_tab
		res[unmatched_idx] <- p$raw[unmatched_idx]
	}

	p$canon <- res
	pairs <- unique(p[, c("id", "canon")])

	per_row <- vector("list", nrow(d))
	for (i in seq_len(nrow(d))) per_row[[i]] <- character(0)
	sp <- split(pairs$canon, pairs$id)
	for (k in names(sp)) per_row[[as.integer(k)]] <- sp[[k]]

	list(pairs = pairs, per_row = per_row, unmatched = unmatched_df)
}
