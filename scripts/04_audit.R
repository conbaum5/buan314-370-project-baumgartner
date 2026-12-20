# 04_audit.R
# Profiles every column of data/processed/get_it_done_combined.rds (the three
# raw files stacked) and lists the problems found, with counts and examples.
# Its only output is documentation/data_audit.md.
#
# Rules followed:
# - Report only. Nothing is fixed, dropped or recoded, and no data file is saved.
# - Values of street_address and public_description are never shown. Email
#   addresses in other text are hidden, and example locations are rounded to two
#   decimals (about 1 km), because this repository is public.
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

library(readr)

in_path  <- file.path("data", "processed", "get_it_done_combined.rds")
dic_path <- file.path("data", "raw", "get_it_done_requests_dictionary_datasd.csv")
out_path <- file.path("documentation", "data_audit.md")
if (!file.exists(in_path)) stop(in_path, " is missing. Run scripts/02_combine_files.R first.")

d   <- as.data.frame(readRDS(in_path))
dic <- as.data.frame(read_csv(dic_path, col_types = cols(.default = col_character())))
source(file.path("scripts", "functions_city_boundary.R"), local = TRUE)

hidden  <- c("street_address", "public_description")
added   <- c("source_file", "id_in_multiple_files")
file_label <- c(get_it_done_requests_closed_2025_datasd.csv = "closed 2025",
                get_it_done_requests_closed_2026_datasd.csv = "closed 2026",
                get_it_done_requests_open_datasd.csv        = "open")
src <- unname(file_label[d$source_file])
if (anyNA(src)) stop("Unexpected source_file value")

# ---- Helpers --------------------------------------------------------------
fmt <- function(x) format(x, big.mark = ",", trim = TRUE, scientific = FALSE)
pct <- function(n, of) ifelse(n > 0 & 100 * n / of < 0.1, "<0.1%", sprintf("%.1f%%", 100 * n / of))
clean <- function(x, width = 90) {
  x <- as.character(x)
  x <- gsub("[[:alnum:]._%+-]+@[[:alnum:].-]+", "[email hidden]", x)
  x <- gsub("[\r\n\t]+", " ", x)
  x <- ifelse(!is.na(x) & nchar(x) > width, paste0(substr(x, 1, width), "..."), x)
  x <- gsub("|", "\\|", x, fixed = TRUE)
  ifelse(is.na(x) | x == "", "(blank)", x)
}
md_table <- function(df) {
  c(paste0("| ", paste(names(df), collapse = " | "), " |"),
    paste0("|", strrep("---|", ncol(df))),
    do.call(paste, c(list("|"), lapply(df, as.character), sep = " | ")) |>
      sub(pattern = "^\\| \\| ", replacement = "| ") |> paste0(" |"))
}

# ---- Values worked out once (kept in memory only) -------------------------
n        <- nrow(d)
id       <- d$service_request_id
age      <- suppressWarnings(as.numeric(d$case_age_days))
lat      <- suppressWarnings(as.numeric(d$lat))
lng      <- suppressWarnings(as.numeric(d$lng))
req_day  <- as.Date(substr(d$date_requested, 1, 10))
cls_day  <- as.Date(d$date_closed)
req_year <- substr(d$date_requested, 1, 4)
is_open  <- src == "open"
last_day <- max(req_day)  # last day covered by the files
usable   <- !is.na(lat) & !is.na(lng) & lat != 0 & lng != 0
outside  <- rep(FALSE, n)
outside[usable] <- !inside_city(lng[usable], lat[usable])
county   <- jsonlite::fromJSON(file.path("data", "raw", "Municipal_Boundaries.geojson"), simplifyVector = FALSE)$features
xy       <- matrix(unlist(lapply(county, function(a) a$geometry$coordinates)), nrow = 2)
far      <- usable & (lng < min(xy[1, ]) | lng > max(xy[1, ]) | lat < min(xy[2, ]) | lat > max(xy[2, ]))
parent   <- d$service_request_parent_id
parent_row <- match(parent, id)
days_between <- as.numeric(cls_day - req_day)

