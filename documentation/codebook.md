# Codebook

## Combined file: `data/processed/get_it_done_combined.rds`

Only the columns with notes are listed. All 23 original columns are defined in the City's data dictionary.

| Variable | Description | Type | Units or allowed values | Source variable | Created in (script) | Notes |
|---|---|---|---|---|---|---|
| source_file | Name of the raw file the row came from | Character | `get_it_done_requests_closed_2025_datasd.csv`, `get_it_done_requests_closed_2026_datasd.csv`, `get_it_done_requests_open_datasd.csv` | None (created) | 02_combine_files.R | |
| id_in_multiple_files | Whether the row's `service_request_id` appears in more than one of the three raw files | Logical | TRUE, FALSE | service_request_id (created) | 02_combine_files.R | TRUE for 82 rows (41 requests, two rows each) |
| case_origin | Method by which the requestor submitted the request | Character | Mobile, Web, Worker App, Phone, Crew/Self Generated, CC Self Generate, GID Field, Internal, Email, System Generated, Self-Generated, Hauler List, Construction Patrol, Residential Patrol, Claim Related, Famosa Patrol, Referral Notice, Irrigation Patrol, Referral, Council, FO Self Generate, Letter, Special Events, 999, Station 38 Incident Reports, Walk-In (meanings UNDOCUMENTED by the publisher) | case_origin | raw | Kept as published. Blank in 171 of 865,037 rows; values listed from most to least common |

## Clean file: `data/processed/get_it_done_clean.rds`

66,558 rows, one per request, and 27 columns. `get_it_done_clean_closed.rds` has the same columns for the 61,751 closed or referred requests only. Definitions of published columns come from the City's data dictionary.

| Variable | Description | Type | Units or allowed values | Source variable | Created in (script) | Notes |
|---|---|---|---|---|---|---|
| request_id | A unique identifier for each request that also serves as a customer's report number for tracking purposes | Text | 66,558 different values | service_request_id | 05_clean.R | Renamed. One row per value |
| parent_request_id | If the request has been determined to be a duplicate of an existing, open request, the original request is the parent and subsequent requests are children | Text | A request ID, or missing | service_request_parent_id | 05_clean.R | Renamed. Filled in for 9,613 rows |
| date_submitted | The date and time when the service request was made | Date and time | 2025-01-01 to 2025-12-31 | date_requested | 05_clean.R | Renamed. Time zone UNDOCUMENTED; clock times are exactly as published |
| date_closed | The date and time when the service request was last modified. For requests with a status of closed or referred, this will be the date the request was closed or referred | Date | 2025-01-01 to 2026-12-18 or missing | date_closed | 05_clean.R | The files hold a date only. Missing for the 4,807 open requests |
| days_to_close_published | The number of days, rounded to the nearest whole day, between request submission and request closure | Number | Days | case_age_days | 05_clean.R | Renamed. Used as a check on `days_to_close`. Also filled in for open requests, which the dictionary does not explain |
| request_type | A classification of the type of service to be performed | Category | Pothole; Graffiti - Public; Graffiti - Private; Graffiti - Code Enforcement; Street Light Maintenance (meanings UNDOCUMENTED) | service_name | 05_clean.R | Renamed |
| status | The current state of the service request | Category | Closed, Referred, In Process, New (UNDOCUMENTED in the dictionary) | status | 05_clean.R | Closed does not always mean repaired |
| latitude | Latitude for request location | Number | Degrees | lat | 05_clean.R | Renamed. Missing for 2 rows |
| longitude | Longitude for request location | Number | Degrees | lng | 05_clean.R | Renamed. Missing for 2 rows |
| council_district | If available, the council district where the service was requested | Category | 1 to 9 | council_district | 05_clean.R | Missing for 18 rows |
| community | If available, the community name where the service was requested | Category | 57 names | comm_plan_name | 05_clean.R | Renamed. Missing for 35 rows |
| report_channel | Method by which the requestor submitted the request | Category | Mobile, Crew/Self Generated, Web, Phone, CC Self Generate, Email (meanings UNDOCUMENTED) | case_origin | 05_clean.R | Renamed. Missing for 15 rows |
| raw_file | Name of the raw file the row came from | Category | The three raw file names | source_file | 05_clean.R | Renamed |
| days_to_close | Days from submission to closing. Closed or referred: closing date minus submission date. Still open: December 18, 2026 minus submission date, so it is days open so far | Number | Whole days, 0 to 716 | date_requested, date_closed, status (created) | 05_clean.R | For referred requests, days until referred, not until repaired |
| open_over_30 | Whether the request was open more than 30 days | 0/1 | 1 if `days_to_close` is more than 30, otherwise 0 (exactly 30 is 0) | days_to_close (created) | 05_clean.R | 1 for 17,950 rows |
| is_open | Whether the request was still open on December 18, 2026 | 0/1 | 1 if status is New or In Process, otherwise 0 | status (created) | 05_clean.R | 1 for 4,807 rows |
| was_referred | Whether the City referred the request elsewhere | 0/1 | 1 if status is Referred, otherwise 0 | status (created) | 05_clean.R | 1 for 7,610 rows |
| is_duplicate_report | Whether the City linked the request to an earlier one as a duplicate | 0/1 | 1 if there is a parent request ID, otherwise 0 | service_request_parent_id (created) | 05_clean.R | 1 for 9,613 rows |
| is_crew_reported | Whether the report channel is Crew/Self Generated | 0/1 | 1 if yes, otherwise 0 | case_origin (created) | 05_clean.R | 1 for 12,076 rows. The 15 rows with no channel are 0 |
| outside_city | Whether the location is outside the City of San Diego boundary (SanGIS map) | 0/1 | 1 if outside, 0 if inside, missing if there is no location | lat, lng (created) | 05_clean.R | 1 for 12 rows; missing for 2 |
| repair_group | Request type in three groups | Category | Pothole, Graffiti (all three graffiti types), Streetlight | service_name (created) | 05_clean.R |  |
| channel_group | Report channel, with very small channels combined | Category | Mobile, Web, Phone, Crew/Self Generated, Other (CC Self Generate and Email) | case_origin (created) | 05_clean.R | Other has 4 rows; missing for 15 |
| submit_date | Submission date without the time | Date | 2025-01-01 to 2025-12-31 | date_requested (created) | 05_clean.R |  |
| submit_month | Month of submission | Category | January to December | date_requested (created) | 05_clean.R |  |
| submit_weekday | Day of the week of submission | Category | Monday to Sunday | date_requested (created) | 05_clean.R |  |
| submit_week | The Monday that starts the submission week | Date | 2024-12-30 to 2025-12-29 | date_requested (created) | 05_clean.R | The first and last weeks are partial |
| backlog_at_submission | Number of pothole, graffiti and streetlight requests in the same community that were submitted before this request's submission day and not yet closed when that day began | Number | Requests, 0 to 3,268 | date_requested, date_closed, comm_plan_code, service_name (created) | 05_clean.R | Includes requests submitted before 2025 and duplicate reports. Missing for 35 rows with no community |
