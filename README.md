# San Diego City Efficiency

**Author:** Conrad Baumgartner
**Course:** BUAN 314-370

## What this is

An exploratory data analysis, written in R, of San Diego's "Get It Done" service requests (potholes, graffiti, streetlights and other request types). The project is built to be fully reproducible: anyone with R can rerun every step from the raw downloads to the final figures.

## Deliverables

| Deliverable | Link |
|---|---|
| Static report (PDF) | _[link to come]_ |
| Static report (Overleaf source) | _[link to come]_ |
| Interactive report (GitHub Pages) | _[link to come]_ |
| Presentation slides | _[link to come]_ |
| Presentation video recording | _[link to come]_ |
| Proposal | [documentation/proposal.md](documentation/proposal.md) |

## How to run it

1. Install [R](https://www.r-project.org/) and the R packages `readr`, `dplyr` and `jsonlite`.
2. Open the project folder in RStudio, or set it as the working directory in R.
3. Run `scripts/00_run_all.R`. In the R console: `source("scripts/00_run_all.R")`

This runs every numbered script in order, starting with the data download (about 300 MB the first time).

## Folder layout

| Folder or file | What it holds |
|---|---|
| `README.md` | This page |
| `CLAUDE.md` | Standing rules Claude Code reads at the start of every session |
| `data/raw/` | Files exactly as downloaded; never edited |
| `data/processed/` | Analysis-ready files written by the scripts |
| `documentation/` | Proposal, data provenance, data audit, codebook, wrangling log, prompt log, postmortem |
| `scripts/` | Numbered scripts, run in order by one master script; `figure_style.R` sets the look and colors of every figure |
| `output/tables/` | Summary tables |
| `output/figures/` | Figures for the reports |
| `report/static/` | LaTeX source for Overleaf, and the compiled PDF |
| `presentation/` | Slides and the link to the recording |
| `docs/index.html` | The interactive report (served by GitHub Pages) |
| `docs/palette.css` | The project's colors for the interactive report, written by `scripts/10_palette_sample.R` |

## Data and reproducibility

- **Source:** the raw data are the City of San Diego's [Get It Done files](https://data.sandiego.gov/datasets/get-it-done-311/). A map of city boundaries, used for one check, comes from SanGIS through the [City's catalog](https://data.sandiego.gov/datasets/gis-city-boundary/).
- **Download:** `scripts/01_download_data.R` downloads all of these files into `data/raw/`.
- **The data change:** the City updates the Get It Done files daily, so a new download will usually differ from the copy this project used, and results may differ slightly.
- **Version used:** [documentation/data_provenance.md](documentation/data_provenance.md) records the exact version: download times, file sizes, MD5 checksums (fingerprints that change if a file changes) and the server's last-updated dates.
- **Checking your copy:** when the script downloads a file, it compares the checksum with the recorded one and tells you if your file is different. It then updates the file table in your copy of `data_provenance.md` to describe your download. The original record stays in this repository's history.
- **Not on GitHub:** the three raw data files and everything in `data/processed/` are kept off GitHub because they contain street addresses and free-text descriptions. Two of the raw files are also over 50 MB. The boundary map is left out because it lists the usernames of the people who edited it. The data dictionary is included.
- **Large files:** Git cannot ignore files by size, so `.githooks/pre-commit` blocks any commit that contains a file over 50 MB. In a new copy of the repository, turn it on once with `git config core.hooksPath .githooks`.
