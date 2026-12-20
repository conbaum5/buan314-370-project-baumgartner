# Model plan

Written on 2026-12-20, before anything was fitted. Both were fitted later that day: see `documentation/model_days.md` and `documentation/model_over30.md`. Both models are ordinary linear regressions, and they use the same five predictors, all known when a request is submitted.

| Model | Target | What it predicts |
|---|---|---|
| A | `days_to_close` | How many days the request takes to close |
| B | `open_over_30` (1 = yes) | Whether it stays open more than 30 days, with a linear probability model |

## Predictors

A category enters a regression as one 0/1 column for each group except its baseline. Each group's result is then read as a difference from the baseline.

| Predictor | Variable | Type | Groups | Baseline |
|---|---|---|---|---|
| Request type | `request_type` | Category | Pothole; Graffiti - Public; Graffiti - Private; Graffiti - Code Enforcement; Street Light Maintenance | Pothole |
| Council district | `council_district` | Category | 1 to 9 | District 3, the largest (17,803 requests) |
| Report channel | `channel_group` | Category | Mobile, Web, Phone, Crew/Self Generated, Other (4 requests only) | Mobile, the largest (43,542 requests) |
| Same-type backlog | `backlog_same_type_at_submission` | Number | Open requests of the same type in the same community at submission, 0 to 2,541 | None |
| Month submitted | `submit_month` | Category | January to December | January |

## What I expect, and why

| Predictor | Expectation |
|---|---|
| Request type | I expect streetlight, Code Enforcement graffiti and private graffiti requests to take longer and be open more than 30 days more often than potholes, and public graffiti to be fastest, because electrical repairs and work involving private property probably take more steps. |
| Council district | I expect outlying northern districts, such as district 5, to be slower than central district 3, because crews probably travel farther and cover larger areas there. |
| Report channel | I expect crew-logged requests to close far faster than mobile ones, because crews probably log them when the work is done, and web and phone requests to be slightly slower than mobile. |
| Same-type backlog | I expect a larger backlog to go with more days and a higher chance of being open more than 30 days, because a new request joins a longer line. |
| Month submitted | I expect requests from February, March and December to be open more than 30 days more often than January ones, because winter storms and holidays probably slow the work, but I expect days to close to be lower for later months, because open requests are all counted to Dec 18, 2026 and later ones have had less time to add up. |

These expectations were written after the exploration, so they are not blind predictions. The reasons are guesses: the data do not show why a request was slow.

## Watch for when reading the results

- **Backlog may reverse for streetlights.** Its correlation with days to close is 0.14 for potholes (n = 18,294) and 0.13 for graffiti (n = 39,741), but -0.16 for streetlights (n = 8,488). One number for all types can hide that.
- **District 5 also has the most streetlights.** They are 30.4% of its usable requests (n = 2,452), against 16.5% in district 3 (n = 17,791). With request type in the model, its gap may shrink.
- **All 12,076 crew-logged requests are graffiti,** so that result says nothing about potholes or streetlights.

## Results that differed from what I expected: backlog and phone

Added after fitting. The numbers are from the data. The possible reasons are ideas only, and none of them has been tested.

### Same-type backlog

- **Expected:** a larger backlog goes with more days and a higher chance of being open more than 30 days.
- **Result:** each extra open request goes with 0.0236 fewer days, but a 0.0022 percentage point higher chance of being open more than 30 days, holding the other predictors fixed.
- **What the data show:** streetlights have both the largest backlogs (average 704, n = 8,488, against 60 for potholes, n = 18,291) and the longest waits. The expectation came from a comparison that did not hold request type fixed (correlation with days 0.24, n = 66,523). Within streetlights alone, the correlation with days is -0.16 (n = 8,488), while it is positive for potholes and graffiti.
- **Possible reasons, not tested:** a large backlog may mark busy periods when crews clear many requests together, so most close quickly while those left behind wait a long time. Very long waits may also pull on the days model more than on the yes/no model.
- **A check that could be run:** compare the backlog estimate for each request type separately.

### Phone requests

- **Expected:** phone requests are slightly slower than mobile ones.
- **Result:** phone goes with 18.6 fewer days and a chance of being open more than 30 days that is 5.4 percentage points lower than mobile, holding the other predictors fixed.
- **What the data show:** phone has the higher plain average (105.6 days, n = 1,414, against 80.1 for mobile, n = 43,510), which is where the expectation came from. But 32.2% of phone requests are streetlights (455 of 1,414), against 12.8% of mobile ones (5,557 of 43,510). Among streetlights alone, phone averages 273.6 days (n = 455) and mobile 330.4 (n = 5,557).
- **Possible reasons, not tested:** phone requests may be more urgent, or better described because the caller talks to a person. Mobile reports are easier to send, so they may include more low-priority or duplicate requests.
- **A check that could be run:** compare the share of duplicate reports (`is_duplicate_report`) by channel within each request type.

## Rows used

| | Requests |
|---|---|
| In the processed data | 66,558 |
| Missing the backlog (no community) | 35 |
| Missing the council district | 18 (14 of them also have no backlog) |
| Missing the report channel | 15 |
| Missing at least one predictor | 54 |
| **Used in both models** | **66,504** |

**Decided on 2026-12-20:** you approved leaving out the 54 requests (0.08%) that are missing a predictor, because a regression cannot use them. Both models are fitted on the other 66,504. The processed data stays unchanged, and the report must state that these rows were left out.

## Not chosen

Community was left out because it carries much of the same information as council district (0.94 on a scale from 0 to 1). Day of week was left out because it goes with under 0.5% of the variation in either target. The evidence for every variable is in `documentation/candidate_predictors.md`.