# ---- Column profile -------------------------------------------------------
should_be <- c(
  service_request_id = "Text (an ID)", service_request_parent_id = "Text (an ID)",
  sap_notification_number = "Text (an ID; some start with 0)", date_requested = "Date and time",
  case_age_days = "Whole number", case_record_type = "Category", service_name = "Category",
  service_name_detail = "Category", date_closed = "Date", status = "Category",
  lat = "Decimal number", lng = "Decimal number", street_address = "Text", zipcode = "Text (a code)",
  council_district = "Category (a code)", comm_plan_code = "Category (a code)", comm_plan_name = "Category",
  park_name = "Category", case_origin = "Category", referred = "Text", iamfloc = "Text (an ID)",
  floc = "Text (an ID)", public_description = "Text", source_file = "Category",
  id_in_multiple_files = "TRUE/FALSE")
stopifnot(identical(names(should_be), names(d)))

guess <- vapply(names(d), function(v) {
  if (is.logical(d[[v]])) "logical" else guess_parser(unique(d[[v]]), guess_integer = TRUE)
}, "")
miss  <- vapply(d, function(x) sum(is.na(x) | x == ""), 0L)
dist  <- vapply(d, function(x) length(unique(x[!is.na(x)])), 0L)
profile <- data.frame(
  Variable = paste0("`", names(d), "`"),
  `Type as read` = ifelse(vapply(d, is.logical, TRUE), "TRUE/FALSE", "Text"),
  `R's guess` = guess,
  `Dictionary type` = ifelse(names(d) %in% dic$field, dic$data_type[match(names(d), dic$field)], "(added by script 02)"),
  `Should be` = should_be, `Missing (n)` = fmt(miss), `Missing (%)` = pct(miss, n),
  `Distinct values` = fmt(dist), check.names = FALSE)

by_file <- sapply(unique(src), function(s) vapply(d[src == s, ], function(x) sum(is.na(x) | x == ""), 0L))
file_n  <- table(src)[colnames(by_file)]
with_missing <- rowSums(by_file) > 0
miss_table <- data.frame(Variable = paste0("`", rownames(by_file), "`"), check.names = FALSE)
for (s in colnames(by_file)) {
  miss_table[[paste0(s, " (", fmt(file_n[[s]]), " rows)")]] <- paste0(fmt(by_file[, s]), " (", pct(by_file[, s], file_n[[s]]), ")")
}
miss_table <- miss_table[with_missing, ]

num_row <- function(label, text, x, digits) {
  v <- x[!is.na(x)]
  f <- function(z) formatC(z, format = "f", digits = digits, big.mark = ",")
  data.frame(Variable = label, `Rows with a number` = fmt(length(v)),
             `Failed to convert` = fmt(sum(is.na(x) & !is.na(text))),
             Minimum = f(min(v)), Median = f(median(v)), Mean = f(mean(v)), Maximum = f(max(v)), check.names = FALSE)
}
numeric_table <- rbind(
  num_row("`case_age_days`, all rows", d$case_age_days, age, 1),
  do.call(rbind, lapply(unique(src), function(s) num_row(paste0("`case_age_days`, ", s), d$case_age_days[src == s], age[src == s], 1))),
  num_row("`lat`", d$lat, lat, 4), num_row("`lng`", d$lng, lng, 4))

categories <- c("case_record_type", "service_name", "service_name_detail", "status", "zipcode",
                "council_district", "comm_plan_code", "comm_plan_name", "park_name", "case_origin",
                "referred", "source_file", "id_in_multiple_files")
top_table <- do.call(rbind, lapply(categories, function(v) {
  t <- sort(table(d[[v]]), decreasing = TRUE)
  t <- t[seq_len(min(10, length(t)))]
  data.frame(Variable = paste0("`", v, "`"), `Most common values (rows)` =
               paste0(clean(names(t), 70), " (", fmt(as.integer(t)), ")", collapse = "; "), check.names = FALSE)
}))

