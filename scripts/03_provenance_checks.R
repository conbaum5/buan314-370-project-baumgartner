# 03_provenance_checks.R
# Measures facts about the raw Get It Done files that the publisher's pages do
# not state, to support documentation/data_provenance.md.
# Writes output/tables/provenance_checks.csv (counts and dates only: no
# addresses, descriptions or other personal information).
#
# Rules followed:
# - The raw files are only read, never changed. Nothing is dropped or recoded.
# - Every column is read as text. Dates are written year-month-day, so their
#   alphabetical order is also their date order; the script checks this.
# - Not measured: whether each report is inside the city limits. That needs a
#   mapping package (sf), which is not installed. Blank council districts and
#   community plan areas are counted instead; they are not a boundary test.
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

  out <- c(out, list(
    years[order(years$value), ],
    count_values(f, "rows_by_case_origin", d$case_origin),
    count_values(f, "rows_by_status", d$status),
    result(f, "lat_or_lng_blank_or_zero", "", sum(is.na(lat) | is.na(lng) | lat == 0 | lng == 0)),
    result(f, "council_district_blank", "", blank("council_district")),
    result(f, "comm_plan_name_blank", "", blank("comm_plan_name"))
  ))
  do.call(rbind, out)
}

checks <- do.call(rbind, lapply(files, check_file))

dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
write_csv(checks, out_path)

print(checks, row.names = FALSE, right = FALSE)
message("City boundary check: not run (the sf package is not installed).")
message("Saved ", out_path)
