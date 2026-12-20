# Predictions for three cases

_Written by `scripts/15_model_cases.R`, from the two models in `documentation/model_days.md` and `documentation/model_over30.md`. No prediction was adjusted, and no interpretation is given here._

## Predictions

| Case | Request type | Report channel | District | Month | Same-type backlog | Predicted days to close | Predicted probability of more than 30 days |
|---|---|---|---|---|---|---|---|
| 1 | Pothole | Mobile | 4 | March | 100 | **2.38** | **0.1928** |
| 2 | Street Light Maintenance | Web | 5 | July | 50 | **371.51** | **0.8285** |
| 3 | Graffiti - Code Enforcement | Phone | 8 | October | 75 | **95.46** | **0.4507** |

## Is each case inside the data?

Every request type, channel, district and month above appears in the 66,504 rows the models use. The backlog is checked against all rows (0 to 2,541) and against rows of the same request type.

| Case | Backlog | Range for that type | Outside the range? | Impossible prediction? |
|---|---|---|---|---|
| 1 | 100 | 0 to 576 | no | no |
| 2 | 50 | 0 to 2,541 | no | no |
| 3 | 75 | 0 to 1,073 | no | no |

An impossible prediction is fewer than 0 days, or a probability below 0 or above 1.

How many real requests are like each case (flagged if either of the first two counts is under 30):

| Case | Same type, channel and district | Same type and month | Same type, channel, district and month | Few similar requests? |
|---|---|---|---|---|
| 1 | 1,294 | 3,883 | 244 | no |
| 2 | 375 | 556 | 20 | no |
| 3 | 8 | 575 | 0 | FLAG: fewer than 30 similar requests |

## Arithmetic for case 1

Each sum matches the prediction from R. The steps are shown rounded, so adding them by hand can differ in the last decimal.

| Step | Value | Days to close | Probability of more than 30 days |
|---|---|---|---|
| Intercept |  | 27.3732 | 0.096102 |
| Request type | Pothole | 0 (comparison group) | 0 (comparison group) |
| Council district | 4 | -27.7882 | -0.066691 |
| Report channel | Mobile | 0 (comparison group) | 0 (comparison group) |
| Same-type backlog at submission | 100 | -0.023558 x 100 = -2.3558 | 0.00002216 x 100 = 0.002216 |
| Month submitted | March | 5.1519 | 0.161189 |
| **Prediction (sum)** |  | **2.3812** | **0.192816** |

The table is saved as `output/tables/model_cases.csv`.
