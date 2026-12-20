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

_To be written once the scripts exist._ The plan: open the project folder in RStudio and run the master script in `scripts/`, which runs every numbered script in order.

## Folder layout

| Folder or file | What it holds |
|---|---|
| `README.md` | This page |
| `CLAUDE.md` | Standing rules Claude Code reads at the start of every session |
| `data/raw/` | Files exactly as downloaded; never edited |
| `data/processed/` | Analysis-ready files written by the scripts |
| `documentation/` | Proposal, data provenance, data audit, codebook, wrangling log, prompt log, postmortem |
| `scripts/` | Numbered scripts, run in order by one master script |
| `output/tables/` | Summary tables |
| `output/figures/` | Figures for the reports |
| `report/static/` | LaTeX source for Overleaf, and the compiled PDF |
| `presentation/` | Slides and the link to the recording |
| `docs/index.html` | The interactive report (served by GitHub Pages) |

## Large files

Git cannot ignore files by size. Files over 50 MB must not be committed; see the note at the top of `.gitignore` and the check in `.githooks/pre-commit`.
