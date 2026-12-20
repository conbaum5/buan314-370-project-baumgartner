# 12_candidate_predictors.R
# Works out the evidence for each variable that could predict how long a
# request takes, measured at the moment it is submitted. Nothing is fitted:
# these are correlations, group averages and counts only.
#
# Reads:  data/processed/get_it_done_clean.rds
#         documentation/codebook_labels.csv
# Writes: output/tables/candidate_predictors.csv         one row per variable and target
#         output/tables/candidate_predictor_levels.csv   averages for every category
#         output/tables/candidate_predictor_pairs.csv    how closely the candidates go together
#
# How the evidence is measured:
# - A number (or a 0/1 variable): its Pearson correlation with the target.
# - A category: the average of the target in each group, and the gap between the
#   highest and the lowest group with 30 or more requests.
# - Both: the share of the target's variation that goes with the variable. For a
#   number it is the correlation squared. For a category it is the variation
#   between the group averages divided by the total variation (eta squared).
# - Two candidates: correlation (two numbers), Cramer's V (two categories) or the
#   square root of eta squared (one of each). All run from 0 to 1 in size.
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

library(readr)

d       <- readRDS(file.path("data", "processed", "get_it_done_clean.rds"))
labels  <- read_csv(file.path("documentation", "codebook_labels.csv"), show_col_types = FALSE)
label   <- function(v) labels[[2]][match(v, labels[[1]])]
targets <- c("days_to_close", "open_over_30")
min_n   <- 30  # smaller groups are kept in the tables but not used for the gap

# Every variable looked at, and whether it is known when a request is submitted
known <- c(request_type = "yes", repair_group = "yes", community = "yes", council_district = "yes", channel_group = "yes",
           is_crew_reported = "yes", submit_month = "yes", submit_weekday = "yes", backlog_same_type_at_submission = "yes",
           backlog_at_submission = "yes", latitude = "yes", longitude = "yes", outside_city = "yes",
           is_duplicate_report = "no: decided after submission", was_referred = "no: comes from the later status",
           status = "no: changes after submission; version of the target", is_open = "no: known only on Dec 18, 2026; version of the target",
           days_to_close_published = "no: version of the target", days_to_close = "no: version of the target", open_over_30 = "no: version of the target")
vars    <- names(known)
is_cat  <- vapply(d[vars], function(x) !is.numeric(x), TRUE)

# ---- Evidence for each target ---------------------------------------------
eta_squared <- function(y, g) {
  keep <- !is.na(g) & !is.na(y); y <- y[keep]; g <- as.character(g[keep])
  size <- tapply(y, g, length); average <- tapply(y, g, mean)
  sum(size * (average - mean(y))^2) / sum((y - mean(y))^2)
}
levels_table <- do.call(rbind, lapply(vars[is_cat], function(v) {
  g <- as.character(d[[v]])
  do.call(rbind, lapply(sort(unique(g[!is.na(g)])), function(l) { x <- d[which(g == l), ]
    data.frame(variable = v, group = l, n = nrow(x), mean_days = round(mean(x$days_to_close), 1), over_30_count = sum(x$open_over_30),
               over_30_percent = round(100 * mean(x$open_over_30), 1), small_group = if (nrow(x) < min_n) "FLAG: n < 30" else "")
  }))
}))
evidence <- do.call(rbind, lapply(targets, function(t) {
  out <- do.call(rbind, lapply(setdiff(vars, t), function(v) {
    x <- d[[v]]; y <- d[[t]]; keep <- !is.na(x)
    row <- data.frame(target = t, variable = v, label = label(v), kind = if (is_cat[[v]]) "category" else "number", n = sum(keep),
                      correlation = NA, groups = NA, highest_group = NA, highest_n = NA, highest_average = NA,
                      lowest_group = NA, lowest_n = NA, lowest_average = NA, gap = NA)
    if (is_cat[[v]]) {
      g <- as.character(x[keep]); size <- tapply(y[keep], g, length); average <- tapply(y[keep], g, mean)
      if (t == "open_over_30") average <- 100 * average  # in percent
      big <- which(size >= min_n); hi <- big[which.max(average[big])]; lo <- big[which.min(average[big])]
      row$groups <- length(size)
      row$highest_group <- names(size)[hi]; row$highest_n <- size[[hi]]; row$highest_average <- round(average[[hi]], 1)
      row$lowest_group  <- names(size)[lo]; row$lowest_n  <- size[[lo]]; row$lowest_average  <- round(average[[lo]], 1)
      row$gap <- round(average[[hi]] - average[[lo]], 1)
      row$variation_percent <- round(100 * eta_squared(y, x), 2)
    } else {
      r <- cor(x[keep], y[keep]); row$correlation <- round(r, 4); row$variation_percent <- round(100 * r^2, 2)
    }
    row$known_at_submission <- known[[v]]
    row
  }))
  out[order(-out$variation_percent), ]
}))

# ---- How closely the candidates go together --------------------------------
cramers_v <- function(a, b) {
  x <- table(as.character(a), as.character(b)); expected <- outer(rowSums(x), colSums(x)) / sum(x)
  sqrt(sum((x - expected)^2 / expected) / (sum(x) * (min(dim(x)) - 1)))
}
pool  <- vars[!grepl("version of the target", known)]
pairs <- do.call(rbind, combn(pool, 2, simplify = FALSE, FUN = function(p) {
  a <- d[[p[1]]]; b <- d[[p[2]]]; keep <- !is.na(a) & !is.na(b); a <- a[keep]; b <- b[keep]
  kinds <- sum(is_cat[p])
  value <- if (kinds == 0) cor(a, b) else if (kinds == 2) cramers_v(a, b) else if (is_cat[[p[1]]]) sqrt(eta_squared(b, a)) else sqrt(eta_squared(a, b))
  data.frame(variable_1 = p[1], variable_2 = p[2], measure = c("correlation", "square root of eta squared", "Cramer's V")[kinds + 1], n = sum(keep), value = round(value, 4),
             # Blank where one variable never changes among the shared rows: the
             # 12 requests outside the city have no council district
             flag = if (is.na(value)) "cannot be measured" else if (abs(value) > 0.8) "FLAG: above 0.8" else "")
}))
pairs <- pairs[order(-abs(pairs$value)), ]

# ---- Save ------------------------------------------------------------------
save <- function(x, file) {
  write_csv(x, file.path("output", "tables", file), na = "")
  message("Saved ", file, ": ", nrow(x), " rows")
}
save(evidence, "candidate_predictors.csv")
save(levels_table, "candidate_predictor_levels.csv")
save(pairs, "candidate_predictor_pairs.csv")
message("Nothing was fitted and no data was changed.")
