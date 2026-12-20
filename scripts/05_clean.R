# 05_clean.R
# Applies the approved steps of documentation/cleaning_plan.md, in plan order.
#
# Reads:  data/processed/get_it_done_combined.rds (the three raw files stacked
#         by 02_combine_files.R, every value as downloaded)
# Writes: data/processed/get_it_done_clean.rds (one row per request)
#
# Steps and decisions (approved 2026-12-19):
#  1 A  keep requests submitted in 2025
#  2 A  keep the five pothole, graffiti and streetlight request types
#  3 A  same ID in two files: keep the newer row
#  4 A  referred requests: keep and mark
#  5 A  duplicate reports (have a parent ID): keep and mark
#  6 A  closed before submitted: keep the row, mark the values missing
#  7 A  work out days to close from the dates
#  8 A  count open requests to December 18, 2026, the last day in the files
#  9 A  waits over 365 days: keep
# 10 A  no usable location: keep, location missing
# 11 C  outside the city: keep the location and mark
# 12 A  no community or council district: keep, value stays missing
# 13 B  community names: leave as published
# 14 A  report channels with 1 or 3 requests: put in "Other"
# 15 A  crew-logged requests: keep and mark
# 16 B  untidy text: leave (step 17 removes those columns)
# 17 A  keep 13 columns
# 18 A  rename 10 columns
# 19 A  set column types
# 20 A  add the new columns
# 21 B  add the backlog in the request's own community
# 22 B  the models use every row, open requests included (no extra file)
# 23    add the backlog of the same type in the same community (approved 2026-12-20)
#
# Every step is compared with the count the plan predicted. If any count is
# different, the script stops and saves nothing.
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

in_path  <- file.path("data", "processed", "get_it_done_combined.rds")
out_path <- file.path("data", "processed", "get_it_done_clean.rds")
if (!file.exists(in_path)) stop(in_path, " is missing. Run scripts/02_combine_files.R first.")
source(file.path("scripts", "functions_city_boundary.R"), local = TRUE)

combined <- as.data.frame(readRDS(in_path))
d <- combined
num <- function(x) format(x, big.mark = ",", trim = TRUE)

# Prints the line for a step and stops if any count is not the one in the plan.
# `counts` and `expected` are named: what was counted, and what the plan said.
removed_log <- integer()
report <- function(step, before, after, removed, counts = NULL, expected = NULL) {
  bad <- before - after != removed || !identical(names(counts), names(expected)) ||
    !isTRUE(all(counts == expected))
  detail <- if (length(counts)) paste0("; ", paste0(names(counts), " ", num(counts),
                                                   " (expected ", num(expected), ")", collapse = "; ")) else ""
  line <- paste0("Step ", step, ": rows before ", num(before), ", rows after ", num(after),
                 ", rows removed ", num(before - after), " (expected ", num(removed), ")", detail)
  if (bad) stop("The count does not match the plan. Nothing was saved.\n", line, call. = FALSE)
  message(line)
  removed_log[as.character(step)] <<- before - after
}
same_rows <- function(step, counts = NULL, expected = NULL) report(step, nrow(d), nrow(d), 0, counts, expected)

if (nrow(combined) != 865037) stop("The combined file does not have 865,037 rows. Nothing was saved.")

# ---- 1. Submitted in 2025 -------------------------------------------------
n0 <- nrow(d)
d  <- d[substr(d$date_requested, 1, 4) == "2025", ]
report(1, n0, nrow(d), 475065)

# ---- 2. Five request types ------------------------------------------------
types <- c("Pothole", "Graffiti - Public", "Graffiti - Private",
           "Graffiti - Code Enforcement", "Street Light Maintenance")
n0 <- nrow(d)
d  <- d[d$service_name %in% types, ]
report(2, n0, nrow(d), 323410)

# ---- 3. Same ID in two files: keep the newer row --------------------------
# Newest first: still open, then closed in 2026, then closed in 2025
newest <- c("get_it_done_requests_open_datasd.csv",
            "get_it_done_requests_closed_2026_datasd.csv",
            "get_it_done_requests_closed_2025_datasd.csv")
