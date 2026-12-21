# San Diego City Efficiency

**Conrad Baumgartner** | BUAN 314-370

An analysis, written in R, of how long the City of San Diego takes to close pothole, graffiti and streetlight requests sent through its "Get It Done" service in 2025.

| Report | Link |
|---|---|
| Static report (PDF) | [report/static_report.pdf](report/static_report.pdf), compiled in Overleaf from `report/static/` |
| Interactive report | [https://conbaum5.github.io/buan314-370-project-baumgartner/](https://conbaum5.github.io/buan314-370-project-baumgartner/) (GitHub Pages, from `docs/index.html`) |
| Presentation document | _[link to come]_ |

## Problem statements

**1. Descriptive.** San Diego's Chief Operating Officer needs to know where city repair service is slowest. Using every pothole, graffiti and streetlight "Get It Done" request submitted in 2025, with still-open requests counted as days open as of December 18, 2026, this study reports median days to close and the share of requests open more than 30 days. Results are broken out by community planning area, request type, report channel and month, so the COO can move crews to the areas that wait longest.

**2. Predictive.** When a new pothole, graffiti or streetlight request is submitted, the COO needs to know whether it will be slow. Using each "Get It Done" request submitted in 2025, with still-open requests counted as days open through December 18, 2026, and only what is known at submission (request type, council district, report channel, month submitted, and the number of open requests of the same type in the same community), this study predicts (a) how many days the request will take to close, judged by average error in days, and (b) whether it will stay open more than 30 days, judged by the share of slow requests it catches. Slow requests flagged on day one can go to a supervisor right away, instead of after a month.

**3. Prescriptive.** Each week the COO decides which newly submitted requests get expedited handling. Using each 2025 request as one row, grouped by the week it was submitted, along with the predictive model's estimates, this study chooses which requests to expedite so that as few requests as possible citywide stay open more than 30 days. It assumes an expedited request closes within 7 days and every other request takes its predicted days to close. At most 5% of each week's new requests can be expedited, and every council district gets at least one. The result is fewer month-long waits without adding crews.

## How to run everything

You need only R and RStudio to start.

1. On this GitHub page, click **Code**, then **Download ZIP**, and unzip it.
2. Get the raw data, [`buan314_raw_data_2026-12-19.zip`](https://drive.google.com/file/d/1JKaBK6KrmLb0IwmhFJE-8ZLDPnz91n8x/view?usp=sharing) on Google Drive. It is shared privately: the instructor has access, and anyone else needs to ask the author for it. Unzip it and move its four data files into the project's `data/raw/` folder. See [The data](#the-data) for why a new download from the City will not work.
3. Open `buan314-370-project-baumgartner.Rproj` in RStudio.
4. In the RStudio console, run `install.packages("renv")`, then `renv::restore()`, and choose **1: Activate the project**. Restart R (**Session > Restart R**, if RStudio does not restart by itself), run `renv::restore()` again and answer **Y**. Check that `packageVersion("ggplot2")` shows 4.0.3. This installs the exact package versions this project used, and is needed only once. If renv says "already synchronized" before the restart, it only found packages elsewhere on your computer, and the second `renv::restore()` installs them for the project. If renv later says the project is "out-of-sync", you can ignore it.
5. Run `source("scripts/00_run_all.R")`. It reports each step as it finishes and ends with **RUN COMPLETE** or **RUN STOPPED**. `output/` already holds the author's results from GitHub, and a full run replaces them, so check that `output/tables/run_status.txt` says RUN COMPLETE before you use them.

**Expected run time:** about 2 to 3 minutes. The last full run took 2 min 14 s on an Apple M1 Mac, with the data already in place.

If a step fails, the master script stops, names the step, shows its message and records where it stopped in `output/tables/run_status.txt`. Everything the steps printed is saved in `output/run_all.log`.

## The data

- **Source:** [Get It Done requests](https://data.sandiego.gov/datasets/get-it-done-311/), published by the City of San Diego's Performance & Analytics Department. The project uses three data files (closed in 2025, closed in 2026, and open) and the data dictionary. A [map of city boundaries](https://data.sandiego.gov/datasets/gis-city-boundary/) from SanGIS is used to mark requests outside the city.
- **License:** Open Data Commons Public Domain Dedication and Licence (ODC PDDL). Downloading also accepts the City's [Terms of Use](https://data.sandiego.gov/help/guides/terms/).
- **Version used:** the files downloaded on December 19, 2026. [documentation/data_provenance.md](documentation/data_provenance.md) lists their addresses, sizes and MD5 checksums (fingerprints that change if a file changes).
- **Why you need the project's copy:** the City replaces its files every day and had already replaced these by December 20, 2026. The cleaning script checks exact counts, so it stops on newer files. Both the download script and the master script compare your files with the recorded checksums.
- **Downloading from the City:** `scripts/01_download_data.R` downloads any file missing from `data/raw/`, about 300 MB in all. If the City's files are newer than the project's, it stops and says why. It leaves the recorded checksums in `documentation/data_provenance.md` unchanged and lists the new ones in `output/tables/download_check.csv`. To try again, put the project's copy in `data/raw/`, replacing the downloaded files, and run step 5 again.
- **Why the project's copy is shared privately:** the data files contain street addresses and free-text descriptions, so the [zip file on Google Drive](https://drive.google.com/file/d/1JKaBK6KrmLb0IwmhFJE-8ZLDPnz91n8x/view?usp=sharing) opens only for people the author has given access. The zip file holds the three data files, the boundary map and a note with their checksums.
- **Why the data is not on GitHub:** the three data files and everything in `data/processed/` contain street addresses or other location details, and two of the files are over 50 MB. The boundary map is left out because it lists the usernames of the people who edited it. The data dictionary is included.

## Software

| Software | Version used |
|---|---|
| R | 4.6.1 |
| RStudio | 2026.08.2+200 |
| dplyr | 1.2.1 |
| ggplot2 | 4.0.3 |
| jsonlite | 2.0.0 |
| ragg | 1.5.2 |
| readr | 2.2.0 |
| scales | 1.4.0 |

The last six are the packages the scripts load. The master script checks that they are installed and prints their versions.

- **`renv.lock`** records the version of R, of these six packages and of the 35 others they need. Step 4 above installs from it, using a dated copy of CRAN (November 7, 2026) that has all of these versions ready-built.
- **[documentation/software_versions.txt](documentation/software_versions.txt)** is a plain-text copy with instructions.
- **If step 4 does not work,** install the same versions without renv: `install.packages(c("dplyr", "ggplot2", "jsonlite", "ragg", "readr", "scales"), repos = "https://packagemanager.posit.co/cran/2026-11-07")`. This goes into your usual R library, so it can replace newer versions you already have.

## Folders

| Folder or file | What it holds |
|---|---|
| `data/raw/` | Files exactly as downloaded; never edited |
| `data/processed/` | Combined and cleaned data, written by the scripts |
| `scripts/` | The numbered scripts and the master script |
| `output/tables/` | Result tables, and the status, step times and file list of the last run |
| `output/figures/` | Figures for the reports |
| `documentation/` | Proposal, data provenance, audit, codebook, cleaning log, model pages and prompt log. `figure_review_images/` holds the old and new figures compared in the figure review, made once and not rebuilt by any script |
| `report/static_report.pdf` | The static report as compiled in Overleaf from `report/static/` |
| `report/static/` | The static report's LaTeX project for Overleaf: `main.tex`, one file per section in `sections/`, and `numbers.tex`, `tables/`, `figures/` and `references.bib`, which `16_report_inputs.R` writes from the results |
| `docs/` | The interactive report (`index.html`: hand-written, with its styling, script and data inside it; published at https://conbaum5.github.io/buan314-370-project-baumgartner/), its colors and its data (`data/page_data.json`, written by `17_page_data.R`, which also writes the same data and the text's numbers into `index.html`) |
| `presentation/` | The presentation document (still empty) |
| `renv.lock` | The exact R and package versions |
| `CLAUDE.md` | The project rules that Claude Code follows |

## Scripts

`scripts/00_run_all.R` runs these in order, each in a new R session. The times are from the last full run and are saved in `output/tables/run_log.csv`. Every file written is listed in `output/tables/run_files.csv`.

| Script | What it does | Reads | Writes | Seconds |
|---|---|---|---|---|
| `01_download_data.R` | Downloads any raw file that is missing, and records its size, checksum, rows and columns | The City's and SanGIS's websites | `data/raw/`, `documentation/data_provenance.md` (or `output/tables/download_check.csv` if the City's files are newer) | 7.6 |
| `02_combine_files.R` | Stacks the three raw data files into one table, keeping every row | Three data files in `data/raw/` | `data/processed/get_it_done_combined.rds` | 22.6 |
| `03_provenance_checks.R` | Measures facts about the raw files, such as date ranges and how many reports are inside the city | Data files and boundary map in `data/raw/`, the dashboard count in `documentation/data_provenance.md` | `output/tables/provenance_checks.csv`, `output/tables/dashboard_comparison.csv` | 7.9 |
| `04_audit.R` | Profiles every column and lists the problems found; fixes nothing | `data/processed/get_it_done_combined.rds`, data dictionary, boundary map | `documentation/data_audit.md` | 37.9 |
| `05_clean.R` | Applies the approved cleaning plan and stops if any count differs from it | `data/processed/get_it_done_combined.rds`, boundary map | `data/processed/get_it_done_clean.rds` | 19.3 |
| `06_codebook.R` | Writes the codebook, one row per variable | `data/processed/get_it_done_clean.rds`, data dictionary, boundary map, `documentation/codebook_labels.csv` | `documentation/codebook.md`, `output/tables/processed_data_shape.csv` | 1.6 |
| `07_validate.R` | Runs 34 tests on the cleaned data and stops if any fails | Both processed files, boundary map, `documentation/codebook.md`, `documentation/wrangling_log.md` | Nothing | 10.8 |
| `08_explore.R` | Makes the summary tables for the exploration questions, and the correlation matrix and heat map | Both processed files, `documentation/codebook_labels.csv`, `figure_style.R` | `eda_...` files in `output/tables/` and `output/figures/` | 11.5 |
| `09_export_csv.R` | Saves a CSV copy of the cleaned data for checking in a spreadsheet | `data/processed/get_it_done_clean.rds` | `data/processed/get_it_done_clean.csv` | 1.2 |
| `10_palette_sample.R` | Tests the project's colors for color-blind readers and saves them for the interactive report | `figure_style.R` | `palette_...` files in `output/tables/` and `output/figures/`, `docs/palette.css` | 1.2 |
| `11_figures.R` | Draws the five finished exploration figures | `data/processed/get_it_done_clean.rds`, `documentation/codebook_labels.csv`, `figure_style.R` | `fig03` to `fig12` files in `output/figures/` and `output/tables/` | 3.1 |
| `12_candidate_predictors.R` | Measures the evidence for each possible predictor; fits nothing | `data/processed/get_it_done_clean.rds`, `documentation/codebook_labels.csv` | `candidate_predictor...` files in `output/tables/` | 1.4 |
| `13_model_days.R` | Fits the linear regression of days to close | `data/processed/get_it_done_clean.rds`, `figure_style.R` | `model_days...` files in `output/tables/` and `output/figures/`, `documentation/model_days.md` | 4.0 |
| `14_model_over30.R` | Fits the linear probability model of open more than 30 days | `data/processed/get_it_done_clean.rds`, `figure_style.R` | `model_over30...` files in `output/tables/` and `output/figures/`, `documentation/model_over30.md` | 1.4 |
| `15_model_cases.R` | Predicts three example cases with both models | `data/processed/get_it_done_clean.rds`, the two estimate tables in `output/tables/` | `output/tables/model_cases.csv`, `documentation/model_cases.md` | 0.7 |
| `16_report_inputs.R` | Builds what the static report takes from the results: every number in its text, its tables and fitted equations, its appendix tables, its bibliography and copies of its figures | `output/tables/`, `output/figures/`, `documentation/wrangling_log.md`, `documentation/codebook.md`, `documentation/software_versions.txt` | `report/static/numbers.tex`, `report/static/tables/`, `report/static/figures/`, `report/static/references.bib` | 0.3 |
| `17_page_data.R` | Builds the data for the interactive report: a summary for each view in `documentation/interactive_plan.md`, with codebook labels and no row per request | `data/processed/get_it_done_clean.rds`, `documentation/codebook_labels.csv`, `report/static/numbers.tex`, `docs/index.html` | `docs/data/page_data.json`; the data block and the text's numbers in `docs/index.html` | 1.0 |

Three other files have no number because they are not steps. `figure_style.R` sets the look and colors of every figure, and `functions_city_boundary.R` checks whether a location is inside the city. `record_versions.R` writes the version records, and should be run only on the computer that produced the results.

## AI-use statement

Artificial intelligence was used to assist with the project.

Every prompt given to Claude Code, and the files it changed, is recorded in [documentation/prompt_log.md](documentation/prompt_log.md).

## For contributors

`.githooks/pre-commit` blocks any commit that contains a file over 50 MB. In a new copy of the repository, turn it on once with `git config core.hooksPath .githooks`.