# ---- Problems -------------------------------------------------------------
problems <- list()
example_rows <- function(rows, cols, extra = NULL) {
  out <- data.frame(service_request_id = id[rows], file = src[rows])
  for (v in setdiff(cols, hidden)) {
    out[[v]] <- if (v %in% c("lat", "lng")) ifelse(is.na(d[rows, v]), "(blank)", sprintf("%.2f", as.numeric(d[rows, v])))
                else clean(d[rows, v])
  }
  for (v in names(extra)) out[[v]] <- clean(extra[[v]][rows])
  md_table(out)
}
add <- function(group, title, hit, cols, note = "", extra = NULL, rows = NULL, unit = "rows") {
  hit[is.na(hit)] <- FALSE
  k <- sum(hit)
  if (is.null(rows)) rows <- head(which(hit), 3)
  problems[[length(problems) + 1]] <<- list(
    group = group, title = title, count = k, unit = unit, note = note,
    table = if (k > 0) example_rows(rows, cols, extra) else "No rows, so there are no examples.")
}
# First row of each different value among the hits, topped up to three rows
pick <- function(hit, x) {
  hits <- which(hit)
  head(unique(c(hits[!duplicated(x[hits])], hits)), 3)
}
none <- function(group, title, note) problems[[length(problems) + 1]] <<-
  list(group = group, title = title, count = 0, unit = "rows", note = note, table = NULL)

## 1. Duplicated identifiers
g <- "Duplicated identifiers"
within <- vapply(unique(src), function(s) sum(duplicated(id[src == s])), 0L)
none(g, "The same ID twice within one file", paste0("Checked each file: ", paste0(names(within), " ", within, collapse = ", "), "."))
problems[[length(problems)]]$count <- sum(within)
rep_id <- unique(id[duplicated(id)])
first  <- match(rep_id, id)
second <- n + 1 - match(rep_id, rev(id))
stopifnot(setequal(which(id %in% rep_id), c(first, second)), setequal(which(d$id_in_multiple_files), c(first, second)))
raw_cols <- setdiff(names(d), c(added, "service_request_id"))
differs <- vapply(raw_cols, function(v) {
  a <- d[first, v]; b <- d[second, v]
  sum(is.na(a) != is.na(b) | (!is.na(a) & !is.na(b) & a != b))
}, 0L)
differs <- sort(differs[differs > 0], decreasing = TRUE)
pair <- paste(src[first], "and", src[second])
add(g, "The same ID in two files", id %in% rep_id, c("date_requested", "date_closed", "case_age_days", "status", "service_name"),
    paste0(length(rep_id), " IDs, two rows each: ", paste0(table(pair), " in ", names(table(pair)), collapse = ", "),
           ". No pair is identical. Number of IDs whose two rows differ, by column: ",
           paste0("`", names(differs), "` ", differs, collapse = ", "), ". The examples show both rows of three IDs."),
    rows = as.vector(rbind(first, second)[, c(1, 2, length(first))]))

## 2. Impossible or implausible values
g <- "Impossible or implausible values"
add(g, "Closed before it was submitted", cls_day < req_day, c("date_requested", "date_closed", "case_age_days", "status"),
    "These are the same rows as the negative `case_age_days` values.")
stopifnot(identical(which(cls_day < req_day), which(age < 0)))
add(g, "Submitted after the year its file covers", (src == "closed 2025" & req_year > "2025") | (src == "closed 2026" & req_year > "2026"),
    c("date_requested", "date_closed", "case_age_days"), "Part of the problem above.")
add(g, "Open, or took to close, longer than 5 years (`case_age_days` over 1,825)", age > 1825, c("date_requested", "date_closed", "case_age_days", "status"),
    paste0("Possible, but worth a look. The 5-year cut-off is a judgment call. By file: ",
           paste0(unique(src), " ", fmt(tapply(age > 1825, src, sum)[unique(src)]), collapse = ", "), "."))
off <- age - ifelse(is_open, as.numeric(last_day - req_day), days_between)
add(g, "`case_age_days` does not agree with the dates (more than 1 day apart)", abs(off) > 1,
    c("date_requested", "date_closed", "case_age_days", "status"),
    paste0("Closed files: compared with closing date minus submission date. Open file: compared with ", last_day,
           ", the last day in the files, minus submission date. By file: ",
           paste0(unique(src), " ", fmt(tapply(abs(off) > 1, src, sum)[unique(src)]), collapse = ", "),
           ". Another ", fmt(sum(abs(off) == 1)), " rows are exactly 1 day apart, which was allowed."),
    extra = list(`days from the dates` = age - off))
