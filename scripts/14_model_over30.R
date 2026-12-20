# 14_model_over30.R
# Fits a linear probability model: an ordinary linear regression of a 0/1 target
# (1 = open more than 30 days) on the same five predictors and the same rows as
# 13_model_days.R. Predicted probabilities are never trimmed, rounded or capped.
# A prediction of 0.5 or more counts as a yes.
#
# Reads:  data/processed/get_it_done_clean.rds, scripts/figure_style.R
# Writes: output/tables/model_over30_estimates.csv  one row per term
#         output/tables/model_over30_fit.csv        every measure reported
#         output/figures/fig_model_over30_pred_by_actual (.png, .pdf)
#         documentation/model_over30.md             equation, fit and the checks
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

library(readr)
source(file.path("scripts", "figure_style.R"), local = TRUE)

d      <- readRDS(file.path("data", "processed", "get_it_done_clean.rds"))
target <- "over_30"
# The 0/1 target, made here from days to close: 1 = open more than 30 days,
# 0 = 30 days or fewer. It must equal the open_over_30 column made in cleaning.
d$over_30 <- as.integer(d$days_to_close > 30)
stopifnot(identical(d$over_30, as.integer(d$open_over_30)))
# Each category and the group the others are compared with
baseline <- c(request_type = "Pothole", council_district = "3", channel_group = "Mobile", submit_month = "January")
number   <- "backlog_same_type_at_submission"
predictors <- c("request_type", "council_district", "channel_group", number, "submit_month")
comma  <- function(x) format(x, big.mark = ",", trim = TRUE)
num    <- function(x, digits = 2) formatC(x, format = "f", digits = digits, big.mark = ",")
signed <- function(x, digits = 2) paste(ifelse(x < 0, "-", "+"), num(abs(x), digits))

# ---- Rows -------------------------------------------------------------------
gone <- is.na(d[predictors])
used <- d[rowSums(gone) == 0 & !is.na(d[[target]]), ]
left_out <- nrow(d) - nrow(used)
# The owner approved leaving out exactly these rows. Stop if that ever changes.
stopifnot(nrow(used) == 66504, left_out == 54)
for (v in names(baseline)) used[[v]] <- relevel(factor(as.character(used[[v]]), levels = levels(factor(d[[v]]))), ref = baseline[[v]])

# ---- Fit --------------------------------------------------------------------
model <- lm(reformulate(predictors, target), data = used)
stopifnot(!anyNA(coef(model)), nobs(model) == nrow(used))
b         <- coef(model)
predicted <- fitted(model)
r2        <- summary(model)$r.squared

# Plain name for each term
terms <- data.frame(term = names(b), predictor = "(Intercept)", group = "", stringsAsFactors = FALSE)
for (v in names(baseline)) for (l in levels(used[[v]])[-1]) {
  i <- which(terms$term == paste0(v, l)); stopifnot(length(i) == 1); terms$predictor[i] <- v; terms$group[i] <- l
}
terms$predictor[terms$term == number] <- number
shown <- c(request_type = "Request type", council_district = "Council district", channel_group = "Report channel",
           submit_month = "Month submitted", backlog_same_type_at_submission = "Same-type backlog at submission")
terms$label <- ifelse(terms$predictor == "(Intercept)", "Intercept", ifelse(terms$predictor == number, paste(shown[number], "(each open request)"),
                      paste0(shown[terms$predictor], ": ", terms$group)))
terms$compared_with <- ifelse(terms$predictor %in% names(baseline), baseline[terms$predictor], "")
s <- summary(model)$coefficients
stopifnot(identical(rownames(s), terms$term))
estimates <- data.frame(terms[c("term", "label", "compared_with")], estimate = round(s[, 1], 8), std_error = round(s[, 2], 8), t_value = round(s[, 3], 3), p_value = ifelse(s[, 4] < 0.0001, "<0.0001", formatC(s[, 4], format = "f", digits = 4)), row.names = NULL)
write_csv(estimates, file.path("output", "tables", "model_over30_estimates.csv"), na = "")

missing_in <- function(v) sum(gone[, v])

