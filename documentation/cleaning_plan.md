# Cleaning plan

**Approved and carried out on 2026-12-19** by `scripts/05_clean.R`. The owner approved every recommended option ("carry through with whatever your recommendation is"), then chose option B for step 22. Step 23 was added and approved on 2026-12-20.

- **In scope** means the 66,562 rows left after steps 1 and 2 (submitted in 2025, five request types). Counts are for those rows unless they say overall.
- Steps are in the order they ran. Each is logged in `documentation/wrangling_log.md`.
- The raw files and `data/processed/get_it_done_combined.rds` stay as they are. Cleaning writes new files.
- Counts come from `data/processed/get_it_done_combined.rds`.

## The plan

| # | Problem | Evidence | Options | Rows or values affected | Recommended, and why | My decision |
|---|---|---|---|---|---|---|
| 1 | **Which dates are in the study?** The files are grouped by closing year, so they hold requests from 2016 to 2026. | 389,972 of 865,037 rows were submitted in 2025 (`date_requested`). | **A.** Keep only requests submitted Jan 1 to Dec 31, 2025<br>**B.** Keep every year | **A.** Keeps 389,972; leaves out 475,065<br>**B.** Keeps all 865,037 | **A.** It is the period in your problem statement. | Approved: A (owner, 2026-12-19) |
| 2 | **Which request types count?** Your statement says pothole, graffiti and streetlight, but `service_name` has no plain "graffiti" value. | Submitted in 2025: Graffiti - Public 25,488; Pothole 18,302; Graffiti - Code Enforcement 9,493; Street Light Maintenance 8,497; Graffiti - Private 4,782. | **A.** Those five types<br>**B.** The five, plus park graffiti (3,600), park lighting (205), park potholes (116) and streetlight shields (17), found in `service_name_detail`<br>**C.** The five without Graffiti - Code Enforcement | **A.** 66,562 rows<br>**B.** 70,500 rows (3,938 more)<br>**C.** 57,069 rows (9,493 fewer) | **A.** It gives the 66,562 requests already in your proposal's scorecard. B mixes in park requests, which a different department handles. | Approved: A (owner, 2026-12-19) |
| 3 | **The same request ID in two files.** | 4 requests (8 rows) in scope; 41 requests (82 rows) overall. All 4 are streetlight requests marked Referred in the closed 2025 file, then listed again as closed in 2026 (1) or still open (3). | **A.** Keep the newer row of each<br>**B.** Keep both rows and mark them<br>**C.** Drop both rows | **A.** Removes 4 rows<br>**B.** Removes 0; marks 8<br>**C.** Removes 8 rows | **A.** One row should be one request, and the newer row shows where it stands now. | Approved: A (owner, 2026-12-19) |
| 4 | **Referred requests.** The City passed these to someone else. Their closing date is the day they were referred, not the day anything was fixed. | 7,614 rows with status Referred (7,610 after step 3). Over 30 days: 8.9%, against 27.0% for all requests. | **A.** Keep and mark with a yes/no column<br>**B.** Keep the row, mark days to close as missing<br>**C.** Drop the row | **A.** Removes 0; marks 7,610<br>**B.** Removes 0; blanks 7,610 values<br>**C.** Removes 7,610 rows | **A.** Your statement says "every" request. With the mark, you can show results with and without them. | Approved: A (owner, 2026-12-19) |
| 5 | **Duplicate reports.** There is no "Duplicate" status. A filled-in parent ID means the City linked the report to an earlier request for the same problem. | 9,614 rows have a parent ID (9,613 after step 3). Over 30 days: 57.9%, against 21.7% for the rest. | **A.** Keep and mark with a yes/no column<br>**B.** Keep the row, mark days to close as missing<br>**C.** Drop the row, keeping only the original request | **A.** Removes 0; marks 9,613<br>**B.** Removes 0; blanks 9,613 values<br>**C.** Removes 9,613 rows | **A.** Each is a real request someone sent in. But one slow problem can count several times, so show the main results with and without them. | Approved: A (owner, 2026-12-19) |
| 6 | **Closed before submitted** (impossible). | 0 in scope; 10 overall. The 3 submitted after their file's closing year are among those 10. | **A.** Keep the row, mark the closing date and days to close as missing<br>**B.** Drop the row | **A.** 0 rows in scope<br>**B.** 0 rows in scope | **A.** It changes nothing today, but protects you if the files are downloaded again. | Approved: A (owner, 2026-12-19) |
| 7 | **Which days to close to use?** The City's published number does not always match the dates. | In scope, 4 rows differ by 1 day and none by more. The 946 larger mismatches in the open file are all outside the scope. | **A.** Work it out from the dates, and keep the published number as a check<br>**B.** Use the published number<br>**C.** Keep the row, mark the 4 values as missing<br>**D.** Drop the 4 rows | **A.** Changes 4 values by 1 day<br>**B.** Changes 0<br>**C.** Blanks 4 values<br>**D.** Removes 4 rows | **A.** One rule for every row, which you can explain. No request crosses the 30-day line either way. | Approved: A (owner, 2026-12-19) |
| 8 | **The date used to count days for open requests.** Your statement says "the download date". | 4,807 open requests in scope. The files were downloaded Dec 19, 2026, but their last day of data is Dec 18. The City's own count also stops at Dec 18. | **A.** Dec 18, 2026, the last day in the files<br>**B.** Dec 19, 2026, the day of the download | **A.** Matches the published number for all 4,807<br>**B.** Adds 1 day to all 4,807 | **A.** It is as far as the data goes. You would change "on the download date" to "as of December 18, 2026". The share over 30 days is the same either way. | Approved: A (owner, 2026-12-19) |
| 9 | **Very long waits.** | 6,034 rows over 365 days. The longest is 716 days, which is possible for a request from January 2025. | **A.** Keep as they are<br>**B.** Keep the row, mark the value as missing<br>**C.** Drop the row | **A.** Changes 0<br>**B.** Blanks 6,034 values<br>**C.** Removes 6,034 rows | **A.** These are the slow requests you want to find. The median is not thrown off by a few extreme values. | Approved: A (owner, 2026-12-19) |
| 10 | **Location blank or zero.** | 2 blank and 0 zero in scope (5,815 and 200 overall). | **A.** Keep the row; the location stays missing<br>**B.** Drop the row | **A.** Removes 0; 2 stay missing<br>**B.** Removes 2 rows | **A.** They still count in citywide results. | Approved: A (owner, 2026-12-19) |
| 11 | **Location outside the city boundary.** | 12 in scope (1,607 overall). None of the 12 has a council district. All are in the San Diego area, not far away. | **A.** Keep the row, mark latitude and longitude as missing<br>**B.** Drop the row<br>**C.** Keep the row and the location, with a yes/no mark | **A.** Removes 0; blanks 12 locations<br>**B.** Removes 12 rows<br>**C.** Removes 0; marks 12 | **C.** The City accepted these requests and the locations look real. I suggested dropping all 1,607 earlier; only 12 are in your scope, so keeping them is simpler. | Approved: C (owner, 2026-12-19) |
| 12 | **Missing community or council district.** | 35 rows have no community; 18 have no council district (14 have neither). | **A.** Keep the row; the value stays missing<br>**B.** Drop any row missing either one<br>**C.** Fill in from the location | **A.** Removes 0; 35 and 18 stay missing<br>**B.** Removes 39 rows<br>**C.** Could fill up to 33 communities and 16 districts that have a location | **A.** They count citywide and are left out only of the community tables. C needs a community map the project does not have. | Approved: A (owner, 2026-12-19) |
| 13 | **Community names spelled two ways.** | 0 in scope: 57 names for 57 codes. (Overall, 50 names have two spellings, affecting 3,430 rows.) Separately, 106 rows are labelled "RESERVE AREA-Not a community plan". | **A.** Make every name capitals, so there is one spelling<br>**B.** Leave as published | **A.** Changes 106 rows (that one label)<br>**B.** Changes 0 | **B.** There is nothing to fix in your scope. | Approved: B (owner, 2026-12-19) |
| 14 | **Report channels with few rows or unclear names.** | Mobile 43,544; Crew/Self Generated 12,076; Web 9,507; Phone 1,416; CC Self Generate 3; Email 1; blank 15. | **A.** Put CC Self Generate and Email into "Other"; blanks stay missing<br>**B.** Leave as published<br>**C.** Same as A, but drop the 15 blank rows | **A.** Changes 4 values; 15 stay missing<br>**B.** Changes 0<br>**C.** Changes 4 values; removes 15 rows | **A.** Groups of 1 and 3 requests are too small to compare. | Approved: A (owner, 2026-12-19) |
| 15 | **Requests logged by City crews.** The City does not define "Crew/Self Generated". | 12,076 rows; 12,051 closed the same day. All but 3 are Graffiti - Public, where they are 12,073 of 25,488 requests. | **A.** Keep and mark with a yes/no column<br>**B.** Keep the row, mark days to close as missing<br>**C.** Drop the row | **A.** Removes 0; marks 12,076<br>**B.** Removes 0; blanks 12,076 values<br>**C.** Removes 12,076 rows | **A.** They are in the City's data, but they pull the numbers down a lot. Without them the citywide median is 7 days instead of 3, so show both. | Approved: A (owner, 2026-12-19) |
| 16 | **Untidy text:** extra spaces, garbled characters and spelling variants. | Extra spaces in 3,024 rows and garbled characters in 2,630, all in `referred`. Two spellings of "USPS Mail box" in `service_name_detail` (96 rows, 13 with the rarer one). | **A.** Fix the text<br>**B.** Leave it, because step 17 removes both columns | **A.** Changes up to 5,667 values<br>**B.** Changes 0 | **B.** None of the columns you would keep has this problem. | Approved: B (owner, 2026-12-19) |
| 17 | **Which columns to keep.** | 25 columns now. Two hold personal information (`street_address`, `public_description`). Others are internal City IDs or mostly blank. | **A.** Keep the 13 columns marked Keep in the list below<br>**B.** Keep all except the two personal ones<br>**C.** Keep all 25 | **A.** Removes 12 columns, 0 rows<br>**B.** Removes 2 columns, 0 rows<br>**C.** Removes 0 | **A.** It keeps what your three problems need. The raw files and the combined file still hold everything. | Approved: A (owner, 2026-12-19) |
| 18 | **Column names.** | Some published names are unclear, such as `case_origin`. | **A.** Use the new names in the list below<br>**B.** Keep the published names | **A.** Renames 10 of the 13 kept columns<br>**B.** Renames 0 | **A.** Easier to read in tables and charts. The codebook will list the old name next to each new one. | Approved: A (owner, 2026-12-19) |
| 19 | **Column types.** Everything is stored as text. | All filled-in dates and numbers in scope convert: 0 failures. | **A.** Set the types in the list below<br>**B.** Leave as text and convert in each later script | **A.** Converts 5 columns to dates or numbers and 6 to categories<br>**B.** Converts 0 | **A.** Done once, in one place. IDs stay as text. | Approved: A (owner, 2026-12-19) |
| 20 | **New columns the analysis needs.** | None of these exist yet. Definitions are below. | **A.** Add all the new columns listed below<br>**B.** Add only `days_to_close` and `open_over_30` | **A.** Adds 13 columns, 0 rows<br>**B.** Adds 2 columns, 0 rows | **A.** The rest cover your month, weekday, channel and weekly results, and the marks from steps 4, 5, 11 and 15. The 0/1 columns for each type or area can be made when the models are fitted. | Approved: A (owner, 2026-12-19) |
| 21 | **The backlog column.** Your scorecard counts on a "backlog predictor", but the project does not say how it was defined. | It can be worked out for every request, because the three files together hold everything still open at any point in 2025. It must be counted before step 1 removes earlier years. | **A.** Number of pothole, graffiti and streetlight requests open citywide on the submission date<br>**B.** The same, but only in the request's own community<br>**C.** Leave it out | **A.** Adds 1 column, filled for all rows<br>**B.** Adds 1 column; 35 rows missing (no community)<br>**C.** Adds 0 | **B.** Your question is about which areas wait longest. It uses only what was known when the request came in. | Approved: B (owner, 2026-12-19) |
| 22 | **Which rows the prediction models use.** Your predictive problem covers closed requests only, but your project rule says models use every row of the processed data. | After step 3: 61,751 closed and 4,807 open. All 4,807 open requests are already past 30 days. | **A.** Save two files: all requests for describing, closed requests only for the models<br>**B.** One file; the models use every row, with open requests counted to Dec 18 | **A.** 66,558 rows and 61,751 rows<br>**B.** 66,558 rows | **A.** It fits both your problem statement and your rule. The catch is that the model file leaves out the slowest requests, which the report should say. | Approved: B (owner, 2026-12-19): all 66,558 requests, open ones counted to 2026-12-18 |
| 23 | **A backlog of the same type.** The scorecard's backlog correlations (0.24 and 0.25) came from a test that counted only open requests of the same type. Step 21 counts all three types, which gives 0.09 and 0.11. | Same as step 21: 35 requests have no community. | **A.** Change the scorecard to the step 21 numbers<br>**B.** Add a same-type column and keep the step 21 column | **A.** Adds 0 columns<br>**B.** Adds 1 column, 0 rows; 35 rows missing (no community) | None made; the owner was given both options. | Approved: B (owner, 2026-12-20) |

