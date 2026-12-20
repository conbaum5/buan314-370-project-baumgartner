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
library(jsonlite)

raw_dir  <- file.path("data", "raw")
out_path <- file.path("output", "tables", "provenance_checks.csv")

files <- c("get_it_done_requests_closed_2025_datasd.csv",
           "get_it_done_requests_closed_2026_datasd.csv",
           "get_it_done_requests_open_datasd.csv")

# ---- City of San Diego boundary -------------------------------------------
boundary_path <- file.path(raw_dir, "Municipal_Boundaries.geojson")
if (!file.exists(boundary_path)) stop(boundary_path, " is missing. Run scripts/01_download_data.R first.")

areas <- fromJSON(boundary_path, simplifyVector = FALSE)$features
areas <- Filter(function(a) identical(a$properties$CODE, "SD"), areas)
if (length(areas) == 0) stop("No City of San Diego area (CODE SD) in ", boundary_path)

# Every side of every boundary line, as start (x1, y1) and end (x2, y2)
ring_sides <- function(ring) {
  x <- vapply(ring, function(p) as.numeric(p[[1]]), 0)
  y <- vapply(ring, function(p) as.numeric(p[[2]]), 0)
  n <- length(x)
  data.frame(x1 = x[-n], y1 = y[-n], x2 = x[-1], y2 = y[-1])
}
sides <- do.call(rbind, lapply(areas, function(a) {
  shapes <- if (a$geometry$type == "Polygon") list(a$geometry$coordinates) else a$geometry$coordinates
  do.call(rbind, lapply(shapes, function(rings) do.call(rbind, lapply(rings, ring_sides))))
}))
sides <- sides[sides$y1 != sides$y2, ]  # level sides never cross the test line

# TRUE for each point inside the boundary. Points are sorted by latitude so that
# each side is only compared with the points at its own height.
inside_city <- function(lng, lat) {
  o  <- order(lat)
  px <- lng[o]
  py <- lat[o]
  inside <- logical(length(px))
  first  <- findInterval(pmin(sides$y1, sides$y2), py, left.open = TRUE) + 1L
  last   <- findInterval(pmax(sides$y1, sides$y2), py, left.open = TRUE)
  for (i in which(first <= last)) {
    k <- first[i]:last[i]
    x_cross <- sides$x1[i] + (py[k] - sides$y1[i]) *
      (sides$x2[i] - sides$x1[i]) / (sides$y2[i] - sides$y1[i])
    hit <- k[px[k] < x_cross]
    inside[hit] <- !inside[hit]
  }
  inside[order(o)]
}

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
