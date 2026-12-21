# Postmortem evidence

Counted from the record only: `documentation/prompt_log.md` (rows 1 to 137), `documentation/wrangling_log.md` and the commit history (`git log`). "No record" means the record holds nothing for that cell. Prompt numbers are the row numbers of the prompt log. Dates are the prompt log's dates. Commit hashes are given where a commit matches the entry. Git shows commit dates in the Mac's local time, so commits for prompt-log rows dated 2026-12-21 show 2026-12-20.

## Summary table

| Task | (a) Prompts I gave | (b) Times I asked again or corrected | (c) Checkpoints failed on the first try | (d) Errors I caught | (e) Times sent back to an earlier part |
|---|---|---|---|---|---|
| Brainstorming research questions | no record | no record | no record | no record | no record |
| Refining the problem statements | 3 | no record | no record | no record | no record |
| Searching for data | no record | no record | no record | no record | no record |
| Checking data viability | no record | no record | no record | no record | no record |
| Collecting data and recording provenance | 12 | 1 | 1 | no record | no record |
| Cleaning and preprocessing | 8 | no record | no record | no record | 1 |
| Building the codebook | 6 | no record | 1 | no record | no record |
| Exploratory analysis | 12 | 2 | 1 | 1 | 1 |
| Prototyping the visualizations | 21 | no record | 2 | no record | 1 |
| The interactive HTML report | 20 | no record | 1 | no record | 1 |
| Regression models | 21 | 1 | 1 | no record | 1 |
| Version control and GitHub | 14 | 2 | no record | 1 | no record |
| The replication package | 8 | no record | 1 | no record | 1 |
| The static report in LaTeX | 9 | no record | 1 | no record | 1 |
| Preparing the presentation | 2 | no record | no record | no record | no record |
| Not tied to one task | 1 | no record | no record | no record | no record |
| **Total** | **137** | **6** | **10** | **2** | **7** |

## (a) Which prompts are counted for each task

Each prompt-log row is assigned to one task by its content. Rows that only ask what to fill in a form ("what do i put for these", sent with an attachment), short replies and questions are assigned to the task of the prompts next to them.

| Task | Prompt-log rows | Dates |
|---|---|---|
| Refining the problem statements | 9, 36, 37 | 2026-12-19 |
| Collecting data and recording provenance | 16, 17, 18, 19, 22, 23, 24, 25, 26, 27, 28, 29 | 2026-12-19 |
| Cleaning and preprocessing | 20, 21, 30, 31, 32, 33, 34, 35 | 2026-12-19 |
| Building the codebook | 38, 39, 40, 41, 42, 43 | 2026-12-19 |
| Exploratory analysis | 44 (2026-12-19); 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55 (2026-12-20) | 2026-12-19 to 2026-12-20 |
| Prototyping the visualizations | 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 83, 84, 86, 87, 88 | 2026-12-20 |
| The interactive HTML report | 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82 (2026-12-20); 127, 128, 129, 130, 131, 132, 133, 134, 135 (2026-12-21) | 2026-12-20 to 2026-12-21 |
| Regression models | 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109 | 2026-12-20 |
| Version control and GitHub | 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12, 13, 14, 15 | 2026-12-19 |
| The replication package | 110, 111, 113, 114, 115, 116, 117, 118 | 2026-12-20 |
| The static report in LaTeX | 119, 120, 121 (2026-12-20); 122, 123, 124, 125, 126, 136 (2026-12-21) | 2026-12-20 to 2026-12-21 |
| Preparing the presentation | 112 (2026-12-20), 137 (2026-12-21) | 2026-12-20 to 2026-12-21 |
| Not tied to one task | 85 ("Are you able to work on like more than 1 thing at a time?") | 2026-12-20 |

No prompt-log row covers brainstorming research questions, searching for data or checking data viability. Row 9 (2026-12-19, commit b04fdfe "Fill proposal with final problem statements and viability scorecard") is counted under refining the problem statements.

## (b) Times I asked again or corrected

Counted where my prompt corrects Claude's work or repeats an earlier request.

