# 08_explore.R
# Computes one summary table for each of sub-questions 1 to 12 in
# documentation/eda_plan.md and saves it in output/tables as eda_q01_... to
# eda_q12_.... Then, for sub-question 13, computes the correlation matrix of
# the numeric variables, draws it as a heat map in output/figures, lists the stronger pairs, and
# compares it with the matrix from before cleaning. No interpretation.
#
# Reads: data/processed/get_it_done_clean.rds, documentation/codebook_labels.csv
#        and, for the comparison only, data/processed/get_it_done_combined.rds
#
# Rules followed:
# - Every mean, median and percentage has the number of requests (n) beside it.
#   Percentages also show the count on top of the division.
# - A group with fewer than 30 rows is marked in the small_group column.
# - Column headings use the labels in documentation/codebook_labels.csv.
# - Rows with a missing value in a grouping column are left out of that table
#   only. eda_index.csv lists how many, and why.
# - Locations are counted in grid squares of 0.01 degrees (about 1 km). No
#   single request's coordinates are saved.
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

library(readr)
source(file.path("scripts", "figure_style.R"), local = TRUE)  # the look of every figure; loads ggplot2

in_path    <- file.path("data", "processed", "get_it_done_clean.rds")
label_path <- file.path("documentation", "codebook_labels.csv")
out_dir    <- file.path("output", "tables")
for (p in c(in_path, label_path)) if (!file.exists(p)) stop(p, " is missing.")

d      <- readRDS(in_path)
labels <- as.data.frame(read_csv(label_path, col_types = cols(.default = col_character())))
lab    <- function(v) {
  found <- labels$label[match(v, labels$variable)]
  if (anyNA(found)) stop("No codebook label for ", v)
  found
}

# ---- Helpers --------------------------------------------------------------
n_name      <- "n (requests)"
median_name <- paste0(lab("days_to_close"), " - median")
over_name   <- paste0(lab("open_over_30"), " - count")
share_name  <- paste0(lab("open_over_30"), " - % of n")
percent     <- function(top, n) round(100 * top / n, 1)
flag        <- function(n) ifelse(n < 30, "FLAG: n < 30", "")

# One row per group: n, median days, count and share over 30 days
summarise <- function(x, by) {
  parts <- split(seq_len(nrow(x)), lapply(by, function(v) droplevels(factor(x[[v]]))), drop = TRUE, sep = "\001")
  first <- vapply(parts, `[`, 0L, 1L)
  out   <- lapply(by, function(v) x[[v]][first])
  names(out) <- by
  out <- as.data.frame(out)
  out$n    <- unname(lengths(parts))
  out$med  <- unname(vapply(parts, function(i) median(x$days_to_close[i]), 0))
  out$over <- unname(vapply(parts, function(i) sum(x$open_over_30[i]), 0L))
  out
}
# Puts the standard columns in order, with codebook labels as headings
finish <- function(s, by, median = TRUE, share = TRUE) {
  out <- setNames(lapply(by, function(v) as.character(s[[v]])), lab(by))
  out[[n_name]] <- s$n
  if (median) out[[median_name]] <- s$med
  if (share) {
    out[[over_name]]  <- s$over
    out[[share_name]] <- percent(s$over, s$n)
  }
  out$small_group <- flag(s$n)
  as.data.frame(out, check.names = FALSE)
}

index <- NULL
save_table <- function(q, name, tab, used, why = "None left out") {
  file <- sprintf("eda_q%02d_%s.csv", q, name)
  write_csv(tab, file.path(out_dir, file), na = "")
  index <<- rbind(index, data.frame(`Sub-question` = q, File = file, `Table rows` = nrow(tab),
    `Requests used` = used, `Requests left out` = nrow(d) - used, Why = why,
    `Flagged rows (n < 30)` = sum(tab$small_group != ""), check.names = FALSE))
  message("Saved ", file, ": ", nrow(tab), " rows, ", format(used, big.mark = ","), " requests used, ",
          nrow(d) - used, " left out (", why, ")")
}

