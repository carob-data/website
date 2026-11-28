Standard
========

Adhering to a **data standard** greatly improves data quality and makes data far easier to analyze, share, and reuse. A data standard consists of rules describing how data should be organized, including: (1) file format; (2) table structure; (3) accepted variable names; (4) accepted values for categorical variables; (5) plausible value ranges for numerical variables; (6) units of numerical variables; and (7) required data and metadata fields. 

It does not matter much which standard you use, as long as it is documented and available and reasonably complete such that your data can be interpreted by your future self and others without major effort or guesswork. It is also essential that you use tools to check your data for compliance with the standard.

*Carob* uses the `terminag <https://controvoc.github.io/terminag/>`__ controlled vocabulary for variable names, units, and acceptable (ranges of) values. It is defined in plain CSV tables available on the *terminag* `GitHub repository <https://github.com/controvoc/terminag>`__. You can browse the vocabulary online and check datasets for compliance with the *R* package `vocal <https://github.com/controvoc/vocal>`__ or the `terminag online checker <https://controvoc.github.io/terminag/check>`__.


Creating reusable datasets
--------------------------

*Carob* exists largely because fixing and harmonizing existing published datasets is difficult, time-consuming, and sometimes impossible when key information was never recorded. Many of the same problems appear repeatedly across thousands of datasets: missing units, ambiguous dates, treatments hidden behind unexplained codes, missing coordinates, or constant management practices left only in a paper's Methods section.

If you are designing a new experiment or survey — or preparing an existing dataset for publication — following the guidelines below will make your data much easier to analyze now and far more valuable for reuse later.


File format and table structure
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

