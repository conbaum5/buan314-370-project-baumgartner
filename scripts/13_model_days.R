# 13_model_days.R
# Fits an ordinary linear regression of days to close on the five predictors in
# documentation/model_plan.md, using every row that has all five. No rows are
# held back, no predictor is chosen automatically and nothing is transformed.
#
# Reads:  data/processed/get_it_done_clean.rds, scripts/figure_style.R
# Writes: output/tables/model_days_estimates.csv  one row per term
#         output/tables/model_days_fit.csv        fit, rows used and rows left out
#         output/figures/fig_model_days_pred_vs_actual (.png, .pdf)
#         output/figures/fig_model_days_residuals (.png, .pdf)
#         output/tables/model_days_bands.csv (the three bands of predictions)
#         output/tables/model_days_misses.csv (misses of 250 days or more, by predicted days)
#         documentation/model_days.md             equation, fit and worked examples
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

library(readr)
source(file.path("scripts", "figure_style.R"), local = TRUE)

d      <- readRDS(file.path("data", "processed", "get_it_done_clean.rds"))
target <- "days_to_close"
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
error     <- used[[target]] - predicted  # actual minus predicted
rmse      <- sqrt(mean(error^2))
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
estimates <- data.frame(terms[c("term", "label", "compared_with")], estimate = round(s[, 1], 6), std_error = round(s[, 2], 6), t_value = round(s[, 3], 3), p_value = ifelse(s[, 4] < 0.0001, "<0.0001", formatC(s[, 4], format = "f", digits = 4)), row.names = NULL)
write_csv(estimates, file.path("output", "tables", "model_days_estimates.csv"), na = "")

missing_in <- function(v) sum(gone[, v])
fit <- data.frame(measure = c("Rows in the processed data", "Rows used", "Rows left out", "Missing backlog_same_type_at_submission", "Missing council_district",
                              "Missing both backlog and council district", "Missing channel_group", "R-squared", "Adjusted R-squared", "Root mean squared error (days)", "Predictions below 0 days"),
                  value = c(nrow(d), nrow(used), left_out, missing_in(number), missing_in("council_district"), sum(gone[, number] & gone[, "council_district"]), missing_in("channel_group"),
                            round(r2, 4), round(summary(model)$adj.r.squared, 4), round(rmse, 2), sum(predicted < 0)))
write_csv(fit, file.path("output", "tables", "model_days_fit.csv"))

# ---- Bands of predictions and size of errors ----------------------------------
# The predicted-against-actual figure shows the predictions in three bands, which
# are request types. Each band's range is given by its 1st and 99th percentiles,
# where 98% of its predictions fall, and rounded to the nearest 10 days for the text.
band_of <- c("Pothole" = "1", "Graffiti - Public" = "1", "Graffiti - Private" = "1", "Graffiti - Code Enforcement" = "2", "Street Light Maintenance" = "3")
band    <- band_of[as.character(used$request_type)]
stopifnot(!anyNA(band))
bands <- do.call(rbind, lapply(sort(unique(band)), function(k) {
  p <- predicted[band == k]; q <- unname(quantile(p, c(0.01, 0.99)))
  data.frame(band = k, request_types = paste(names(band_of)[band_of == k], collapse = "; "), n = length(p),
             predicted_min = round(min(p), 1), predicted_p01 = round(q[1], 1), predicted_median = round(median(p), 1),
             predicted_p99 = round(q[2], 1), predicted_max = round(max(p), 1), shown_low = round(q[1], -1), shown_high = round(q[2], -1))
}))
write_csv(bands, file.path("output", "tables", "model_days_bands.csv"))
split_at <- bands$shown_high[bands$band == "1"]   # the top of the lowest band
big_miss <- 250                                    # a miss of 250 days or more, either way
misses <- do.call(rbind, lapply(c(FALSE, TRUE), function(above) {
  k <- if (above) predicted > split_at else predicted <= split_at
  data.frame(predicted_days = if (above) paste("above", split_at) else paste(split_at, "or below"), split_at_days = split_at, n = sum(k),
             error_sd_days = round(sd(error[k]), 1), miss_threshold_days = big_miss, misses_at_or_over_threshold = sum(abs(error[k]) >= big_miss),
             misses_percent = round(100 * mean(abs(error[k]) >= big_miss), 1))
}))
write_csv(misses, file.path("output", "tables", "model_days_misses.csv"))

# ---- Figures ----------------------------------------------------------------
points <- data.frame(actual = used[[target]], predicted = predicted, error = error)
theme_report <- theme_project(base_size = 11) + theme(plot.title = element_text(size = 12, lineheight = 1.05, margin = margin(b = 8)))
wrap <- function(x, width) paste(strwrap(x, width), collapse = "\n")
note <- "Each point is one request; darker areas hold more requests. Days for requests still open are counted to Dec 18, 2026."
ink  <- col_base[["neutral-bar"]]
grid_both <- theme(panel.grid.major = element_line(color = col_base[["gridline"]], linewidth = 0.4))
limits <- range(c(points$actual, points$predicted))
p1 <- ggplot(points, aes(actual, predicted)) +
  geom_point(size = 0.5, alpha = 0.08, color = ink, shape = 16) +
  geom_abline(slope = 1, intercept = 0, color = col_diverging[["positive"]], linewidth = 0.6) +
  annotate("text", x = 560, y = 600, label = "Predicted = actual", angle = 45, size = 3.3, color = col_diverging[["positive"]]) +
  coord_equal(xlim = limits, ylim = limits) +
  labs(title = sprintf("Predicted and actual days to close, linear regression\nR-squared %.2f, root mean squared error %.1f days", r2, rmse),
       x = "Actual days to close", y = "Predicted days to close", caption = wrap(caption_project(nrow(used), note), 108)) +
  theme_report + grid_both