# ---- 1. Spread of days to close -------------------------------------------
x <- d$days_to_close
q <- unname(quantile(x, c(0.25, 0.75)))  # same method as QUARTILE.INC in a spreadsheet
t1 <- data.frame(Statistic = c("Minimum", "First quartile", "Median", "Mean", "Third quartile", "Maximum"),
                 value = c(min(x), q[1], median(x), round(mean(x), 1), q[2], max(x)), n = length(x))
names(t1) <- c("Statistic", lab("days_to_close"), n_name)
t1$small_group <- flag(length(x))
save_table(1, "days_spread", t1, nrow(d))

# ---- 2. Open more than 30 days, and still open ----------------------------
over <- d$open_over_30 == 1
open <- d$is_open == 1
counts <- c(sum(!over & !open), sum(over & !open), sum(!over & open), sum(over & open), sum(over), sum(open))
t2 <- data.frame(Group = c("Closed or referred within 30 days", "Closed or referred after more than 30 days", "Still open, 30 days or fewer",
                           "Still open, more than 30 days", paste0("Total: ", lab("open_over_30")), paste0("Total: ", lab("is_open"))),
                 Count = counts, n = nrow(d), share = percent(counts, nrow(d)))
names(t2)[3:4] <- c(n_name, "% of n")
t2$small_group <- flag(nrow(d))
save_table(2, "over_30_and_open", t2, nrow(d))

# ---- 3. By request type ---------------------------------------------------
whole <- summarise(d, "repair_group")
whole$request_type <- "All types in this group"
each  <- summarise(d, c("repair_group", "request_type"))
each$request_type <- as.character(each$request_type)
each  <- each[as.character(each$repair_group) == "Graffiti", ]  # the other groups hold one type each
both  <- rbind(whole[names(each)], each)
both  <- both[order(both$repair_group, both$request_type != "All types in this group", both$request_type), ]
save_table(3, "request_type", finish(both, c("repair_group", "request_type")), nrow(d))

# ---- 4. By community ------------------------------------------------------
has_community <- d[!is.na(d$community), ]
no_community  <- "no community recorded"
s4 <- summarise(has_community, "community")
s4 <- s4[order(-s4$med, -s4$over / s4$n, as.character(s4$community)), ]
t4 <- cbind(`Rank by median` = rank(-s4$med, ties.method = "min"), finish(s4, "community"))
save_table(4, "community", t4, nrow(has_community), no_community)

# ---- 5. Map grid ----------------------------------------------------------
located <- d[!is.na(d$latitude) & !is.na(d$longitude), ]
located$latitude  <- round(located$latitude, 2)
located$longitude <- round(located$longitude, 2)
s5 <- summarise(located, c("latitude", "longitude"))
outside <- aggregate(outside_city ~ latitude + longitude, data = located, FUN = sum)
s5$outside <- outside$outside_city[match(paste(s5$latitude, s5$longitude), paste(outside$latitude, outside$longitude))]
s5 <- s5[order(-s5$over / s5$n, -s5$n, s5$latitude, s5$longitude), ]
t5 <- finish(s5, c("latitude", "longitude"), median = FALSE)
t5[[1]] <- sprintf("%.2f", s5$latitude)
t5[[2]] <- sprintf("%.2f", s5$longitude)
names(t5)[1:2] <- paste0(names(t5)[1:2], " - grid square centre")
t5 <- cbind(t5[names(t5) != "small_group"], setNames(data.frame(s5$outside), paste0(lab("outside_city"), " - count")), t5["small_group"])
save_table(5, "map_grid", t5, nrow(located), "no location recorded")

