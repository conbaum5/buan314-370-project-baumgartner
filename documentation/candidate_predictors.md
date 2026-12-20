# Candidate predictors

The evidence for each variable that could predict how long a request takes. Nothing has been fitted, and no final set is recommended: the choice is yours.

- **Prediction moment:** when a Get It Done request is submitted.
- **Number target:** `days_to_close`. The average is 71.1 days (n = 66,558).
- **Yes-or-no target:** `open_over_30`, where yes means open more than 30 days. 27.0% are yes (17,950 of 66,558).

**How to read the evidence.** A number has a correlation with the target. A category has the average of the target in its highest and lowest groups, counting only groups with 30 or more requests. "Share of variation" puts both on one scale: how much of the target's variation goes with that variable alone, from 0% to 100%. The shares overlap, so they cannot be added up.

Every number comes from `scripts/12_candidate_predictors.R`.

## Candidates for days to close

| # | Candidate | Kind | Evidence | n | Share of variation | Flags |
|---|---|---|---|---|---|---|
| 1 | `request_type` (5 types) | Category | Average 333.2 days for streetlights (n = 8,493), 5.8 for public graffiti (n = 25,488). Gap 327.4 days | 66,558 | 49.0% | None |
| 2 | `community` (57) | Category | Average 363.6 days in Black Mountain Ranch (n = 144), 7.9 in Via de la Valle (n = 30). Gap 355.7 days | 66,523 | 7.1% | **Above 0.8** with `council_district` (0.94). Eight communities have fewer than 30 requests |
| 3 | `backlog_same_type_at_submission` | Number | Correlation 0.24 | 66,523 | 5.7% | Not in the proposal's list. The direction changes by type: 0.14 for potholes (n = 18,294), 0.13 for graffiti (n = 39,741), -0.16 for streetlights (n = 8,488) |
| 4 | `channel_group` (5) | Category | Average 115.5 days for web (n = 9,505), under 0.1 for crew-logged (n = 12,076). Gap 115.5 days | 66,543 | 5.3% | All crew-logged requests are graffiti |
| 5 | `council_district` (9) | Category | Average 145.7 days in district 5 (n = 2,452), 32.5 in district 4 (n = 8,169). Gap 113.2 days | 66,540 | 2.8% | **Above 0.8** with `community` (0.94) |
| 6 | `submit_month` (12) | Category | Average 93.3 days for January (n = 5,885), 50.7 for August (n = 5,400). Gap 42.5 days | 66,558 | 0.6% | Partly built in: open requests are counted to Dec 18, 2026, so one from January has more days than one from December |

## Candidates for open more than 30 days

| # | Candidate | Kind | Evidence | n | Share of variation | Flags |
|---|---|---|---|---|---|---|
| 1 | `request_type` (5 types) | Category | 86.1% of streetlights (n = 8,493), 2.0% of public graffiti (n = 25,488). Gap 84.1 points | 66,558 | 43.4% | None |
| 2 | `channel_group` (5) | Category | 37.7% for web (n = 9,505), under 0.1% for crew-logged (n = 12,076). Gap 37.7 points | 66,543 | 8.4% | All crew-logged requests are graffiti |
| 3 | `backlog_same_type_at_submission` | Number | Correlation 0.25 | 66,523 | 6.3% | Not in the proposal's list. Weaker within each type: 0.18 for potholes (n = 18,294), 0.11 for graffiti (n = 39,741), 0.02 for streetlights (n = 8,488) |
| 4 | `community` (57) | Category | 68.8% in Black Mountain Ranch (n = 144), 3.3% in Via de la Valle (n = 30). Gap 65.4 points | 66,523 | 4.6% | **Above 0.8** with `council_district` (0.94). Eight communities have fewer than 30 requests |
| 5 | `council_district` (9) | Category | 36.9% in district 5 (n = 2,452), 16.9% in district 4 (n = 8,169). Gap 20.1 points | 66,540 | 2.1% | **Above 0.8** with `community` (0.94) |
| 6 | `submit_month` (12) | Category | 34.7% for December (n = 4,761), 20.8% for August (n = 5,400). Gap 13.9 points | 66,558 | 1.1% | None |