## Columns: keep, rename and type (steps 17 to 19)

| Published name | Keep? | New name | Type | Why |
|---|---|---|---|---|
| `service_request_id` | Keep | `request_id` | Text | Identifies the request |
| `service_request_parent_id` | Keep | `parent_request_id` | Text | Shows duplicate reports (step 5) |
| `date_requested` | Keep | `date_submitted` | Date and time | Month, weekday and week |
| `date_closed` | Keep | `date_closed` (same) | Date | Days to close. For referred requests, the date referred |
| `case_age_days` | Keep | `days_to_close_published` | Number | Check on the calculated number (step 7) |
| `service_name` | Keep | `request_type` | Category | Driver |
| `status` | Keep | `status` (same) | Category | Open and referred requests |
| `lat` | Keep | `latitude` | Number | Maps |
| `lng` | Keep | `longitude` | Number | Maps |
| `council_district` | Keep | `council_district` (same) | Category | Driver |
| `comm_plan_name` | Keep | `community` | Category | Driver |
| `case_origin` | Keep | `report_channel` | Category | Driver |
| `source_file` | Keep | `raw_file` | Category | Traces each row to its raw file |
| `id_in_multiple_files` | Drop |  |  | Not needed once step 3 is done |
| `street_address` | Drop |  |  | Personal information |
| `public_description` | Drop |  |  | Personal information |
| `service_name_detail` | Drop |  |  | Blank in 48,758 of 66,562 rows, including every pothole |
| `case_record_type` | Drop |  |  | Names the City team; request type covers it |
| `comm_plan_code` | Drop |  |  | Number for the community; the name is kept |
| `zipcode` | Drop |  |  | Community and district cover location |
| `park_name` | Drop |  |  | Blank in 65,363 of 66,562 rows |
| `referred` | Drop |  |  | Free text, with email addresses; status already shows referrals |
| `sap_notification_number` | Drop |  |  | Internal City ID |
| `iamfloc` | Drop |  |  | Internal City ID |
| `floc` | Drop |  |  | Internal City ID |