# ---- 6. By report channel -------------------------------------------------
has_channel <- d[!is.na(d$channel_group), ]
t6a <- finish(summarise(has_channel, "channel_group"), "channel_group")
t6b <- finish(summarise(d, "is_crew_reported"), "is_crew_reported")
t6b[[1]] <- ifelse(t6b[[1]] == "1", "Yes", "No")
names(t6a)[1] <- names(t6b)[1] <- "Group"
t6 <- rbind(cbind(`Grouped by` = lab("channel_group"), t6a), cbind(`Grouped by` = lab("is_crew_reported"), t6b))
save_table(6, "report_channel", t6, nrow(has_channel), "no channel recorded; left out of the channel rows only, and counted as No in the crew rows")

# ---- 7. By month submitted ------------------------------------------------
s7 <- summarise(d, "submit_month")
save_table(7, "month", finish(s7[order(s7$submit_month), ], "submit_month"), nrow(d))

# ---- 8. By community and request type -------------------------------------
s8 <- summarise(has_community, c("repair_group", "community"))
s8 <- s8[order(s8$repair_group, -s8$med, as.character(s8$community)), ]
save_table(8, "community_by_type", finish(s8, c("repair_group", "community"), share = FALSE), nrow(has_community), no_community)

# ---- 9. By month and request type -----------------------------------------
s9 <- summarise(d, c("repair_group", "submit_month"))
s9 <- s9[order(s9$repair_group, s9$submit_month), ]
save_table(9, "month_by_type", finish(s9, c("repair_group", "submit_month"), median = FALSE), nrow(d))

# ---- 10. By report channel and request type -------------------------------
s10 <- summarise(has_channel, c("repair_group", "channel_group"))
s10 <- s10[order(s10$repair_group, s10$channel_group), ]
save_table(10, "channel_by_type", finish(s10, c("repair_group", "channel_group"), share = FALSE), nrow(has_channel), "no channel recorded")

# ---- 11. With and without three groups ------------------------------------
referred  <- d$was_referred == 1
duplicate <- d$is_duplicate_report == 1
crew      <- d$is_crew_reported == 1
versions  <- list("All requests" = rep(TRUE, nrow(d)), "Without referred" = !referred,
                  "Without duplicate reports" = !duplicate, "Without crew-logged" = !crew,
                  "Without any of the three" = !referred & !duplicate & !crew)
t11 <- do.call(rbind, lapply(names(versions), function(v) {
  i <- versions[[v]]
  data.frame(v, sum(i), median(d$days_to_close[i]), sum(d$open_over_30[i]), percent(sum(d$open_over_30[i]), sum(i)), flag(sum(i)))
}))
names(t11) <- c("Requests included", n_name, median_name, over_name, share_name, "small_group")
save_table(11, "scope_check", t11, nrow(d), "None left out of the first row; the other rows leave out what they name")

# ---- 12. Over 30 days by community: closed late or still open -------------
s12 <- summarise(has_community, "community")
late_open <- tapply(has_community$open_over_30 * has_community$is_open, has_community$community, sum)
s12$open <- as.integer(late_open[as.character(s12$community)])
s12$late <- s12$over - s12$open
s12 <- s12[order(-s12$over / s12$n, as.character(s12$community)), ]
t12 <- data.frame(as.character(s12$community), s12$n, s12$late, percent(s12$late, s12$n), s12$open, percent(s12$open, s12$n),
                  s12$over, percent(s12$over, s12$n), ifelse(s12$over > 0, percent(s12$open, s12$over), NA), flag(s12$n))
names(t12) <- c(lab("community"), n_name, "Closed or referred after more than 30 days - count", "Closed or referred after more than 30 days - % of n",
                "Still open, more than 30 days - count", "Still open, more than 30 days - % of n",
                over_name, share_name, "Still open - % of the requests over 30 days", "small_group")
save_table(12, "community_still_open", t12, nrow(has_community), no_community)

write_csv(index, file.path(out_dir, "eda_index.csv"))
message("Saved eda_index.csv, the list of tables.")