add(g, "Location blank", is.na(lat) | is.na(lng), c("lat", "lng", "council_district", "service_name"))
add(g, "Location zero", (lat == 0 | lng == 0), c("lat", "lng", "council_district", "service_name"),
    "Together with the blank locations, these are the rows with no usable location.")
add(g, "Location outside the City of San Diego", outside, c("lat", "lng", "zipcode", "council_district", "service_name"),
    paste0("Out of ", fmt(sum(usable)), " rows with a usable location, using the same boundary test as `scripts/03_provenance_checks.R`. Example locations are rounded."))
add(g, "Location far outside San Diego County", far, c("lat", "lng", "zipcode", "council_district", "service_name"),
    "Part of the problem above: outside the smallest rectangle that holds every area in the SanGIS map. Example locations are rounded.")
none(g, "ZIP code that is not 5 digits", "Every ZIP code that is filled in has 5 digits.")
problems[[length(problems)]]$count <- sum(!grepl("^[0-9]{5}$", d$zipcode) & !is.na(d$zipcode))
add(g, "ZIP code that does not start with 919, 920 or 921", !is.na(d$zipcode) & !grepl("^(919|920|921)", d$zipcode),
    c("zipcode", "council_district", "comm_plan_name"),
    "Nearly every ZIP code in the files starts with one of these three. The rule comes from the data, not from the publisher.")
none(g, "A request listed as its own parent", "")
problems[[length(problems)]]$count <- sum(parent == id, na.rm = TRUE)
add(g, "Parent ID not found in the three files", !is.na(parent) & is.na(parent_row), c("service_request_parent_id", "date_requested", "status"),
    paste0("Out of ", fmt(sum(!is.na(parent))), " rows with a parent ID. The files leave out requests closed before 2025, so this may not be an error."))
add(g, "Parent request submitted after its own duplicate", d$date_requested[parent_row] > d$date_requested,
    c("date_requested", "service_request_parent_id"), "The dictionary says the parent is the original, existing request, so it should be the older one.",
    extra = list(`parent date_requested` = d$date_requested[parent_row]))
add(g, "Status Referred, but `referred` is blank", d$status == "Referred" & is.na(d$referred), c("status", "referred", "service_name"),
    "The dictionary says `referred` shows where a referred request was sent.")
add(g, "`referred` filled in, but status is not Referred", d$status != "Referred" & !is.na(d$referred), c("status", "referred"))
add(g, "SAP number that is not 12 digits", !is.na(d$sap_notification_number) & !grepl("^[0-9]{12}$", d$sap_notification_number),
    c("sap_notification_number", "service_name"), paste0("Out of ", fmt(sum(!is.na(d$sap_notification_number))), " rows with an SAP number."))
sentence <- function(x) !is.na(x) & grepl("[[:alpha:]]+ [[:alpha:]]+ [[:alpha:]]+", x)
add(g, "A sentence where an asset ID should be (`iamfloc` or `floc`)", sentence(d$iamfloc) | sentence(d$floc), c("iamfloc", "floc", "service_name"))

