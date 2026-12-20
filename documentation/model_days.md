# Model A: days to close

_Written by `scripts/13_model_days.R`. An ordinary linear regression; no interpretation is given here._

**Target:** `days_to_close`, in days, with open requests counted to December 18, 2026.

**Request type uses the column `request_type`.** It has the five types. `repair_group` has only three, because it combines the three graffiti services.

## Fit

| Measure | Value |
|---|---|
| R-squared | 0.5033 |
| Root mean squared error | 109.34 days |
| Rows used | 66,504 of 66,558 |
| Predictions below 0 days | 13,968 of 66,504 (21.0%) |

The root mean squared error is the square root of the average squared error over the rows used.

## Rows left out

54 rows were left out because a predictor is missing, as approved on 2026-12-20.

| Missing variable | Rows |
|---|---|
| `backlog_same_type_at_submission` | 35 |
| `council_district` | 18 (14 of them also have no backlog) |
| `channel_group` | 15 |
| `request_type`, `submit_month`, `days_to_close` | 0 |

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
Predicted days to close = 27.37
  + 127.58 [Request type: Graffiti - Code Enforcement]
  + 61.88 [Request type: Graffiti - Private]
  + 8.20 [Request type: Graffiti - Public]
  + 335.08 [Request type: Street Light Maintenance]
  + 3.67 [Council district: 1]
  - 2.41 [Council district: 2]
  - 27.79 [Council district: 4]
  + 17.55 [Council district: 5]
  - 7.21 [Council district: 6]
  - 24.62 [Council district: 7]
  - 25.35 [Council district: 8]
  - 19.31 [Council district: 9]
  + 4.44 [Report channel: Web]
  - 18.60 [Report channel: Phone]
  - 9.38 [Report channel: Crew/Self Generated]
  - 61.15 [Report channel: Other]
  - 0.0236 x [Same-type backlog at submission]
  + 13.31 [Month submitted: February]
  + 5.15 [Month submitted: March]
  - 1.74 [Month submitted: April]
  - 2.95 [Month submitted: May]
  - 5.42 [Month submitted: June]
  - 11.75 [Month submitted: July]
  - 14.42 [Month submitted: August]
  - 17.02 [Month submitted: September]
  - 13.77 [Month submitted: October]
  - 14.14 [Month submitted: November]
  - 18.78 [Month submitted: December]
```

The full table, with standard errors, t values and p values, is `output/tables/model_days_estimates.csv`.

## Three worked examples

Each is the middle request of its type, in order of request number. The steps use more decimals than the equation above, so that the sum matches the model.

### Request 5202160: Pothole

| Step | Value | Days |
|---|---|---|
| Intercept | | 27.3732 |
| Request type | Pothole | 0 (comparison group) |
| Council district | 6 | -7.2065 |
| Report channel | Mobile | 0 (comparison group) |
| Same-type backlog at submission | 118 | -0.023558 x 118 = -2.7798 |
| Month submitted | April | -1.7373 |
| **Prediction (sum)** | | **15.65** |
| Actual days to close | | 59 |
| Error (actual minus predicted) | | 43.35 |

### Request 5242057: Graffiti - Code Enforcement

| Step | Value | Days |
|---|---|---|
| Intercept | | 27.3732 |
| Request type | Graffiti - Code Enforcement | 127.5832 |
| Council district | 3 | 0 (comparison group) |
| Report channel | Mobile | 0 (comparison group) |
| Same-type backlog at submission | 46 | -0.023558 x 46 = -1.0837 |
| Month submitted | June | -5.4171 |
| **Prediction (sum)** | | **148.46** |
| Actual days to close | | 23 |
| Error (actual minus predicted) | | -125.46 |

### Request 5292863: Street Light Maintenance

| Step | Value | Days |
|---|---|---|
| Intercept | | 27.3732 |
| Request type | Street Light Maintenance | 335.0783 |
| Council district | 5 | 17.5475 |
| Report channel | Mobile | 0 (comparison group) |
| Same-type backlog at submission | 44 | -0.023558 x 44 = -1.0365 |
| Month submitted | July | -11.7540 |
| **Prediction (sum)** | | **367.21** |
| Actual days to close | | 79 |
| Error (actual minus predicted) | | -288.21 |

## Figures

- `output/figures/fig_model_days_pred_vs_actual.png`: predicted against actual, with the 45-degree line
- `output/figures/fig_model_days_residuals.png`: prediction errors against predicted values
