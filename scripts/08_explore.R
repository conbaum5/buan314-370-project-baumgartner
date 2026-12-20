# 08_explore.R
# Computes one summary table for each of the 12 sub-questions in
# documentation/eda_plan.md and saves it in output/tables as eda_q01_... to
# eda_q12_.... Numbers only: no interpretation and no charts.
#
# Reads: data/processed/get_it_done_clean.rds and documentation/codebook_labels.csv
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
message("Saved eda_index.csv, the list of tables. No data was changed.")
