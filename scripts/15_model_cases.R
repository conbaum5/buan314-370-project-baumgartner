# 15_model_cases.R
# Predictions from both models for three cases the decision-maker would ask about.
# Refits the two regressions exactly as in 13_model_days.R and 14_model_over30.R,
# and stops if any estimate differs from the saved tables. No prediction is adjusted.
#
# Reads:  data/processed/get_it_done_clean.rds
#         output/tables/model_days_estimates.csv, output/tables/model_over30_estimates.csv
# Writes: output/tables/model_cases.csv  one row per case
#         documentation/model_cases.md   the table, the range checks and the arithmetic
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

library(readr)

d <- readRDS(file.path("data", "processed", "get_it_done_clean.rds"))
baseline <- c(request_type = "Pothole", council_district = "3", channel_group = "Mobile", submit_month = "January")
number   <- "backlog_same_type_at_submission"
predictors <- c("request_type", "council_district", "channel_group", number, "submit_month")
shown <- c(request_type = "Request type", council_district = "Council district", channel_group = "Report channel",
           submit_month = "Month submitted", backlog_same_type_at_submission = "Same-type backlog at submission")
few   <- 30  # fewer requests than this is flagged, as in the exploration
comma <- function(x) format(x, big.mark = ",", trim = TRUE)
num   <- function(x, digits) formatC(x, format = "f", digits = digits, big.mark = ",")

# ---- The two models -----------------------------------------------------------
used <- d[complete.cases(d[predictors]), ]
stopifnot(nrow(used) == 66504)
for (v in names(baseline)) used[[v]] <- relevel(factor(as.character(used[[v]]), levels = levels(factor(d[[v]]))), ref = baseline[[v]])
used$over_30 <- as.integer(used$days_to_close > 30)
fit_one <- function(target, saved) {
  m <- lm(reformulate(predictors, target), data = used)
  old <- read_csv(file.path("output", "tables", saved), show_col_types = FALSE)
  stopifnot(identical(names(coef(m)), old$term), all(abs(coef(m) - old$estimate) < 1e-6))
  m
}
days <- fit_one("days_to_close", "model_days_estimates.csv")
prob <- fit_one("over_30", "model_over30_estimates.csv")

# ---- The three cases ------------------------------------------------------------
cases <- data.frame(request_type = c("Pothole", "Street Light Maintenance", "Graffiti - Code Enforcement"), council_district = c("4", "5", "8"),
                    channel_group = c("Mobile", "Web", "Phone"), backlog_same_type_at_submission = c(100, 50, 75), submit_month = c("March", "July", "October"), stringsAsFactors = FALSE)
for (v in names(baseline)) {
  stopifnot(cases[[v]] %in% levels(droplevels(used[[v]])))  # every category value is in the data
  cases[[v]] <- factor(cases[[v]], levels = levels(used[[v]]))
}
cases$predicted_days <- unname(predict(days, cases))
cases$predicted_probability_over_30 <- unname(predict(prob, cases))

# ---- Is each case inside the data? ------------------------------------------------
same <- function(i, vars) Reduce(`&`, lapply(vars, function(v) used[[v]] == cases[[v]][i]))
for (i in seq_len(nrow(cases))) {
  b_type <- used[[number]][same(i, "request_type")]
  cases$backlog_min_all[i]  <- min(used[[number]]); cases$backlog_max_all[i]  <- max(used[[number]])
  cases$backlog_min_type[i] <- min(b_type);         cases$backlog_max_type[i] <- max(b_type)
  cases$n_type_channel_district[i] <- sum(same(i, c("request_type", "channel_group", "council_district")))
  cases$n_type_month[i]            <- sum(same(i, c("request_type", "submit_month")))
  cases$n_all_four_categories[i]   <- sum(same(i, names(baseline)))
}
x <- cases[[number]]
cases$outside_range <- ifelse(x < cases$backlog_min_type | x > cases$backlog_max_type, "FLAG: backlog outside the range seen", "no")
cases$outside_0_to_1 <- ifelse(cases$predicted_days < 0 | cases$predicted_probability_over_30 < 0 | cases$predicted_probability_over_30 > 1, "FLAG: impossible value", "no")
cases$few_similar <- ifelse(cases$n_type_channel_district < few | cases$n_type_month < few, paste("FLAG: fewer than", few, "similar requests"), "no")
out <- data.frame(case = seq_len(nrow(cases)), cases)
names(out)[names(out) == "outside_0_to_1"] <- "impossible_prediction"
out$predicted_days <- round(out$predicted_days, 4); out$predicted_probability_over_30 <- round(out$predicted_probability_over_30, 6)
write_csv(out, file.path("output", "tables", "model_cases.csv"))