| Task | Row | Date | Log entry (quoted) | Commit |
|---|---|---|---|---|
| Version control and GitHub | 2 | 2026-12-19 | `| 2 | 2026-12-19 | "Conrad Baumgartner" | Corrected the author name | README.md, CLAUDE.md |` | 6593a81 |
| Version control and GitHub | 15 | 2026-12-19 | `| 15 | 2026-12-19 | "okay undo that undo again and make it word for word" | Reverted the undo, restoring the word-for-word log, and logged prompts 12 to 15 |` (repeats row 11, "yes word for word") | 5308b0d, 1789cd1, b1b0e6b |
| Collecting data and recording provenance | 26 | 2026-12-19 | `| 26 | 2026-12-19 | "lets deal with the rest of the unverified ones" | Proposed an answer for each of the 5 items still open; see row 27 |` (repeats row 22, "okay lets now deal with all the unverified things") | 98243e1 |
| Exploratory analysis | 53 | 2026-12-20 | `| 53 | 2026-12-20 | "now rerun the checkpoint" | Rechecked the four items of the exploration checkpoint (Prompt 51) against the saved files |` | 5ce12bf |
| Exploratory analysis | 55 | 2026-12-20 | `| 55 | 2026-12-20 | "remove that as well as anything else like that that says drafted by claude found within this project" | Removed the four notes crediting Claude from three documents; this log and the Git history are unchanged |` | c3edaec |
| Regression models | 101 | 2026-12-20 | `| 101 | 2026-12-20 | "delete the draft, and then condense that interpretation you just gave me into a smaller version, one thats much smaller" | Deleted the interpretation draft from the scratch folder; condensed interpretation given in chat only |` | 4181994 |

Not counted, so they can be checked:
- Rows 12 and 109 withdraw my own earlier request: row 12 (2026-12-19) "oops can you undo that"; row 109 (2026-12-20) "scratch that, actually dont include them in there. sorry".
- Rows 61, 75 and 130 apply an earlier prompt to further figures: row 61 (2026-12-20) "are you able to just repeat that prompt for all of the other findings…"; row 75 (2026-12-20) "repeat that same prompt for all the others…"; row 130 (2026-12-21) "Repeat the prompt for all the other figures".

## (c) Checkpoints and checks that failed on the first try

Counted where the record shows a checkpoint, check or test whose first result was not a pass.

| Task | Rows | Date | Log entries (quoted) | Commit |
|---|---|---|---|---|
| Collecting data and recording provenance | 22, 25, 26 | 2026-12-19 | Row 22: "updated the 8 UNVERIFIED items: 3 settled, 5 still open". Row 25: `"so all these things are done?" (sent with a screenshot of the Part 4 checkpoint)`. Row 26: `"lets deal with the rest of the unverified ones"`. | d18af82, f6086a0, 98243e1 |
| Building the codebook | 41, 42 | 2026-12-19 | Row 41: "Wrote and ran 33 checks: 30 passed, 2 failed (latitude and longitude, 12 requests outside the city) and 1 skipped (community)". Row 42: "Changed the stated range of latitude and longitude to allow marked outside-city requests; no data changed, and validation now passes". | b52dc3e, 802e44c |
| Exploratory analysis | 51, 52, 53 | 2026-12-20 | Prompt 51 (checkpoint) includes: `The "what I found" column is in your words…`. Row 52: `"fill out the what I found, …" | Filled in "What I found" for all 12 sub-questions…`. Row 53: `"now rerun the checkpoint"`. | f96ac26, 100ca13, 5ce12bf |
| Prototyping the visualizations | 69, 70 | 2026-12-20 | Row 69: "Reviewed all six saved figures against the four course questions and listed numbered problems". Row 70: "Fixed the five problems in Figures 3, 9, 11 and 12". | 33ffcd6, fce8bb4 |
| Prototyping the visualizations | 83, 84, 86 | 2026-12-20 | Row 83: "Checkpoint reviewed in the project's main chat". Row 84: `"yes, fix those three now" | Redrew the correlation heat map…`. Row 86: `"okay, what else from the checkpoint needs to get done?"`. | d1715e7 |
| Regression models | 105, 107, 108 | 2026-12-20 | Prompt 105 (checkpoint) includes: "you can explain any that came out the other way". Row 107: `"does it say i there why backlog and phone came out differently than expected"`. Row 108: `"Can you mention that somewhere" | Added to the model plan what the data show about the backlog, phone, public graffiti and District 6 results…`. | 7e1fc60, 0821d3f |
| The replication package | 115, 116 | 2026-12-20 | Row 115: "Downloaded a fresh copy from GitHub to a temporary folder and followed only the README; listed every problem found and fixed nothing". Row 116: `fix problems 2-7 while you wait. I will deal with number 1 | Fixed problems 2 to 7 from the fresh-copy test…`. | e0055a9, b9c1e4d |
| The static report in LaTeX | 123, 125 | 2026-12-21 | Row 123: "Checked every number in the report text, tables and equations against output/tables and the wrangling log…". Row 125: `fix it | Gave the three unsourced report numbers a source table written by a numbered script…`. | 06d6de7, ccd78ec |
| The interactive HTML report | 132, 133 | 2026-12-21 | Row 132: "Tables 1-4 and the two equations are still placeholders … (Figure 2's size legend runs past the right edge)". Row 133: `1 and 2 | Fixed problems 1 and 2 from the page check…`. | 266dc0e, a750036 |