save_figure(p1, "fig_model_days_pred_vs_actual", width = 6.5, height = 6.8)
p2 <- ggplot(points, aes(predicted, error)) +
  geom_point(size = 0.5, alpha = 0.08, color = ink, shape = 16) +
  geom_hline(yintercept = 0, color = col_diverging[["positive"]], linewidth = 0.6) +
  labs(title = "Prediction errors and predicted days to close, linear regression", x = "Predicted days to close", y = "Prediction error in days (actual minus predicted)",
       caption = wrap(caption_project(nrow(used), paste(note, "The line marks an error of zero.")), 108)) +
  theme_report + grid_both
save_figure(p2, "fig_model_days_residuals", width = 6.5, height = 5)

# ---- Worked examples ----------------------------------------------------------
# The middle request by request number within three types, so anyone can find
# the same ones again
example <- function(type) {
  x <- used[used$request_type == type, ]; x <- x[order(as.numeric(as.character(x$request_id))), ][ceiling(nrow(x) / 2), ]
  total <- b[["(Intercept)"]]
  out <- sprintf("| Intercept | | %s |", num(total, 4))
  for (v in predictors) {
    if (v == number) { part <- b[[number]] * x[[v]]; value <- comma(x[[v]]); how <- sprintf("%s x %s = %s", num(b[[number]], 6), value, num(part, 4)) }
    else { l <- as.character(x[[v]]); value <- l; part <- if (l == baseline[[v]]) 0 else b[[paste0(v, l)]]; how <- if (l == baseline[[v]]) "0 (comparison group)" else num(part, 4) }
    total <- total + part
    out <- c(out, sprintf("| %s | %s | %s |", shown[[v]], value, how))
  }
  from_r <- unname(predict(model, newdata = x)); stopifnot(abs(total - from_r) < 1e-8)
  c(sprintf("### Request %s: %s", x$request_id, type), "", "| Step | Value | Days |", "|---|---|---|", out,
    sprintf("| **Prediction (sum)** | | **%s** |", num(total, 2)), sprintf("| Actual days to close%s | | %s |", if (x$is_open == 1) " (still open, counted to Dec 18, 2026)" else "", comma(x[[target]])),
    sprintf("| Error (actual minus predicted) | | %s |", num(x[[target]] - total, 2)), "")
}
examples <- unlist(lapply(c("Pothole", "Graffiti - Code Enforcement", "Street Light Maintenance"), example))

# ---- Write the page -------------------------------------------------------------
block <- function(v) sprintf("  %s [%s: %s]", signed(b[terms$term[terms$predictor == v]]), shown[[v]], terms$group[terms$predictor == v])
equation <- c(sprintf("Predicted days to close = %s", num(b[["(Intercept)"]])), block("request_type"), block("council_district"), block("channel_group"),
              sprintf("  %s x [%s]", signed(b[[number]], 4), shown[[number]]), block("submit_month"))
page <- c("# Model A: days to close", "", "_Written by `scripts/13_model_days.R`. An ordinary linear regression; no interpretation is given here._", "",
  "**Target:** `days_to_close`, in days, with open requests counted to December 18, 2026.", "",
  "**Request type uses the column `request_type`.** It has the five types. `repair_group` has only three, because it combines the three graffiti services.", "",
  "## Fit", "", "| Measure | Value |", "|---|---|", sprintf("| R-squared | %.4f |", r2), sprintf("| Root mean squared error | %s days |", num(rmse)), sprintf("| Rows used | %s of %s |", comma(nrow(used)), comma(nrow(d))),
  sprintf("| Predictions below 0 days | %s of %s (%.1f%%) |", comma(sum(predicted < 0)), comma(nrow(used)), 100 * mean(predicted < 0)), "",
  "The root mean squared error is the square root of the average squared error over the rows used.", "",
  "## Rows left out", "", sprintf("%d rows were left out because a predictor is missing, as approved on 2026-12-20.", left_out), "", "| Missing variable | Rows |", "|---|---|",
  sprintf("| `%s` | %d |", number, missing_in(number)), sprintf("| `council_district` | %d (%d of them also have no backlog) |", missing_in("council_district"), fit$value[6]),
  sprintf("| `channel_group` | %d |", missing_in("channel_group")), "| `request_type`, `submit_month`, `days_to_close` | 0 |", "",
  "## Comparison groups", "", "| Predictor | Compared with |", "|---|---|", sprintf("| %s (`%s`) | %s |", shown[names(baseline)], names(baseline), ifelse(names(baseline) == "council_district", "District 3", baseline)), "",
  "## Fitted equation", "", "Each name in brackets is 1 if the request is in that group and 0 if not. The backlog is the number itself.", "", "```text", equation, "```", "",
  "The full table, with standard errors, t values and p values, is `output/tables/model_days_estimates.csv`.", "",
  "## Three worked examples", "", "Each is the middle request of its type, in order of request number. The steps use more decimals than the equation above, so that the sum matches the model.", "", examples,
  "## Figures", "", "- `output/figures/fig_model_days_pred_vs_actual.png`: predicted against actual, with the 45-degree line", "- `output/figures/fig_model_days_residuals.png`: prediction errors against predicted values")
writeLines(page, file.path("documentation", "model_days.md"))
message("Model of days to close: ", comma(nrow(used)), " rows, R-squared ", round(r2, 4), ", RMSE ", round(rmse, 2), " days. Saved documentation/model_days.md")