## New columns (step 20)

| New column | Type | Definition |
|---|---|---|
| `days_to_close` | Number | Closed or referred: closing date minus submission date. Still open: December 18, 2026 minus submission date (days open so far) |
| `open_over_30` | 0/1 | 1 if `days_to_close` is more than 30. Exactly 30 counts as 0 |
| `is_open` | 0/1 | 1 if status is New or In Process |
| `was_referred` | 0/1 | 1 if status is Referred (step 4) |
| `is_duplicate_report` | 0/1 | 1 if there is a parent request ID (step 5) |
| `is_crew_reported` | 0/1 | 1 if the channel is Crew/Self Generated (step 15) |
| `outside_city` | 0/1 | 1 if the location is outside the city boundary; missing if there is no location (step 11) |
| `repair_group` | Category | Pothole, Graffiti (all three types) or Streetlight |
| `channel_group` | Category | Mobile, Web, Phone, Crew/Self Generated or Other (step 14). `report_channel` keeps the published label |
| `submit_date` | Date | Submission date without the time |
| `submit_month` | Category | January to December |
| `submit_weekday` | Category | Monday to Sunday |
| `submit_week` | Date | The Monday that starts the submission week, for the weekly expediting problem |

Step 21 adds one more, `backlog_at_submission`: how many pothole, graffiti and streetlight requests in the same community were submitted before the request's submission day and not yet closed when that day began.