## 3. Categories spelled more than one way
g <- "Categories spelled more than one way"
key <- function(x) gsub("[^a-z0-9]", "", tolower(x))
for (v in c("case_record_type", "service_name", "service_name_detail", "status", "comm_plan_name", "park_name", "case_origin", "referred")) {
  t <- table(d[[v]]); k <- key(names(t))
  groups <- split(seq_along(t), k); groups <- groups[lengths(groups) > 1]
  if (length(groups) == 0) next
  small <- unlist(lapply(groups, function(i) names(t)[i][-which.max(t[i])]))
  largest <- vapply(groups, function(i) names(t)[i][which.max(t[i])], "")
  common <- unname(largest[match(key(d[[v]]), names(groups))])
  is_small <- d[[v]] %in% small
  # Examples must still look different once email addresses are hidden
  shown <- is_small & !is.na(common) & clean(d[[v]]) != clean(common)
  add(g, paste0("`", v, "`: same words, different capitals, spaces or punctuation"), is_small, v,
      paste0(length(groups), if (length(groups) == 1) " name has" else " names have", " more than one spelling. The count is the rows that use a less common spelling.",
             if (v == "referred") " This column is free text, so it may not matter." else ""),
      extra = list(`most common spelling` = common),
      rows = pick(if (any(shown)) shown else is_small, d[[v]]))
}
spaced <- c("case_record_type", "service_name", "service_name_detail", "status", "comm_plan_name", "park_name", "case_origin")
for (v in spaced) {
  hit <- !is.na(d[[v]]) & (d[[v]] != trimws(d[[v]]) | grepl("  ", d[[v]], fixed = TRUE))
  if (any(hit)) add(g, paste0("`", v, "`: extra spaces at the ends or inside"), hit, character(),
                    extra = setNames(list(ifelse(is.na(d[[v]]), NA, paste0("[", d[[v]], "]"))), paste0(v, " (in brackets to show the spaces)")),
                    rows = pick(hit, d[[v]]))
}
similar <- c("CC Self Generate", "Crew/Self Generated", "Self-Generated", "FO Self Generate", "Referral", "Referral Notice")
found <- table(factor(d$case_origin, levels = similar))
add(g, "`case_origin`: labels that look alike (judgment call)", d$case_origin %in% similar, "case_origin",
    paste0("These may be different channels. The publisher does not define them. ", paste0(names(found), " ", fmt(as.integer(found)), collapse = ", "), "."),
    rows = match(similar[1:3], d$case_origin))
odd     <- "\u00e2\u0080|\u00e2\u20ac| \\? "
garbled <- !is.na(d$referred) & grepl(odd, d$referred)
at      <- regexpr(odd, d$referred)
part    <- ifelse(garbled, substr(d$referred, pmax(1, at - 45), at + 25), NA)
part    <- gsub("[\u0080-\u009f]", "\ufffd", part)  # make invisible characters visible
add(g, "`referred`: garbled characters", garbled, character(), extra = list(`part of referred` = part), note = "A dash appears as `?` or as odd symbols, so the same destination is written in different ways.",
    rows = c(head(which(garbled & grepl("\u00e2", d$referred)), 1), head(which(garbled & !grepl("\u00e2", d$referred)), 2)))

## 4. Dates outside the stated period
g <- "Dates outside the stated period"
none(g, "Closing date outside the year in the file name", "Checked `date_closed` in both closed files.")
problems[[length(problems)]]$count <- sum((src == "closed 2025" & substr(d$date_closed, 1, 4) != "2025") | (src == "closed 2026" & substr(d$date_closed, 1, 4) != "2026"), na.rm = TRUE)
none(g, "Open file: a closing date, or a status that is not open", "Every row has a blank `date_closed` and a status of New or In Process.")
problems[[length(problems)]]$count <- sum(is_open & (!is.na(d$date_closed) | !d$status %in% c("New", "In Process")))
none(g, "Closed files: no closing date, or a status that is not Closed or Referred", "")
problems[[length(problems)]]$count <- sum(!is_open & (is.na(d$date_closed) | !d$status %in% c("Closed", "Referred")))
none(g, "Submitted after the files were downloaded (December 19, 2026)", paste0("The latest submission date is ", max(d$date_requested), "."))
problems[[length(problems)]]$count <- sum(req_day > as.Date("2026-12-19"))
add(g, "Submitted outside 2025, the study period in `documentation/proposal.md`", req_year != "2025", c("date_requested", "date_closed", "status"),
    paste0("Not an error: the files are grouped by closing year. ", fmt(sum(req_year == "2025")), " rows were submitted in 2025."))

## 5. Columns stored as the wrong type
g <- "Columns stored as the wrong type"
wrong <- c("date_requested", "date_closed", "case_age_days", "lat", "lng")
add(g, paste0("Dates and numbers stored as text: ", paste0("`", wrong, "`", collapse = ", ")), rep(TRUE, n), wrong,
    "Script 02 read every column as text on purpose, so nothing changed on the way in. These five need converting before analysis; every filled-in value converts without error. The ID and code columns should stay text. The count is all rows. Example locations are rounded.")

