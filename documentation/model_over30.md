# Model B: open more than 30 days

_Written by `scripts/14_model_over30.R`. A linear probability model, which is an ordinary linear regression of a 0/1 target; no interpretation is given here._

**Target:** 1 = open more than 30 days, 0 = 30 days or fewer (exactly 30 days is 0). The script makes it from `days_to_close` and checks that it equals the `open_over_30` column on every row.

**Predictors and rows:** the same as Model A (`documentation/model_days.md`).

## Fit

| Measure | Value |
|---|---|
| R-squared | 0.4555 |
| Rows used | 66,504 of 66,558 |
| Smallest predicted probability | -0.114412 |
| Largest predicted probability | 1.041551 |
| Predictions below 0 | 10,630 (15.98%) |
| Predictions above 1 | 332 (0.50%) |
| **Predictions below 0 or above 1** | **10,962 (16.48%)** |

54 rows were left out because a predictor is missing, as approved on 2026-12-20: backlog 35, council district 18 (14 of them also have no backlog), report channel 15.

## Predicted against actual

A prediction of 0.5 or more is called a yes.

| | Actual yes | Actual no | Total |
|---|---|---|---|
| **Predicted yes** | 12,401 | 4,955 | 17,356 |
| **Predicted no** | 5,537 | 43,611 | 49,148 |
| **Total** | 17,938 | 48,566 | 66,504 |

| Measure | Share | Count |
|---|---|---|
| Classified correctly | 84.22% | 56,012 of 66,504 |
| Correct by always guessing no, the more common category | 73.03% | 48,566 of 66,504 |
| Actual yes rows that were predicted yes (the share of slow requests caught) | 69.13% | 12,401 of 17,938 |

## Check: the two averages are equal

| | Value |
|---|---|
| Share of yes rows in the data | 0.26972814 |
| Average predicted probability | 0.26972814 |

## Comparison groups

| Predictor | Compared with |
|---|---|
| Request type (`request_type`) | Pothole |
| Council district (`council_district`) | District 3 |
| Report channel (`channel_group`) | Mobile |
| Month submitted (`submit_month`) | January |

## Fitted equation

Each name in brackets is 1 if the request is in that group and 0 if not. The backlog is the number itself.

```text
Predicted probability = 0.0961
  + 0.4343 [Request type: Graffiti - Code Enforcement]
  + 0.2851 [Request type: Graffiti - Private]
  - 0.0926 [Request type: Graffiti - Public]
  + 0.7104 [Request type: Street Light Maintenance]
  + 0.0544 [Council district: 1]
  - 0.0154 [Council district: 2]
  - 0.0667 [Council district: 4]
  - 0.0076 [Council district: 5]
  + 0.0490 [Council district: 6]
  - 0.0628 [Council district: 7]
  - 0.0639 [Council district: 8]
  - 0.0445 [Council district: 9]
  + 0.0040 [Report channel: Web]
  - 0.0544 [Report channel: Phone]
  - 0.0293 [Report channel: Crew/Self Generated]
  - 0.0550 [Report channel: Other]
  + 0.0000222 x [Same-type backlog at submission]
  + 0.1201 [Month submitted: February]
  + 0.1612 [Month submitted: March]
  + 0.0316 [Month submitted: April]
  + 0.0341 [Month submitted: May]
  + 0.0422 [Month submitted: June]
  + 0.0245 [Month submitted: July]
  + 0.0321 [Month submitted: August]
  + 0.0376 [Month submitted: September]
  + 0.0369 [Month submitted: October]
  + 0.0213 [Month submitted: November]
  + 0.0740 [Month submitted: December]
```

The full table, with standard errors, t values and p values, is `output/tables/model_over30_estimates.csv`.

## Figure

`output/figures/fig_model_over30_pred_by_actual.png`: predicted probability for the actual yes rows and the actual no rows. Each bar is a percentage of its own panel, because there are more no rows than yes rows.