No result is recorded for the checkpoint in Prompt 43 (row 43, 2026-12-19: "Checkpoint in the project's main chat; no files changed"), the checkpoint mentioned in row 14 (2026-12-19), or the checkpoint mentioned in rows 86 to 88 beyond what is quoted above.

## (d) Errors of Claude's that I caught

Counted where my own prompt points out the error. Errors that the record says Claude found itself are not counted. Examples: row 47, "Numbers rechecked afterwards: five descriptions corrected"; row 52, "Also corrected the Q10 interpretation".

| Task | Row | Date | Log entry (quoted) | Commit |
|---|---|---|---|---|
| Version control and GitHub | 2 | 2026-12-19 | `| 2 | 2026-12-19 | "Conrad Baumgartner" | Corrected the author name | README.md, CLAUDE.md |` | 6593a81 |
| Exploratory analysis | 55 | 2026-12-20 | `| 55 | 2026-12-20 | "remove that as well as anything else like that that says drafted by claude found within this project" | Removed the four notes crediting Claude from three documents; this log and the Git history are unchanged |` | c3edaec |

## (e) Times a task sent me back to an earlier part

Counted where work on a later task changed a decision, statement, data step or result of an earlier task.

| Task | Rows | Date | Earlier part changed | Log entry (quoted) | Commit |
|---|---|---|---|---|---|
| Cleaning and preprocessing | 35, 36, 37 | 2026-12-19 | Problem statements | Row 35: "Changed step 22 to option B: the models use all 66,558 requests". Row 36: "Changed the predictive problem statement and its "Data needed" entry to include open requests". Row 37: "Changed the descriptive problem statement to count open requests as of December 18, 2026, instead of on the download date". | 958cdbe, fefaecc, 1645e0c |
| Exploratory analysis | 50 | 2026-12-20 | Cleaning | Row 50: "Added cleaning step 23, a backlog of the same type in the same community, and kept the all-types backlog; updated the codebook, correlation matrix, heat map and scorecard wording". | ef9b841 |
| Prototyping the visualizations | 84 | 2026-12-20 | Exploratory analysis | Row 84: "Redrew the correlation heat map 6.5 inches wide with a finding as its title and each pair shown once, marked the pairs linked by definition, and added sub-question 13 to the exploration plan". | d1715e7 |
| Regression models | 92 | 2026-12-20 | Problem statements | Row 92: "Wrote the model plan with the five predictors, their baselines and an expectation for each, and updated the predictive problem statement to match". | 55f2b55 |
| The replication package | 116 | 2026-12-20 | Collecting data (download script) | Row 116: "…and the download script no longer rewrites the recorded checksums". | b9c1e4d |
| The static report in LaTeX | 125 | 2026-12-21 | Provenance, codebook and model scripts | Row 125: "Gave the three unsourced report numbers a source table written by a numbered script (dashboard_comparison.csv from 03, processed_data_shape.csv from 06, model_days_bands.csv and model_days_misses.csv from 13); the band edges are now computed, which changed five printed values". | ccd78ec |
| The interactive HTML report | 134, 136 | 2026-12-21 | Static report | Row 134: "put that address in the README's link table … and on the static report's title page in place of [link to come]". Row 136: "Replaced report/static_report.pdf with the PDF recompiled in Overleaf". | 3143004, a57df47 |

The wrangling log records the same change as row 50 in its row 24 (2026-12-20, `05_clean.R`): "Plan step 23: Added the number of requests of the same type already open in the same community".