keep_newer <- function(x) {
  stopifnot(x$source_file %in% newest)
  o <- order(match(x$source_file, newest))
  x[sort(o[!duplicated(x$service_request_id[o])]), ]
}
n0 <- nrow(d)
d  <- keep_newer(d)
report(3, n0, nrow(d), 4)

# ---- 4. Referred requests: mark -------------------------------------------
d$was_referred <- as.integer(d$status == "Referred")
same_rows(4, c("rows marked" = sum(d$was_referred)), c("rows marked" = 7610))

# ---- 5. Duplicate reports: mark -------------------------------------------
d$is_duplicate_report <- as.integer(!is.na(d$service_request_parent_id))
same_rows(5, c("rows marked" = sum(d$is_duplicate_report)), c("rows marked" = 9613))

# ---- 6. Closed before submitted: mark the values missing ------------------
day_in  <- as.Date(substr(d$date_requested, 1, 10))
day_out <- as.Date(d$date_closed)
wrong   <- !is.na(day_out) & day_out < day_in
d$date_closed[wrong]   <- NA
d$case_age_days[wrong] <- NA
same_rows(6, c("values changed" = sum(wrong)), c("values changed" = 0))

# ---- 7. Days to close, from the dates -------------------------------------
open_now  <- d$status %in% c("New", "In Process")
published <- as.numeric(d$case_age_days)
d$days_to_close <- as.numeric(day_out - day_in)
gap <- abs(d$days_to_close - published)[!open_now]
same_rows(7, c("closed requests that differ from the published number by 1 day" = sum(gap == 1), "by more" = sum(gap > 1)),
          c("closed requests that differ from the published number by 1 day" = 4, "by more" = 0))

# ---- 8. Open requests: count to the last day in the files -----------------
last_day <- as.Date("2026-12-18")
if (max(as.Date(substr(combined$date_requested, 1, 10))) != last_day) stop("The last day in the files is not ", last_day)
d$days_to_close[open_now] <- as.numeric(last_day - day_in[open_now])
same_rows(8, c("open requests counted" = sum(open_now), "that match the published number" = sum(d$days_to_close[open_now] == published[open_now])),
          c("open requests counted" = 4807, "that match the published number" = 4807))

# ---- 9. Waits over 365 days: keep -----------------------------------------
same_rows(9, c("values kept" = sum(d$days_to_close > 365)), c("values kept" = 6034))

# ---- 10. No usable location: keep -----------------------------------------
lat <- as.numeric(d$lat)
lng <- as.numeric(d$lng)
blank <- is.na(lat) | is.na(lng)
zero  <- !blank & (lat == 0 | lng == 0)
same_rows(10, c("locations missing" = sum(blank), "zero" = sum(zero)), c("locations missing" = 2, "zero" = 0))

# ---- 11. Outside the city: mark -------------------------------------------
d$outside_city <- NA_integer_
d$outside_city[!blank] <- as.integer(!inside_city(lng[!blank], lat[!blank]))
same_rows(11, c("rows marked" = sum(d$outside_city, na.rm = TRUE)), c("rows marked" = 12))

# ---- 12. No community or council district: keep ---------------------------
same_rows(12, c("communities missing" = sum(is.na(d$comm_plan_name)), "districts missing" = sum(is.na(d$council_district))),
          c("communities missing" = 35, "districts missing" = 18))

# ---- 13. Community names: leave as published ------------------------------
community_names <- unique(d$comm_plan_name[!is.na(d$comm_plan_name)])
same_rows(13, c("values changed" = 0, "names" = length(community_names), "names ignoring capitals" = length(unique(toupper(community_names)))),
          c("values changed" = 0, "names" = 57, "names ignoring capitals" = 57))

# ---- 14. Very small report channels: "Other" ------------------------------
small <- d$case_origin %in% c("CC Self Generate", "Email")
d$channel_group <- ifelse(small, "Other", d$case_origin)
same_rows(14, c("rows put in Other" = sum(small), "channels missing" = sum(is.na(d$channel_group))),
          c("rows put in Other" = 4, "channels missing" = 15))