* **Use open, plain formats**: publish either one or more UTF-8 ``.csv`` files or a single ``.xlsx`` workbook. Avoid software-specific formats (such as Stata ``.dta``, SPSS ``.sav``, or R ``.RData``), and never publish tabular data only inside PDF or Word documents.
* **Keep tables rectangular and "tidy"**: each file or sheet should be a simple rectangle with one variable per column, one observation (plot, replicate, sample, or household) per row, and one value per cell (see Wickham's `"tidy data" <https://vita.had.co.nz/papers/tidy-data.pdf>`__).
* **Avoid spreadsheet formatting traps**: never merge cells, never encode information using cell colors, bolding, or footnotes inside data cells, and do not place summary rows (such as "Mean", "Total", "LSD", or "CV%") at the bottom of a data table (use another sheet if you must have these).
* **Keep raw observations**: publish plot- or replicate-level data rather than only treatment means, and do not mix measured observations with modeled or simulated outputs. Use a seperate sheet/file for modeled data if you want to include these.
* **Use separate linked tables when needed**: if variables are measured repeatedly over time (e.g. weekly plant height, LAI, or split fertilizer applications), keep them in a separate "long" table linked by a plot or unit ID plus ``date`` (or ``DAP``/``DAE``) rather than dropping dates or encoding dates inside column headers. Similarly, keep daily or hourly weather station data in a separate table linked by ``station_id``.


Variable names, units, and data dictionary
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

* **Use short, clear variable names** — ideally adopting `terminag <https://controvoc.github.io/terminag/>`__ names from the start; or another controlled vocabulary — and always include a companion data dictionary (a separate ``.csv`` file or Excel sheet) giving each variable's full description, unit, measurement method, and the meaning of every code. (It is also acceptable to include short name, description, and unit as three clearly structured header rows, without merged cells.)
* **Keep numeric columns purely numeric**: do not put units (``"120 kg/ha"``), qualifiers (``"<0.1"``), or text notes inside numeric cells. Use empty cells or ``NA`` consistently for missing values rather than ad-hoc markers like ``"-"``, ``"nd"``, ``"n/a"``, or ``-999``.
* **Do not confuse zero with missing**: a control treatment with no fertilizer applied is ``0``, not blank or ``NA``. Reserve ``NA`` strictly for values that were not measured or are unknown.
* **State units and denominators explicitly**:

  * **Yield and biomass**: report in ``kg/ha`` (or clearly state ``t/ha``). If you report weights per plot or per plant, also include the harvested plot area or plant density so per-hectare values can be computed. 
  * Always specify the moisture basis — whether the weight is dry matter or fresh weight, and at what moisture percentage (e.g. 14% grain moisture).
  * **Fertilizers**: clearly state whether phosphorus and potassium rates are reported as **elemental P and K** or as oxides (**P2O5** and **K2O**). When reporting commercial fertilizer products (e.g. DAP, urea, NPK blends), state the exact nutrient formulation (e.g. 17-17-17).
  * **Soil properties**: record the sampling depth (``depth_top`` and ``depth_bottom``) and laboratory extraction method (e.g. Mehlich-3, Olsen, Bray-1) alongside the values.
  * **Prices and economic data**: always include the ``currency`` and unit (e.g. per kg or per ha) whenever prices, costs, or revenues are reported.


Treatments and management
~~~~~~~~~~~~~~~~~~~~~~~~~

* **Make treatments self-explanatory**: in experiments, treatments are often labeled with a code (``T1``, ``T2``) or a broad label such as ``"conservation agriculture"``, ``"conventional"``, ``"improved"``, or ``"farmer practice"``. Those labels are useful as a summary, but they cannot be interpreted outside the local context of the study. Always include separate columns for every experimental factor (e.g. ``N_fertilizer``, ``P_fertilizer``, ``variety``, ``land_prep_method``, ``previous_crop_residue_management``, ``irrigated``, ``row_spacing``).
* **Include constants, not just variables that varied**: management practices applied uniformly across all plots — such as a blanket basal fertilizer dose, irrigation, planting date, variety, or previous crop — are frequently omitted from the data file and mentioned only in a paper's Methods section. Include them as columns or in a companion trial-metadata table: what is constant in one experiment becomes an essential explanatory variable when datasets are combined.
* **Handle intercrops explicitly**: identify every crop in an intercropping system and report component-crop yields and management separately (linked by ``plot_id``) rather than combining crops into one ambiguous value or reporting only price-scaled "equivalent yields".


Space and time
~~~~~~~~~~~~~~

* **Georeference accurately**: always include ``country``, official administrative subdivisions (``adm1``, ``adm2``, ``adm3``), and specific place names (villages, farms, research stations) in ``location`` or ``site``. Provide coordinates as **decimal degrees** (WGS84 ``longitude`` and ``latitude``). Before publishing, plot your coordinates on a map — swapped latitude/longitude and missing minus signs (Southern or Western hemispheres) are among the most common errors in published datasets. If coordinates are blurred for privacy or represent an administrative center rather than an exact field, state that explicitly and record the approximate uncertainty (``geo_uncertainty`` in meters).
* **Use unambiguous dates**: format dates using ISO 8601 (``YYYY-MM-DD``, or ``YYYY-MM`` / ``YYYY`` when only month or year is known). Avoid formats like ``06/11/2022`` (ambiguous between June 11 and November 6), raw Excel serial numbers, or unanchored season labels like ``"Season A"`` without the calendar year.


Core variables to include
~~~~~~~~~~~~~~~~~~~~~~~~~

Most agricultural field datasets should include the following core information (using ``terminag`` variable names where possible) so they can be meaningfully combined with other studies:

* **Location**: ``country``, ``adm1`` (first-level administrative unit), ``adm2`` (second-level administrative unit), ``location`` (or ``site``), ``longitude``, ``latitude``, and ``geo_uncertainty`` (if approximate)
* **Time**: ``planting_date`` and ``harvest_date`` (or ``maturity_date``)
* **Crop and genetics**: ``crop``, ``variety`` (and ``intercrops`` / ``crop_rotation`` where relevant)
* **Inputs and management**: ``N_fertilizer``, ``P_fertilizer``, ``K_fertilizer`` (plus other nutrients, organic amendments, or lime), ``fertilizer_type``, ``irrigated``, ``on_farm``, ``plant_density`` (or row/plant spacing), and ``land_prep_method``
* **Harvested output**: ``yield`` (or ``yield_fresh`` / ``yield_dry``), ``yield_part``, ``yield_moisture``, and residue or total biomass when measured
* **Soil**: ``soil_sand``, ``soil_silt``, ``soil_clay``, ``soil_SOC``, ``soil_pH``, and plant-available N, P, and K (with sampling depth and extraction method)

Even when several of these values are constant across an entire trial, include them in the main table or in a linked trial-metadata table.


Metadata, validation, and publishing
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

* **Publish in an open repository**: deposit the dataset in a repository that assigns a persistent identifier (DOI or Handle, such as Dataverse, Zenodo, or Dryad) under a clear open license (such as `CC BY 4.0 <https://creativecommons.org/licenses/by/4.0/>`__).
* **Document the study**: include a clear title, abstract, experimental or survey design, and a link to any associated publication (and cite the dataset DOI in the publication).
* **Validate before publishing**: check your tables for variable names, units, valid categorical terms, plausible numeric ranges, and date formats using the `terminag online checker <https://controvoc.github.io/terminag/check>`__, the *R* package `vocal <https://github.com/controvoc/vocal>`__, or ``carobiner::check_terms()``.