All six candidates are known at submission, and none is another version of a target. The same six came up for both targets, in a different order.

## Screened out

| Variable | Evidence: days to close | Evidence: open more than 30 days | n | Why it is not in the six |
|---|---|---|---|---|
| `days_to_close_published` | Correlation 1.00 | Correlation 0.71 | 66,558 | **Version of the target** |
| `open_over_30`, `days_to_close` (each for the other target) | Correlation 0.71 | Correlation 0.71 | 66,558 | **Version of the target** |
| `is_open` | Correlation 0.80 | Correlation 0.46 | 66,558 | **Version of the target**, and **not known at submission** |
| `status` | 63.6% of variation | 22.1% of variation | 66,558 | **Version of the target**, and **not known at submission** |
| `is_duplicate_report` | Correlation 0.27 | Correlation 0.29 | 66,558 | **Not known at submission.** The City's dictionary says a request "has been determined to be" a duplicate, so this is decided later |
| `was_referred` | Correlation -0.12 | Correlation -0.15 | 66,558 | **Not known at submission.** It comes from the later status |
| `repair_group` (3 types) | 42.3% of variation | 26.1% of variation | 66,558 | **Above 0.8** with `request_type` (1.00). It is the same information with the three graffiti types combined |
| `is_crew_reported` | Correlation -0.22 | Correlation -0.29 | 66,558 | **Above 0.8** with `channel_group` (1.00). It is one of that variable's groups |
| `backlog_at_submission` | Correlation 0.09 | Correlation 0.11 | 66,523 | **Above 0.8** with `community` (0.99), and weaker than the same-type backlog (0.71 with each other) |
| `latitude` | Correlation 0.10 | Correlation 0.08 | 66,556 | **Above 0.8** with `community` (0.99) and `council_district` (0.91) |
| `longitude` | Correlation -0.09 | Correlation -0.08 | 66,556 | **Above 0.8** with `community` (0.97) and `council_district` (0.88) |
| `submit_weekday` | Average 80.8 days for Saturday (n = 6,787), 64.2 for Wednesday (n = 11,141); 0.1% of variation | 33.4% for Saturday, 24.5% for Wednesday; 0.4% of variation | 66,558 | Weaker than the six. It is in the proposal's list |
| `outside_city` | Correlation 0.01 | Correlation 0.01 | 66,556 | Only 12 requests are outside the city |

## Pairs above 0.8

Two numbers are compared with a correlation, two categories with Cramer's V, and one of each with the square root of the share of variation. All three run from 0 to 1 in size.

| Pair | Value | n |
|---|---|---|
| `request_type` and `repair_group` | 1.00 | 66,558 |
| `channel_group` and `is_crew_reported` | 1.00 | 66,543 |
| `community` and `latitude` | 0.99 | 66,523 |
| `community` and `backlog_at_submission` | 0.99 | 66,523 |
| `community` and `longitude` | 0.97 | 66,523 |
| `community` and `council_district` | 0.94 | 66,519 |
| `council_district` and `latitude` | 0.91 | 66,540 |
| `council_district` and `longitude` | 0.88 | 66,540 |

Among the six candidates, only `community` and `council_district` are above 0.8. The next highest is `community` and `backlog_same_type_at_submission`, at 0.73 (n = 66,523).

## For you to decide

- **Backlog is not in the proposal.** The predictive problem statement lists request type, community, council district, report channel, month and day of week. Your prediction moment also counts backlog as known. If you choose it, the problem statement needs to mention it.
- **Community or council district.** They carry much of the same information.
- **Day of week** is in the proposal but has the weakest evidence of the variables listed there.

## Tables

- `output/tables/candidate_predictors.csv`: each target against the 19 other variables looked at (38 rows)
- `output/tables/candidate_predictor_levels.csv`: the averages and counts for every category (102 rows)
- `output/tables/candidate_predictor_pairs.csv`: every pair of candidates (105 rows). One is blank, because the 12 requests outside the city have no council district