# ---- Correlation matrix ---------------------------------------------------
# Every numeric column of the clean file, which includes every 0/1 column.
# Left out: request IDs, dates, and categories (council district is a label,
# not a quantity). Pearson correlations; each pair uses the rows where both
# variables are present.
first    <- c("days_to_close", "open_over_30")  # the two targets come first
numeric  <- names(d)[vapply(d, is.numeric, TRUE)]
vars     <- c(first, setdiff(numeric, first))
two_only <- names(d)[vapply(d, function(x) length(unique(x[!is.na(x)])) == 2, TRUE)]
flags    <- vars[vapply(d[vars], function(x) all(x %in% c(0, 1, NA)), TRUE)]
if (!setequal(two_only, flags)) stop("A two-category variable is not coded 0 and 1: ", paste(setdiff(two_only, flags), collapse = ", "))
constant <- vars[vapply(d[vars], function(x) var(x, na.rm = TRUE) == 0, TRUE)]
if (length(constant)) stop("These variables never change, so they have no correlation: ", paste(constant, collapse = ", "))

m <- as.matrix(d[vars])
r <- cor(m, use = "pairwise.complete.obs")
n <- crossprod(!is.na(m))  # rows behind each correlation

save_matrix <- function(x, file) {
  out <- data.frame(Variable = lab(vars), x, check.names = FALSE)
  names(out)[-1] <- lab(vars)
  write_csv(out, file.path(out_dir, file))
}
fixed <- function(x, digits) sub("^-(0\\.0+)$", "\\1", formatC(x, format = "f", digits = digits))  # no 1e-5 and no -0.00
r_text <- r
r_text[] <- fixed(r, 4)
save_matrix(r_text, "eda_correlation_matrix.csv")
save_matrix(n, "eda_correlation_n.csv")
message("Correlation matrix: ", length(vars), " variables, ", format(nrow(d), big.mark = ","), " rows; rows per pair from ",
        format(min(n), big.mark = ","), " to ", format(max(n), big.mark = ","))

# ---- Pairs linked by definition -------------------------------------------
# Some pairs are linked by how the variables are defined, so they are marked
linked <- list(c("days_to_close", "open_over_30", "open_over_30 is calculated from days_to_close"),
               c("days_to_close", "days_to_close_published", "Two versions of the same number"),
               c("open_over_30", "days_to_close_published", "open_over_30 is calculated from days_to_close, which matches the published number"),
               c("days_to_close", "is_open", "Open requests are counted to Dec 18, 2026, so each has at least 352 days"),
               c("days_to_close_published", "is_open", "Open requests are counted to Dec 18, 2026, so each has at least 352 days"),
               c("open_over_30", "is_open", "Every open request is past 30 days, because of the counting date"),
               c("backlog_at_submission", "backlog_same_type_at_submission", "The backlog of all types includes the backlog of the same type"),
               c("was_referred", "is_open", "Both come from status, and a request has one status"))
if (min(d$days_to_close[d$is_open == 1]) < 352) stop("An open request has fewer than 352 days. Update the note in this script.")
is_linked <- function(a, b) any(vapply(linked, function(k) setequal(k[1:2], c(a, b)), TRUE))

# ---- Heat map (Figure 13) -------------------------------------------------
# Made for a report column 6.5 inches wide. Each pair is drawn once. The names
# are short forms of the codebook labels, and related variables sit together.
short <- c(days_to_close = "Days to close", days_to_close_published = "Days to close, as published", open_over_30 = "Open over 30 days",
           is_open = "Still open", is_duplicate_report = "Duplicate report", backlog_same_type_at_submission = "Backlog, same type",
           backlog_at_submission = "Backlog, all types", is_crew_reported = "Crew-logged", was_referred = "Referred",
           latitude = "Latitude", longitude = "Longitude", outside_city = "Outside the city")
