# Standing rules for Claude Code

Read this file at the start of every session.

## About the project
- BUAN 314-370 course project: "San Diego City Efficiency", an exploratory data analysis in R of San Diego "Get It Done" service requests.
- The owner, Conrad Baumgartner, is not a programmer. Claude writes and runs the code and explains results in plain language.
- The work must be fully reproducible from `data/raw/` with one master script.

## Ask first
- Ask before installing anything, changing settings, or creating, moving or deleting files outside this folder.
- Ask before deleting or overwriting any file inside this folder that Claude did not create in the current session.

## Data
- Never edit, rename or overwrite anything in `data/raw/`. Scripts read from it only.
- Scripts write analysis-ready data to `data/processed/`, tables to `output/tables/`, figures to `output/figures/`.
- Use paths relative to the project folder. Never hard-code a path to one computer.
- Do not publish request descriptions, street addresses or anything that could identify a person.

## Scripts
- Scripts live in `scripts/` and are numbered in run order: `01_...R`, `02_...R`, and so on.
- One master script (`scripts/00_run_all.R`) runs them all in order. Every output must be produced by a script, never by hand.
- Set a random seed wherever randomness is used.
- Use `scratch/` for quick trials; it is ignored by Git and nothing there may be relied on.

## Documentation (keep it current, in the same session as the work)
- `documentation/wrangling_log.md`: one row per cleaning step.
- `documentation/codebook.md`: one row per variable in the processed data.
- `documentation/prompt_log.md`: log every prompt automatically, without being asked. After each request from the owner (and each request relayed from another Claude session on the owner's behalf), append one row before finishing the turn: next number, date, tool / model, what was asked (short summary), what came back, what the owner kept or changed (fill in later if unknown), and files affected. Never skip a prompt, and never edit or delete earlier rows except to fill in "what I kept or changed".
- `documentation/data_provenance.md` and `documentation/data_audit.md`: update when data is added or re-downloaded.

## Git
- Never commit passwords, API keys or tokens.
- Never commit a file over 50 MB. Before every commit, check for large files (see `.githooks/pre-commit`) and add any to `.gitignore`.

## Interactive report
- `docs/index.html` is one hand-written HTML file. GitHub Pages serves the `docs/` folder.