# ---- 15. Crew-logged requests: mark ---------------------------------------
d$is_crew_reported <- as.integer(d$case_origin %in% "Crew/Self Generated")
same_rows(15, c("rows marked" = sum(d$is_crew_reported)), c("rows marked" = 12076))

# ---- 16. Untidy text: leave -----------------------------------------------
same_rows(16, c("values changed" = 0), c("values changed" = 0))

# ---- 17. Keep 13 columns --------------------------------------------------
keep <- c("service_request_id", "service_request_parent_id", "date_requested", "date_closed",
          "case_age_days", "service_name", "status", "lat", "lng", "council_district",
          "comm_plan_name", "case_origin", "source_file")
dropped <- setdiff(names(combined), keep)
d <- d[, c(keep, setdiff(names(d), names(combined)))]
same_rows(17, c("columns removed" = length(dropped)), c("columns removed" = 12))

# ---- 18. Clearer column names ---------------------------------------------
new_names <- c(service_request_id = "request_id", service_request_parent_id = "parent_request_id",
               date_requested = "date_submitted", case_age_days = "days_to_close_published",
               service_name = "request_type", lat = "latitude", lng = "longitude",
               comm_plan_name = "community", case_origin = "report_channel", source_file = "raw_file")
hit <- match(names(new_names), names(d))
names(d)[hit] <- unname(new_names)
same_rows(18, c("columns renamed" = sum(!is.na(hit))), c("columns renamed" = 10))

# ---- 19. Column types -----------------------------------------------------
# The publisher does not state a time zone. "UTC" here only stops R from
# shifting the clock times; they stay exactly as published.
before <- d
d$date_submitted <- as.POSIXct(d$date_submitted, format = "%Y-%m-%d %H:%M:%OS", tz = "UTC")
d$date_closed    <- as.Date(d$date_closed)
for (v in c("days_to_close_published", "latitude", "longitude")) d[[v]] <- as.numeric(d[[v]])
categories <- c("request_type", "status", "council_district", "community", "report_channel", "raw_file")
for (v in categories) d[[v]] <- factor(d[[v]])
converted <- c("date_submitted", "date_closed", "days_to_close_published", "latitude", "longitude", categories)
failed <- sum(vapply(converted, function(v) sum(is.na(d[[v]]) & !is.na(before[[v]])), 0L))
same_rows(19, c("columns converted" = length(converted), "values that failed" = failed),
          c("columns converted" = 11, "values that failed" = 0))

# ---- 20. New columns ------------------------------------------------------
# Six were made in steps 4, 5, 7, 11, 14 and 15; these are the other seven
d$open_over_30   <- as.integer(d$days_to_close > 30)
d$is_open        <- as.integer(d$status %in% c("New", "In Process"))
d$repair_group   <- factor(ifelse(d$request_type == "Pothole", "Pothole",
                           ifelse(d$request_type == "Street Light Maintenance", "Streetlight", "Graffiti")),
                           levels = c("Pothole", "Graffiti", "Streetlight"))
d$channel_group  <- factor(d$channel_group, levels = c("Mobile", "Web", "Phone", "Crew/Self Generated", "Other"))
d$submit_date    <- as.Date(format(d$date_submitted, "%Y-%m-%d"))
weekday_number   <- as.integer(format(d$submit_date, "%u"))  # 1 = Monday
d$submit_month   <- factor(month.name[as.integer(format(d$submit_date, "%m"))], levels = month.name)
day_names        <- c("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")
d$submit_weekday <- factor(day_names[weekday_number], levels = day_names)
d$submit_week    <- d$submit_date - (weekday_number - 1)
new_columns <- c("days_to_close", "open_over_30", "is_open", "was_referred", "is_duplicate_report",
                 "is_crew_reported", "outside_city", "repair_group", "channel_group",
                 "submit_date", "submit_month", "submit_weekday", "submit_week")
complete <- setdiff(new_columns, c("outside_city", "channel_group"))  # checked in steps 11 and 14
same_rows(20, c("columns added" = sum(new_columns %in% names(d)), "requests over 30 days" = sum(d$open_over_30),
                "unexpected blanks" = sum(is.na(d[complete])) + sum(is.na(d$channel_group)) - 15),
          c("columns added" = 13, "requests over 30 days" = 17950, "unexpected blanks" = 0))