## 6. Not explained by the dictionary
g <- "Not explained by the data dictionary"
no_desc <- setdiff(names(d), c(dic$field[!is.na(dic$description)], added))
none(g, "Columns with no description", paste0("All ", nrow(dic), " original columns have one. The two columns added by script 02 are in `documentation/codebook.md`."))
problems[[length(problems)]][c("count", "unit")] <- list(length(no_desc), "columns")
blank_pv <- dic$field[is.na(dic$possible_values)]
problems[[length(problems) + 1]] <- list(group = g, title = "Columns with no list of possible values", count = length(blank_pv), unit = "columns",
  note = paste0("`possible_values` is blank for ", length(blank_pv), " of ", nrow(dic), " columns. It matters most for the category columns. Three examples:"),
  table = md_table(data.frame(Column = c("`case_origin`", "`case_record_type`", "`service_name_detail`"),
    `Values in the data` = fmt(dist[c("case_origin", "case_record_type", "service_name_detail")]),
    `Dictionary description` = clean(dic$description[match(c("case_origin", "case_record_type", "service_name_detail"), dic$field)], 160), check.names = FALSE)))
add(g, "`case_origin`: labels with no explanation", !is.na(d$case_origin), "case_origin",
    paste0(dist[["case_origin"]], " labels, none defined by the dictionary. The examples are labels whose meaning is not clear from the name."),
    rows = match(c("999", "GID Field", "CC Self Generate"), d$case_origin))
add(g, "`case_age_days` filled in for open requests", is_open & !is.na(age), c("date_requested", "date_closed", "case_age_days", "status"),
    "The dictionary defines it as days from submission to closure, which an open request does not have. The values look like days open so far.")
add(g, "`date_closed` has no time", !is.na(d$date_closed), c("date_requested", "date_closed"),
    "The dictionary lists its type as Date but describes it as a date and time. The files hold only a date. The time zone of `date_requested` is not stated either.")

# ---- Write the report -----------------------------------------------------
sections <- character()
summary_rows <- NULL
last_group <- ""
for (i in seq_along(problems)) {
  p <- problems[[i]]
  summary_rows <- rbind(summary_rows, data.frame(`#` = i, Group = p$group, Problem = p$title, Count = paste(fmt(p$count), p$unit), check.names = FALSE))
  if (p$group != last_group) sections <- c(sections, paste("###", p$group), "")
  last_group <- p$group
  sections <- c(sections, paste0("**", i, ". ", p$title, ": ", fmt(p$count), " ", p$unit, "**"), "")
  if (nzchar(p$note)) sections <- c(sections, p$note, "")
  if (p$count > 0 && !is.null(p$table)) sections <- c(sections, p$table, "")
  if (p$count > 0 && is.null(p$table)) stop("Problem ", i, " has rows but no examples: ", p$title)
}

writeLines(enc2utf8(c(
  "# Data audit", "",
  "_Written by `scripts/04_audit.R`. Do not edit by hand._", "",
  paste0("- **Audit date:** ", Sys.Date()),
  paste0("- **Data:** `data/processed/get_it_done_combined.rds`, the three raw files stacked: ", fmt(n), " rows and ", ncol(d), " columns (",
         paste0(names(file_n), " ", fmt(as.integer(file_n)), collapse = ", "), ")."),
  "- **One row:** one service request, identified by `service_request_id`.",
  "- **Report only:** nothing was fixed, dropped or saved as new data.",
  "- **Privacy:** values of `street_address` and `public_description` are not shown. Email addresses are hidden, and example locations are rounded to two decimals.", "",
  "## Column profile", "",
  "\"R's guess\" is the type the `readr` package would choose from the values. \"Missing\" counts blanks.", "",
  md_table(profile), "",
  "### Missing values by file", "", "Columns with no missing values are left out.", "", md_table(miss_table), "",
  "### Numeric columns", "", "IDs and codes are left out, because an average of them means nothing. `lat` and `lng` include the zero locations.", "", md_table(numeric_table), "",
  "### Most common values of the category columns", "", "Up to 10 values each, out of all rows. Long text is cut off.", "", md_table(top_table), "",
  "## Problems found", "",
  "Some rows appear under more than one problem, so the counts should not be added up. A count of 0 means the check was run and found nothing.", "",
  md_table(summary_rows), "", "## Details and examples", "", sections)), out_path, useBytes = TRUE)

message(paste0(summary_rows$`#`, ". ", summary_rows$Problem, ": ", summary_rows$Count, collapse = "\n"))
message("Saved ", out_path, ". No data was changed.")