if (!setequal(names(short), vars)) stop("The heat map's short names do not match the variables: ", paste(setdiff(union(names(short), vars), intersect(names(short), vars)), collapse = ", "))
cells <- expand.grid(row = 2:length(short), column = 1:(length(short) - 1))
cells <- cells[cells$row > cells$column, ]
cells$a <- names(short)[cells$row]
cells$b <- names(short)[cells$column]
cells$r <- r[cbind(match(cells$a, vars), match(cells$b, vars))]
cells$linked <- mapply(is_linked, cells$a, cells$b)
heat_title <- "Apart from pairs linked by definition, the strongest correlations with being open more than 30 days are 0.29 for duplicate reports and -0.29 for crew-logged requests."

# Stop if the numbers typed in the title no longer match the data
with_late <- cells[!cells$linked & (cells$a == "open_over_30" | cells$b == "open_over_30"), ]
with_late$other <- ifelse(with_late$a == "open_over_30", with_late$b, with_late$a)
strongest <- with_late[order(-abs(with_late$r)), ][1:2, ]
stopifnot(setequal(strongest$other, c("is_duplicate_report", "is_crew_reported")),
          round(strongest$r[strongest$other == "is_duplicate_report"], 2) == 0.29, round(strongest$r[strongest$other == "is_crew_reported"], 2) == -0.29)

heat <- ggplot(cells, aes(column, row)) +
  geom_tile(data = cells[!cells$linked, ], aes(fill = r), color = "white", linewidth = 0.6) +
  geom_tile(data = cells[cells$linked, ], fill = "white", color = col_base[["text-secondary"]], linewidth = 0.4, width = 0.9, height = 0.9) +
  geom_text(aes(label = fixed(r, 2)), size = 8 / .pt, color = col_base[["text"]]) +
  annotate("tile", x = 6.35, y = 4.6, width = 0.7, height = 0.7, fill = "white", color = col_base[["text-secondary"]], linewidth = 0.4) +
  annotate("text", x = 6.9, y = 4.6, label = "Outlined: linked by definition", hjust = 0, size = 9 / .pt, color = col_base[["text"]]) +
  scale_fill_correlation(guide = guide_colorbar(direction = "horizontal", title.position = "top")) +
  scale_x_continuous(breaks = 1:(length(short) - 1), labels = unname(short)[-length(short)], expand = c(0, 0)) +
  scale_y_reverse(breaks = 2:length(short), labels = unname(short)[-1], expand = expansion(add = 0.03)) +
  labs(title = paste(strwrap(heat_title, 68), collapse = "\n"), x = NULL, y = NULL,
       caption = paste(strwrap(caption_project(nrow(d), paste0(
         "Pearson correlations, with all three request types combined. Each pair uses the ", format(min(n), big.mark = ","), " to ", format(max(n), big.mark = ","),
         " requests where both values are present. Backlog is the number of requests open in the same community when a request was submitted. ",
         "Yes/no variables are coded 1 for yes. Outlined pairs are related by how they are calculated.")), 108), collapse = "\n")) +
  theme_project(base_size = 11) +
  theme(panel.grid.major = element_blank(), plot.title = element_text(size = 12, lineheight = 1.05, margin = margin(b = 8)),
        axis.text.x = element_text(size = 9, angle = 45, hjust = 1, vjust = 1), axis.text.y = element_text(size = 9),
        legend.position = "inside", legend.position.inside = c(0.98, 0.97), legend.justification = c(1, 1),
        legend.title = element_text(size = 9), legend.text = element_text(size = 9), legend.key.width = unit(0.9, "cm"), legend.key.height = unit(0.3, "cm"))
save_figure(heat, "eda_correlation_heatmap", width = 6.5, height = 6.6)

# ---- Pairs of 0.2 or more in absolute value -------------------------------
at    <- which(upper.tri(r) & abs(r) >= 0.2, arr.ind = TRUE)
pairs <- data.frame(a = vars[at[, 1]], b = vars[at[, 2]], r = r[at], n = n[at])
pairs <- pairs[order(-abs(pairs$r)), ]
pairs$note <- vapply(seq_len(nrow(pairs)), function(i) {
  hit <- vapply(linked, function(k) setequal(k[1:2], c(pairs$a[i], pairs$b[i])), TRUE)
  if (any(hit)) linked[[which(hit)]][3] else ""
}, "")
write_csv(data.frame(`Variable 1` = lab(pairs$a), `Variable 2` = lab(pairs$b), Correlation = fixed(pairs$r, 4),
                     `n (requests)` = pairs$n, `Linked by definition` = pairs$note, check.names = FALSE),
          file.path(out_dir, "eda_correlation_pairs.csv"), na = "")
