# 03_provenance_checks.R
# Measures facts about the raw Get It Done files that the publisher's pages do
# not state, to support documentation/data_provenance.md.
# Writes output/tables/provenance_checks.csv (counts and dates only: no
# addresses, descriptions or other personal information), and
# output/tables/dashboard_comparison.csv (the City dashboard's 2025 count against the files).
#
# Rules followed:
# - The raw files are only read, never changed. Nothing is dropped or recoded.
# - Every column is read as text. Dates are written year-month-day, so their
#   alphabetical order is also their date order; the script checks this.
# - City limits: each report's latitude and longitude is compared with the City
#   of San Diego boundary in data/raw/Municipal_Boundaries.geojson. The test
#   draws a line east from the point and counts how many times it crosses the
#   boundary: an odd number means inside, an even number means outside.
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

library(readr)

raw_dir  <- file.path("data", "raw")
out_path <- file.path("output", "tables", "provenance_checks.csv")

files <- c("get_it_done_requests_closed_2025_datasd.csv",
           "get_it_done_requests_closed_2026_datasd.csv",
           "get_it_done_requests_open_datasd.csv")

# inside_city(lng, lat): TRUE for each point inside the City of San Diego
source(file.path("scripts", "functions_city_boundary.R"), local = TRUE)

# One result per row: which file, what was measured, for which value, the result
result <- function(file, measure, value, n) {
  data.frame(file = file, measure = measure, value = value,
             result = as.character(n), stringsAsFactors = FALSE)
}

# Counts of each value in a column, with blanks shown as "(blank)"
count_values <- function(file, measure, x) {
  x[is.na(x)] <- "(blank)"
  t <- sort(table(x), decreasing = TRUE)
  result(file, measure, names(t), as.integer(t))
}

check_file <- function(f) {
  path <- file.path(raw_dir, f)
  if (!file.exists(path)) stop(path, " is missing. Run scripts/01_download_data.R first.")
  d <- read_csv(path, col_types = cols(.default = col_character()), progress = FALSE)
  if (nrow(problems(d)) > 0) stop("Problems reading ", path)

  out <- list(result(f, "rows", "", nrow(d)))
  for (v in c("date_requested", "date_closed")) {
    x <- d[[v]]
    x <- x[!is.na(x)]
    if (!all(grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}", x))) stop("Unexpected date format in ", v, " of ", f)
    out <- c(out, list(
      result(f, paste0(v, "_earliest"), "", if (length(x)) min(x) else "none"),
      result(f, paste0(v, "_latest"),   "", if (length(x)) max(x) else "none"),
      result(f, paste0(v, "_blank"),    "", nrow(d) - length(x))
    ))
  }

  years <- count_values(f, "rows_by_year_requested", substr(d$date_requested, 1, 4))
  lat   <- suppressWarnings(as.numeric(d$lat))
  lng   <- suppressWarnings(as.numeric(d$lng))
  blank <- function(v) sum(is.na(d[[v]]))

  usable  <- !(is.na(lat) | is.na(lng) | lat == 0 | lng == 0)
  started <- Sys.time()
  outside <- rep(NA, nrow(d))
  outside[usable] <- !inside_city(lng[usable], lat[usable])
  message(f, ": compared ", sum(usable), " locations with the city boundary in ",
          round(as.numeric(difftime(Sys.time(), started, units = "secs")), 1), " seconds")
  no_district <- is.na(d$council_district)
  in_2025     <- substr(d$date_requested, 1, 4) == "2025"

  out <- c(out, list(
    years[order(years$value), ],
    count_values(f, "rows_by_case_origin", d$case_origin),
    count_values(f, "rows_by_status", d$status),
    result(f, "lat_or_lng_blank_or_zero", "", sum(!usable)),
    result(f, "inside_city_boundary", "", sum(!outside, na.rm = TRUE)),
    result(f, "outside_city_boundary", "", sum(outside, na.rm = TRUE)),
    result(f, "outside_city_boundary", "council_district blank", sum(outside & no_district, na.rm = TRUE)),
    result(f, "outside_city_boundary", "council_district given", sum(outside & !no_district, na.rm = TRUE)),
    result(f, "inside_city_boundary", "council_district blank", sum(!outside & no_district, na.rm = TRUE)),
    result(f, "outside_city_boundary", "submitted in 2025", sum(outside & in_2025, na.rm = TRUE)),
    result(f, "council_district_blank", "", blank("council_district")),
    result(f, "comm_plan_name_blank", "", blank("comm_plan_name"))
  ))
  do.call(rbind, out)
}

checks <- do.call(rbind, lapply(files, check_file))

dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
write_csv(checks, out_path)

print(checks, row.names = FALSE, right = FALSE)
message("Saved ", out_path)

# ---- Comparison with the City's dashboard ------------------------------------
# The dashboard count was read from the City's chart on December 19, 2026 and is
# recorded in documentation/data_provenance.md; the file count is measured above.
prov   <- paste(readLines(file.path("documentation", "data_provenance.md"), warn = FALSE), collapse = " ")
dash   <- regmatches(prov, regexpr("Dashboard counts [0-9,]+ reports requested in 2025", prov))
if (length(dash) != 1) stop("The dashboard count is missing from documentation/data_provenance.md.")
dash_n <- as.numeric(gsub("[^0-9]", "", sub(" reports.*", "", dash)))
file_n <- sum(as.numeric(checks$result[checks$measure == "rows_by_year_requested" & checks$value == "2025"]))
dashboard <- data.frame(
  measure = c("Requests submitted in 2025, City dashboard", "Rows submitted in 2025, the three files", "Dashboard minus files", "Difference as % of the files"),
  value   = c(dash_n, file_n, dash_n - file_n, round(100 * (dash_n - file_n) / file_n, 2)),
  source  = c("City of San Diego Get It Done dashboard, read on 2026-12-19 (recorded in documentation/data_provenance.md)",
              "Measured in this script: rows_by_year_requested = 2025, summed over the three files", "Calculated", "Calculated"))
write_csv(dashboard, file.path("output", "tables", "dashboard_comparison.csv"))
message("Saved output/tables/dashboard_comparison.csv")
