# Wrangling log

| Step | Date | Script | What was done | Why | Rows before | Rows after | Variables affected |
|---|---|---|---|---|---|---|---|
| 1 | 2026-12-19 | 02_combine_files.R | Stacked the three raw files (closed 2025, closed 2026, open) into one table and added `source_file` and `id_in_multiple_files`; no rows dropped | One table for analysis; the 41 requests that appear in two files (82 rows) are kept and marked so the owner can decide about them in the cleaning step | 378,673 + 400,181 + 86,183 = 865,037 | 865,037 | 2 added: `source_file`, `id_in_multiple_files`; the 23 original columns are unchanged |
| 2 | 2026-12-19 | 05_clean.R | Plan step 1: Kept only requests submitted in 2025 (475,065 rows removed) | Study period in the problem statement | 865,037 | 389,972 | None (rows only) |
| 3 | 2026-12-19 | 05_clean.R | Plan step 2: Kept five request types: Pothole, Graffiti - Public, Graffiti - Private, Graffiti - Code Enforcement, Street Light Maintenance (323,410 rows removed) | The pothole, graffiti and streetlight requests in the proposal | 389,972 | 66,562 | None (rows only) |
| 4 | 2026-12-19 | 05_clean.R | Plan step 3: For 4 requests listed in two files, kept the newer row (4 rows removed) | One row per request, showing its latest state | 66,562 | 66,558 | None (rows only) |
| 5 | 2026-12-19 | 05_clean.R | Plan step 4: Marked 7,610 referred requests; 0 rows removed | Results can be shown with and without them | 66,558 | 66,558 | 1 added: `was_referred` |
| 6 | 2026-12-19 | 05_clean.R | Plan step 5: Marked 9,613 duplicate reports (they have a parent ID); 0 rows removed | Results can be shown with and without them | 66,558 | 66,558 | 1 added: `is_duplicate_report` |
| 7 | 2026-12-19 | 05_clean.R | Plan step 6: Checked for requests closed before they were submitted: none in scope, 0 values changed | Safeguard if the files are downloaded again | 66,558 | 66,558 | None |
| 8 | 2026-12-19 | 05_clean.R | Plan step 7: Worked out days to close from the dates; 4 values differ from the published number by 1 day | One rule for every row | 66,558 | 66,558 | 1 added: `days_to_close` |
| 9 | 2026-12-19 | 05_clean.R | Plan step 8: Counted days for 4,807 open requests up to December 18, 2026 | Last day in the files | 66,558 | 66,558 | `days_to_close` |
| 10 | 2026-12-19 | 05_clean.R | Plan step 9: Kept 6,034 waits over 365 days; 0 values changed | Long waits are what the study looks for | 66,558 | 66,558 | None |
| 11 | 2026-12-19 | 05_clean.R | Plan step 10: Kept 2 rows with no location; the location stays missing | They still count citywide | 66,558 | 66,558 | None |
| 12 | 2026-12-19 | 05_clean.R | Plan step 11: Marked 12 requests outside the city boundary; 0 rows removed | Their locations look real | 66,558 | 66,558 | 1 added: `outside_city` |
| 13 | 2026-12-19 | 05_clean.R | Plan step 12: Kept 35 rows with no community and 18 with no council district; the values stay missing | They still count citywide | 66,558 | 66,558 | None |
| 14 | 2026-12-19 | 05_clean.R | Plan step 13: Left community names as published; 0 values changed | No name in scope is spelled two ways | 66,558 | 66,558 | None |
| 15 | 2026-12-19 | 05_clean.R | Plan step 14: Put CC Self Generate (3) and Email (1) into "Other" in a new column; 15 blanks stay missing | Groups too small to compare | 66,558 | 66,558 | 1 added: `channel_group` |
| 16 | 2026-12-19 | 05_clean.R | Plan step 15: Marked 12,076 crew-logged requests; 0 rows removed | Results can be shown with and without them | 66,558 | 66,558 | 1 added: `is_crew_reported` |
| 17 | 2026-12-19 | 05_clean.R | Plan step 16: Left untidy text alone; 0 values changed | It is only in columns removed in the next step | 66,558 | 66,558 | None |
| 18 | 2026-12-19 | 05_clean.R | Plan step 17: Removed 12 of the 25 combined-file columns and kept 13 | Personal information, or not needed | 66,558 | 66,558 | 12 removed: `sap_notification_number`, `case_record_type`, `service_name_detail`, `street_address`, `zipcode`, `comm_plan_code`, `park_name`, `referred`, `iamfloc`, `floc`, `public_description`, `id_in_multiple_files` |
| 19 | 2026-12-19 | 05_clean.R | Plan step 18: Renamed 10 columns | Clearer names | 66,558 | 66,558 | 10 renamed; old and new names are in `documentation/codebook.md` |
| 20 | 2026-12-19 | 05_clean.R | Plan step 19: Set the type of 11 columns; 0 values failed to convert | Everything was stored as text | 66,558 | 66,558 | 5 to dates or numbers, 6 to categories |
| 21 | 2026-12-19 | 05_clean.R | Plan step 20: Added the remaining 7 of the 13 new columns | Needed for the breakdowns and the models | 66,558 | 66,558 | 7 added: `open_over_30`, `is_open`, `repair_group`, `submit_date`, `submit_month`, `submit_weekday`, `submit_week` |
| 22 | 2026-12-19 | 05_clean.R | Plan step 21: Added the number of requests already open in the same community; 35 missing because they have no community | Backlog predictor named in the scorecard | 66,558 | 66,558 | 1 added: `backlog_at_submission` |
| 23 | 2026-12-19 | 05_clean.R | Plan step 22: Kept all rows for the models, including 4,807 open requests counted to December 18, 2026; 0 rows removed | The owner chose to include open requests | 66,558 | 66,558 | None |
| 24 | 2026-12-20 | 05_clean.R | Plan step 23: Added the number of requests of the same type already open in the same community; 35 missing because they have no community | The owner chose this so the scorecard's backlog numbers match a column in the data; the step 21 column is kept | 66,558 | 66,558 | 1 added: `backlog_same_type_at_submission` |