# ---- Measures -----------------------------------------------------------------
cutoff <- 0.5
yes    <- used[[target]] == 1
called <- predicted >= cutoff
n      <- nrow(used)
below  <- sum(predicted < 0)
above  <- sum(predicted > 1)
hit <- sum(called & yes); false_alarm <- sum(called & !yes); missed <- sum(!called & yes); right_no <- sum(!called & !yes)
stopifnot(hit + false_alarm + missed + right_no == n)
correct <- (hit + right_no) / n
always  <- max(mean(yes), mean(!yes))
always_name <- if (mean(yes) > 0.5) "yes" else "no"
# In a linear regression with an intercept these two are equal
stopifnot(abs(mean(predicted) - mean(yes)) < 1e-9)
fit <- data.frame(
  measure = c("Rows in the processed data", "Rows used", "Rows left out", "R-squared", "Adjusted R-squared", "Smallest predicted probability", "Largest predicted probability",
              "Predictions below 0", "Share below 0", "Predictions above 1", "Share above 1", "Predictions below 0 or above 1", "Share below 0 or above 1",
              "Predicted yes, actual yes", "Predicted yes, actual no", "Predicted no, actual yes", "Predicted no, actual no",
              "Share classified correctly", paste0("Share correct by always guessing ", always_name), "Share of actual yes rows predicted yes", "Share of yes rows in the data", "Average predicted probability"),
  value = c(nrow(d), n, left_out, round(c(r2, summary(model)$adj.r.squared, min(predicted), max(predicted)), 6), below, round(below / n, 6), above, round(above / n, 6), below + above, round((below + above) / n, 6),
            hit, false_alarm, missed, right_no, round(c(correct, always, hit / sum(yes), mean(yes), mean(predicted)), 8)))
write_csv(fit, file.path("output", "tables", "model_over30_fit.csv"))

# ---- Figure -------------------------------------------------------------------
# One panel for each actual outcome, both in the same neutral gray: the panel
# title says which is which, and the project's red and gray already mean still
# open and closed. Bars are 0.025 wide, start at 0, and show % of their own panel.
panel <- c(sprintf("Actual yes: open more than 30 days (n = %s)", comma(sum(yes))), sprintf("Actual no: 30 days or fewer (n = %s)", comma(sum(!yes))))
points <- data.frame(predicted = predicted, actual = factor(ifelse(yes, panel[1], panel[2]), levels = panel))
marks  <- data.frame(x = c(0, cutoff, 1), actual = factor(panel[1], levels = panel), text = c("0", "Cutoff 0.5", "1"))
wrap <- function(x, width) paste(strwrap(x, width), collapse = "\n")
p <- ggplot(points, aes(predicted)) +
  geom_histogram(aes(y = after_stat(100 * density * width)), binwidth = 0.025, boundary = 0, closed = "left", fill = col_base[["neutral-bar"]], color = "white", linewidth = 0.15) +
  geom_vline(xintercept = c(0, 1), color = col_base[["text-secondary"]], linewidth = 0.5, linetype = "dashed") +
  geom_vline(xintercept = cutoff, color = col_diverging[["positive"]], linewidth = 0.6) +
  geom_text(data = marks[2, ], aes(x = x, y = Inf, label = text), hjust = -0.08, vjust = 1.6, size = 3.3, color = col_diverging[["positive"]]) +
  facet_wrap(~actual, ncol = 1) +
  scale_x_continuous(breaks = seq(-0.25, 1.25, 0.25)) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.12))) +
  labs(title = "Predicted probability of staying open more than 30 days,\nby what actually happened", x = "Predicted probability", y = "% of requests in the panel",
       caption = wrap(caption_project(n, "Bars are 0.025 wide. Dashed lines mark 0 and 1. Linear probability model; predictions are not capped."), 108)) +
  theme_project(base_size = 11) + theme(plot.title = element_text(size = 12, lineheight = 1.05, margin = margin(b = 8)), strip.text = element_text(hjust = 0, face = "bold"), panel.spacing = grid::unit(14, "pt"))
save_figure(p, "fig_model_over30_pred_by_actual", width = 6.5, height = 6)

