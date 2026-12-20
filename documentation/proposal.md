# Proposal

**Unit of analysis:** one row = one "Get It Done" service request (pothole, graffiti or streetlight), City of San Diego, submitted January 1 to December 31, 2025.

## Problem statements

| # | Type | Decision-maker | Problem statement | Outcome measure | Data needed |
|---|---|---|---|---|---|
| 1 | Descriptive | Chief Operating Officer | Where is city repair service slowest? (full text below) | Median days to close; share of requests open more than 30 days | 2025 pothole, graffiti and streetlight requests, with community planning area, request type, report channel and month |
| 2 | Predictive | Chief Operating Officer | Will a newly submitted request be slow? (full text below) | (a) Days to close, judged by average error in days; (b) open more than 30 days (yes/no), judged by the share of slow requests caught | 2025 requests, open ones counted to December 18, 2026, with only what is known at submission: request type, council district, report channel, month submitted, and the number of open requests of the same type in the same community |
| 3 | Prescriptive | Chief Operating Officer | Which new requests should be expedited each week? (full text below) | Number of requests citywide open more than 30 days (minimize) | Each 2025 request grouped by submission week, plus the predictive model's estimates |

### 1. Descriptive

San Diego's Chief Operating Officer needs to know where city repair service is slowest. Using every pothole, graffiti and streetlight "Get It Done" request submitted in 2025, with still-open requests counted as days open as of December 18, 2026, this study reports median days to close and the share of requests open more than 30 days. Results are broken out by community planning area, request type, report channel and month, so the COO can move crews to the areas that wait longest.

### 2. Predictive

When a new pothole, graffiti or streetlight request is submitted, the COO needs to know whether it will be slow. Using each "Get It Done" request submitted in 2025, with still-open requests counted as days open through December 18, 2026, and only what is known at submission (request type, council district, report channel, month submitted, and the number of open requests of the same type in the same community), this study predicts (a) how many days the request will take to close, judged by average error in days, and (b) whether it will stay open more than 30 days, judged by the share of slow requests it catches. Slow requests flagged on day one can go to a supervisor right away, instead of after a month.

### 3. Prescriptive

Each week the COO decides which newly submitted requests get expedited handling. Using each 2025 request as one row, grouped by the week it was submitted, along with the predictive model's estimates, this study chooses which requests to expedite so that as few requests as possible citywide stay open more than 30 days. It assumes an expedited request closes within 7 days and every other request takes its predicted days to close. At most 5% of each week's new requests can be expedited, and every council district gets at least one. The result is fewer month-long waits without adding crews.

### Ideal data set

The ideal data set has one row per "Get It Done" service request (pothole, graffiti or streetlight), covers the City of San Diego, requests submitted Jan 1 to Dec 31, 2025, and includes days to close (a number), and whether the request was open more than 30 days (yes or no) plus variables such as request type, community planning area, council district, report channel, submit month and day of week. It needs roughly 500 rows or more, at least three numeric variables, and at least two categorical variables, one of which has two categories or can be reduced to two.

## Viability scorecard

Data source: City of San Diego, Get It Done (data.sandiego.gov/datasets/get-it-done-311/), publisher "Performance & Analytics". Scope: 66,562 requests. **Result: 7 pass, 4 concern, 0 fail** (after adding 0/1 columns and a backlog predictor).

| Criterion | Rating (pass / concern / fail) | Evidence | Fix or rescope |
|---|---|---|---|
| Access | Pass | Three free CSV files, downloaded with no login; updated daily | |
| License | Pass | Page links to the Open Data Commons Public Domain Dedication and Licence (ODC PDDL); City Terms of Use give no accuracy guarantee | |
| Relevance | Concern | Has days to close, area, type, channel and date, but not when the repair was finished; closed does not mean repaired | Say "slowest to close" rather than "repair service is slowest" |
| Granularity | Pass | One row is one request; only 4 repeated IDs among 66,562 rows | |
| Size | Pass | 66,562 rows in scope, against a 500-row minimum | |
| Variable mix | Pass | Three numeric variables (days, latitude, longitude) plus many categorical ones; "open more than 30 days" gives a yes/no variable | |
| Correlation | Pass | After 0/1 columns and a backlog predictor: is streetlight 0.65 with days and 0.51 with open over 30; backlog of the same type in the same community (`backlog_same_type_at_submission`) 0.24 and 0.25 | Most of the signal is request type; leave one type column out of each regression |
| Documentation | Concern | All 23 columns defined, but "possible_values" is blank for every one; channel values such as "Crew/Self Generated" (closes same day) are undocumented | Ask pandatech@sandiego.gov what the channel values mean |
| Provenance | Pass | Published by the City department that runs the portal | |
| Privacy and ethics | Concern | 397 descriptions contain what looks like a phone number and 25 an email address; 65,726 rows have a street address | Leave public_description and street_address out of charts, the web page and shared files |
| Room for prescriptive work | Concern | No column for expediting, crews or cost | State the 7-day expedited close as an assumption and test other values |