# ---- 21. Backlog in the request's own community ---------------------------
# For each request: how many pothole, graffiti and streetlight requests in the
# same community were submitted before its submission day and not yet closed
# when that day began. Counted from the combined file, so requests submitted
# before 2025 are included. Repeated IDs are counted once (newer row), and
# communities are matched by their code, which has only one spelling.
past <- keep_newer(combined[combined$service_name %in% types & !is.na(combined$comm_plan_code), ])
past_in   <- as.Date(substr(past$date_requested, 1, 10))
past_out  <- as.Date(past$date_closed)
past_out[is.na(past_out)] <- as.Date("9999-12-31")           # still open
ok        <- past_out >= past_in                             # leaves out closed-before-submitted rows
code      <- combined$comm_plan_code[match(d$community, combined$comm_plan_name)]
day       <- as.integer(d$submit_date)
# mine_group and past_group say which earlier requests count for each request
count_open <- function(mine_group, past_group) {
  out <- rep(NA_integer_, length(mine_group))
  for (k in unique(mine_group[!is.na(mine_group)])) {
    mine <- which(mine_group == k)
    p    <- ok & past_group == k
    came <- sort(as.integer(past_in[p]))
    left <- sort(as.integer(past_out[p]))
    out[mine] <- findInterval(day[mine] - 1L, came) - findInterval(day[mine] - 1L, left)
  }
  if (any(out < 0, na.rm = TRUE)) stop("A backlog is below zero. Nothing was saved.")
  out
}
d$backlog_at_submission <- count_open(code, past$comm_plan_code)
same_rows(21, c("values filled" = sum(!is.na(d$backlog_at_submission)), "missing" = sum(is.na(d$backlog_at_submission))),
          c("values filled" = 66523, "missing" = 35))

# ---- 22. Rows for the models: all of them ---------------------------------
# Open requests stay in, with days counted to December 18, 2026 (step 8)
same_rows(22, c("rows for the models" = nrow(d), "open requests among them" = sum(d$is_open)),
          c("rows for the models" = 66558, "open requests among them" = 4807))

# ---- 23. Backlog of the same type in the same community --------------------
# Counted exactly as in step 21, but only requests in the same repair_group
past_type <- ifelse(past$service_name == "Pothole", "Pothole",
                    ifelse(past$service_name == "Street Light Maintenance", "Streetlight", "Graffiti"))
d$backlog_same_type_at_submission <- count_open(ifelse(is.na(code), NA, paste(code, d$repair_group)), paste(past$comm_plan_code, past_type))
same_rows(23, c("values filled" = sum(!is.na(d$backlog_same_type_at_submission)), "missing" = sum(is.na(d$backlog_same_type_at_submission)),
                "larger than the step 21 backlog" = sum(d$backlog_same_type_at_submission > d$backlog_at_submission, na.rm = TRUE)),
          c("values filled" = 66523, "missing" = 35, "larger than the step 21 backlog" = 0))

# ---- Final checks, then save ----------------------------------------------
rownames(d) <- NULL
accounted <- nrow(combined) - sum(removed_log) == nrow(d)
if (!accounted || nrow(d) != 66558 || ncol(d) != 28 || anyDuplicated(d$request_id) ||
    any(c("street_address", "public_description") %in% names(d))) {
  stop("The final checks failed. Nothing was saved.")
}
saveRDS(d, out_path)

message("\nAccounting: ", num(nrow(combined)), " raw rows",
        paste0(" - ", num(removed_log[removed_log > 0]), " (step ", names(removed_log)[removed_log > 0], ")", collapse = ""),
        " = ", num(nrow(d)), " rows")
message("Headline: ", num(nrow(d)), " requests; median ", median(d$days_to_close), " days; ",
        num(sum(d$open_over_30)), " open over 30 days (", sprintf("%.1f%%", 100 * mean(d$open_over_30)), ")")
message("Saved ", out_path, " (", ncol(d), " columns).")