Step 23 adds `backlog_same_type_at_submission`: the same count, but only requests of the same type (`repair_group`: pothole, graffiti or streetlight).

## Row count

Predicted before the script was written. The script matched every number. Step 22 was first predicted with option A (61,751 closed requests); this table shows option B, which the owner chose.

| Step | Rows removed | Rows left |
|---|---|---|
| Combined file | | 865,037 |
| 1. Submitted in 2025 | 475,065 | 389,972 |
| 2. Five request types | 323,410 | 66,562 |
| 3. Repeated IDs, keep the newer row | 4 | **66,558** |
| 4 to 21. Keep, mark, rename and add columns | 0 | **66,558** |
| 22. Rows for the models: all, open requests included | 0 | **66,558** |
| 23. Add the same-type backlog | 0 | **66,558** |

The cleaned file has 28 columns: 13 kept, 13 new and the two backlogs.

## What steps 4, 5 and 15 do to the main results

All rows are after step 3. Open requests are counted to December 18, 2026.

| Requests included | Requests | Median days | Over 30 days |
|---|---|---|---|
| All (recommended) | 66,558 | 3 | 17,950 (27.0%) |
| Without referred | 58,948 | 5 | 17,275 (29.3%) |
| Without duplicate reports | 56,945 | 2 | 12,385 (21.7%) |
| Without crew-logged | 54,482 | 7 | 17,947 (32.9%) |
| Without any of the three | 37,562 | 7 | 11,842 (31.5%) |