# ---- Arithmetic for case 1 ---------------------------------------------------------
steps <- function(m, i, digits, digits_number) {
  b <- coef(m); total <- b[["(Intercept)"]]; text <- num(total, digits)
  for (v in predictors) {
    value <- as.character(cases[[v]][i])
    if (v == number) { part <- b[[number]] * cases[[number]][i]; how <- sprintf("%s x %s = %s", num(b[[number]], digits_number), value, num(part, digits)) }
    else if (value == baseline[[v]]) { part <- 0; how <- "0 (comparison group)" }
    else { part <- b[[paste0(v, value)]]; how <- num(part, digits) }
    total <- total + part; text <- c(text, how)
  }
  stopifnot(abs(total - unname(predict(m, cases[i, ]))) < 1e-9)
  c(text, paste0("**", num(total, digits), "**"))
}
rows  <- c("Intercept", shown[predictors], "**Prediction (sum)**")
value <- c("", vapply(predictors, function(v) as.character(cases[[v]][1]), ""), "")
work  <- sprintf("| %s | %s | %s | %s |", rows, value, steps(days, 1, 4, 6), steps(prob, 1, 6, 8))

# ---- Write the page ---------------------------------------------------------------
page <- c("# Predictions for three cases", "", "_Written by `scripts/15_model_cases.R`, from the two models in `documentation/model_days.md` and `documentation/model_over30.md`. No prediction was adjusted, and no interpretation is given here._", "",
  "## Predictions", "", "| Case | Request type | Report channel | District | Month | Same-type backlog | Predicted days to close | Predicted probability of more than 30 days |", "|---|---|---|---|---|---|---|---|",
  sprintf("| %d | %s | %s | %s | %s | %s | **%s** | **%s** |", out$case, cases$request_type, cases$channel_group, cases$council_district, cases$submit_month, cases[[number]], num(cases$predicted_days, 2), num(cases$predicted_probability_over_30, 4)), "",
  "## Is each case inside the data?", "", sprintf("Every request type, channel, district and month above appears in the %s rows the models use. The backlog is checked against all rows (%s to %s) and against rows of the same request type.", comma(nrow(used)), comma(cases$backlog_min_all[1]), comma(cases$backlog_max_all[1])), "",
  "| Case | Backlog | Range for that type | Outside the range? | Impossible prediction? |", "|---|---|---|---|---|",
  sprintf("| %d | %s | %s to %s | %s | %s |", out$case, cases[[number]], comma(cases$backlog_min_type), comma(cases$backlog_max_type), cases$outside_range, cases$outside_0_to_1), "",
  "An impossible prediction is fewer than 0 days, or a probability below 0 or above 1.", "",
  sprintf("How many real requests are like each case (flagged if either of the first two counts is under %d):", few), "", "| Case | Same type, channel and district | Same type and month | Same type, channel, district and month | Few similar requests? |", "|---|---|---|---|---|",
  sprintf("| %d | %s | %s | %s | %s |", out$case, comma(cases$n_type_channel_district), comma(cases$n_type_month), comma(cases$n_all_four_categories), cases$few_similar), "",
  "## Arithmetic for case 1", "", "Each sum matches the prediction from R. The steps are shown rounded, so adding them by hand can differ in the last decimal.", "", "| Step | Value | Days to close | Probability of more than 30 days |", "|---|---|---|---|", work, "",
  "The table is saved as `output/tables/model_cases.csv`.")
writeLines(page, file.path("documentation", "model_cases.md"))
message("Predictions for ", nrow(cases), " cases. Saved output/tables/model_cases.csv and documentation/model_cases.md")