# ---- Write the page -------------------------------------------------------------
pct <- function(x) sprintf("%.2f%%", 100 * x)
block <- function(v) sprintf("  %s [%s: %s]", signed(b[terms$term[terms$predictor == v]], 4), shown[[v]], terms$group[terms$predictor == v])
equation <- c(sprintf("Predicted probability = %s", num(b[["(Intercept)"]], 4)), block("request_type"), block("council_district"), block("channel_group"),
              sprintf("  %s x [%s]", signed(b[[number]], 7), shown[[number]]), block("submit_month"))
page <- c("# Model B: open more than 30 days", "", "_Written by `scripts/14_model_over30.R`. A linear probability model, which is an ordinary linear regression of a 0/1 target; no interpretation is given here._", "",
  "**Target:** 1 = open more than 30 days, 0 = 30 days or fewer (exactly 30 days is 0). The script makes it from `days_to_close` and checks that it equals the `open_over_30` column on every row.", "",
  "**Predictors and rows:** the same as Model A (`documentation/model_days.md`).", "",
  "## Fit", "", "| Measure | Value |", "|---|---|", sprintf("| R-squared | %.4f |", r2), sprintf("| Rows used | %s of %s |", comma(n), comma(nrow(d))),
  sprintf("| Smallest predicted probability | %.6f |", min(predicted)), sprintf("| Largest predicted probability | %.6f |", max(predicted)),
  sprintf("| Predictions below 0 | %s (%s) |", comma(below), pct(below / n)), sprintf("| Predictions above 1 | %s (%s) |", comma(above), pct(above / n)),
  sprintf("| **Predictions below 0 or above 1** | **%s (%s)** |", comma(below + above), pct((below + above) / n)), "",
  sprintf("%d rows were left out because a predictor is missing, as approved on 2026-12-20: backlog %d, council district %d (%d of them also have no backlog), report channel %d.", left_out,
          missing_in(number), missing_in("council_district"), sum(gone[, number] & gone[, "council_district"]), missing_in("channel_group")), "",
  "## Predicted against actual", "", "A prediction of 0.5 or more is called a yes.", "", "| | Actual yes | Actual no | Total |", "|---|---|---|---|",
  sprintf("| **Predicted yes** | %s | %s | %s |", comma(hit), comma(false_alarm), comma(hit + false_alarm)), sprintf("| **Predicted no** | %s | %s | %s |", comma(missed), comma(right_no), comma(missed + right_no)),
  sprintf("| **Total** | %s | %s | %s |", comma(sum(yes)), comma(sum(!yes)), comma(n)), "", "| Measure | Share | Count |", "|---|---|---|",
  sprintf("| Classified correctly | %s | %s of %s |", pct(correct), comma(hit + right_no), comma(n)), sprintf("| Correct by always guessing %s, the more common category | %s | %s of %s |", always_name, pct(always), comma(max(sum(yes), sum(!yes))), comma(n)),
  sprintf("| Actual yes rows that were predicted yes (the share of slow requests caught) | %s | %s of %s |", pct(hit / sum(yes)), comma(hit), comma(sum(yes))), "",
  "## Check: the two averages are equal", "", "| | Value |", "|---|---|", sprintf("| Share of yes rows in the data | %.8f |", mean(yes)), sprintf("| Average predicted probability | %.8f |", mean(predicted)), "",
  "## Comparison groups", "", "| Predictor | Compared with |", "|---|---|", sprintf("| %s (`%s`) | %s |", shown[names(baseline)], names(baseline), ifelse(names(baseline) == "council_district", "District 3", baseline)), "",
  "## Fitted equation", "", "Each name in brackets is 1 if the request is in that group and 0 if not. The backlog is the number itself.", "", "```text", equation, "```", "",
  "The full table, with standard errors, t values and p values, is `output/tables/model_over30_estimates.csv`.", "",
  "## Figure", "", "`output/figures/fig_model_over30_pred_by_actual.png`: predicted probability for the actual yes rows and the actual no rows. Each bar is a percentage of its own panel, because there are more no rows than yes rows.")
writeLines(page, file.path("documentation", "model_over30.md"))
message("Model of open over 30 days: ", comma(n), " rows, R-squared ", round(r2, 4), ", ", pct(correct), " classified correctly. Saved documentation/model_over30.md")