message("Pairs of 0.2 or more in absolute value: ", nrow(pairs), " of ", choose(length(vars), 2))

# ---- Backlog correlations within each request type ------------------------
backlogs <- c("backlog_same_type_at_submission", "backlog_at_submission")
groups   <- c(list("All types pooled" = rep(TRUE, nrow(d))), lapply(split(seq_len(nrow(d)), d$repair_group), function(i) seq_len(nrow(d)) %in% i))
by_type  <- do.call(rbind, lapply(backlogs, function(b) do.call(rbind, lapply(names(groups), function(g) {
  i <- groups[[g]] & !is.na(d[[b]])
  data.frame(lab(b), g, sum(i), fixed(cor(d[[b]][i], d$days_to_close[i]), 4), fixed(cor(d[[b]][i], d$open_over_30[i]), 4), flag(sum(i)))
}))))
names(by_type) <- c("Backlog counted", lab("repair_group"), n_name, paste0("Correlation with: ", lab(first)), "small_group")
write_csv(by_type, file.path(out_dir, "eda_backlog_by_type.csv"), na = "")
message("Saved eda_backlog_by_type.csv: ", nrow(by_type), " rows")

# ---- Comparison with the matrix from before cleaning (Prompt 2.3) ---------
# Prompt 2.3 used four variables on the 66,562 requests in scope before
# cleaning, and saved nothing. It is rebuilt here from the combined file and
# must match the values printed at the time.
before <- as.data.frame(readRDS(file.path("data", "processed", "get_it_done_combined.rds")))
before <- before[substr(before$date_requested, 1, 4) == "2025" & grepl("^(Pothole|Graffiti|Street Light)", before$service_name), ]
old <- data.frame(days_to_close = as.numeric(before$case_age_days), latitude = as.numeric(before$lat), longitude = as.numeric(before$lng))
old$open_over_30 <- as.integer(old$days_to_close > 30)
compare <- data.frame(a = c("days_to_close", "days_to_close", "days_to_close", "open_over_30", "open_over_30", "latitude"),
                      b = c("open_over_30", "latitude", "longitude", "latitude", "longitude", "longitude"),
                      printed = c(0.7095, 0.0958, -0.0862, 0.0839, -0.0845, -0.3369))
r_old <- cor(as.matrix(old), use = "pairwise.complete.obs")
n_old <- crossprod(!is.na(as.matrix(old)))
key   <- cbind(compare$a, compare$b)
if (nrow(old) != 66562 || any(round(r_old[key], 4) != compare$printed)) stop("The rebuilt matrix does not match the one from Prompt 2.3.")
change <- r[key] - r_old[key]
write_csv(data.frame(`Variable 1` = lab(compare$a), `Variable 2` = lab(compare$b), `Before cleaning (Prompt 2.3)` = fixed(r_old[key], 4),
                     `n before` = n_old[key], `After cleaning` = fixed(r[key], 4), `n after` = n[key], Change = fixed(change, 6),
                     `Changed by more than 0.05` = ifelse(abs(change) > 0.05, "Yes", "No"), check.names = FALSE),
          file.path(out_dir, "eda_correlation_before_after.csv"))
message("Compared with Prompt 2.3: ", length(change), " pairs, ", sum(abs(change) > 0.05), " changed by more than 0.05; largest change ",
        format(max(abs(change)), digits = 2, scientific = FALSE), "; not in Prompt 2.3: ", paste(setdiff(vars, names(old)), collapse = ", "))
message("No data was changed.")
