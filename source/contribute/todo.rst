To-do list
==========

The table below lists datasets that do not have a complete script yet. Feel free to help out by picking one and completing its **draft script**. 

You can also look for other data sets, for example with the `Gardian <https://gardian.cgiar.org>`_ search engine. Before starting to work on a dataset, make sure that it has not already been `done <../data/done.html>`_. Since there can be a delay in updating what is shown on this website, before you start working on a dataset, you should also check with ``carobiner::on_github`` if it has already been done (and has been added to the github repo).

Each dataset has a draft script in ``scripts/_todo/<group>/`` that you should start with. The difficulty score is an estimate of the effort needed to finish the draft script, from 1 (easy) to 5 (hard). The estimate is based on the script's stated completion, open issues and number of data files.

When you check and finish a draft from ``scripts/_todo/``, follow the two-commit ``git mv`` workflow described under `working with drafts in _todo <./git.html#working-with-drafts-in-todo>`__ so that the script's change history is preserved in Git.

.. raw:: html

   <style>
   .carob-todo { font-size: 13px; }
   .carob-todo .dt-input { font-size: 13px; }
   .carob-todo table.dataTable th,
   .carob-todo table.dataTable td { padding: 4px 8px; }
   </style>
   <p id="todo-status">Loading the to-do list…</p>
   <div class="carob-todo" style="overflow-x:auto">
   <table id="todo-table" class="display" style="width:100%"></table>
   </div>
   <script src="https://code.jquery.com/jquery-3.7.1.js"></script>
   <script src="https://cdn.datatables.net/2.0.7/js/dataTables.js"></script>
   <link rel="stylesheet" href="https://cdn.datatables.net/2.0.7/css/dataTables.dataTables.css" />
   <script src="https://cdn.jsdelivr.net/npm/papaparse@5.4.1/papaparse.min.js"></script>
   <script>
   (function () {
     var CSV = "https://raw.githubusercontent.com/carob-data/carob/main/misc/todo/to-do.csv";
     var REPO = "https://github.com/carob-data/carob/blob/main/";
     function esc(s) {
       return String(s == null ? "" : s).replace(/[&<>"']/g, function (c) {
         return { "&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;" }[c];
       });
     }
     function uriHref(t) {
       t = String(t || "").trim();
       if (/^doi:/i.test(t)) return "https://doi.org/" + t.replace(/^doi:\s*/i, "");
       if (/^hdl:/i.test(t)) return "https://hdl.handle.net/" + t.replace(/^hdl:\s*/i, "");
       if (/^https?:\/\//i.test(t)) return t;
       return "";
     }
     function sourceOf(row) {
       var author = String(row.author || "").trim().replace(/,\s*$/, "");
       var year = String(row.year_pub || "").trim();
       if (author && year) return author + " (" + year + ")";
       if (author) return author;
       if (year) return "(" + year + ")";
       return "";
     }
     function scriptHref(path) {
       var p = String(path || "").trim().replace(/\\/g, "/").replace(/^\.\//, "");
       if (!p) return "";
       return REPO + p.split("/").map(encodeURIComponent).join("/");
     }
     function datasetCell(row) {
       var title = String(row.title || "").trim();
       var uri = String(row.uri || "").trim();
       var source = sourceOf(row);
       var html = esc(title);
       var href = uriHref(uri);
       if (href) html += " <a href=\"" + esc(href) + "\" target=\"_blank\" rel=\"noopener\">" + esc(uri) + "</a>";
       else if (uri) html += " " + esc(uri);
       if (source) html += (html ? ". " : "") + esc(source);
       var scriptUrl = scriptHref(row.script);	   
	   if (scriptUrl) html += (html ? ". " : "") + "<a href=\"" + esc(scriptUrl) + "\" target=\"_blank\" rel=\"noopener\" style=\"color: #990F2B;\"><strong>draft script</strong></a>";	   
	   
       return html;
     }
     function difficultyOf(v) {
       var s = String(v == null ? "" : v).trim();
       if (!s || s === "NA") return "";
       var n = parseInt(s, 10);
       return isFinite(n) ? n : "";
     }
     function isUnderReview(v) {
       var s = String(v == null ? "" : v).trim().toLowerCase();
       return s !== "" && s !== "false" && s !== "na" && s !== "0";
     }
     var status = document.getElementById("todo-status");
     fetch(CSV, { cache: "no-cache" }).then(function (r) {
       if (!r.ok) throw new Error("HTTP " + r.status);
       return r.text();
     }).then(function (text) {
       var parsed = Papa.parse(text.replace(/^\uFEFF/, "").trim(), { header: true, skipEmptyLines: true });
       var rows = (parsed.data || []).filter(function (row) {
         if (!row || !String(row.title || row.uri || "").trim()) return false;
         if (isUnderReview(row.PR != null ? row.PR : row.pr)) return false;
         return true;
       });
	   //status.textContent = rows.length.toLocaleString() + " datasets";
	   status.textContent = "";
       new DataTable("#todo-table", {
         data: rows,
         pageLength: 25,
         order: [],
         language: { lengthMenu: "Show _MENU_ items", infoFiltered: "" },
         columns: [
           { title: "Dataset", data: null, render: function (row) { return datasetCell(row); } },
           { title: "Difficulty", data: "difficulty", className: "dt-body-center", render: function (v, type) {
             var n = difficultyOf(v);
             if (type === "sort" || type === "type") return n === "" ? -1 : n;
             return n === "" ? "" : String(n);
           } },
           { title: "Provider", data: "provider", defaultContent: "" },
           { title: "Region", data: "region", defaultContent: "" },
           { title: "Crop", data: "crop", defaultContent: "" },
           { title: "Group", data: "group", defaultContent: "" }
         ]
       });
     }).catch(function (e) {
       status.innerHTML = "Could not load the to-do list (" + esc(e.message) + "). You can open it on <a href=\"https://carob-data.github.io/carob/\">GitHub</a>.";
     });
   })();
   </script>


This table is also available on `GitHub <https://carob-data.github.io/carob/>`_.
