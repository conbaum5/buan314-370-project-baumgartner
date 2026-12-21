# 06_codebook.R
# Writes documentation/codebook.md: one row per variable in
# data/processed/get_it_done_clean.rds. It only reads the data.
#
# Where each part comes from:
# - Type, observed values and missing shares are computed from the clean file.
# - Definitions are copied word for word from the publisher's data dictionary.
#   Variables this project created are marked "Not in the City's dictionary; defined by this project".
#   Anything else the dictionary does not cover is marked UNDOCUMENTED.
# - Labels are read from documentation/codebook_labels.csv. Change a label
#   there, not in codebook.md, because this script rewrites codebook.md.
# - Units, stated ranges, transformations and notes are in the table below.
#
# Each variable's values are checked against its stated range. The script stops
# if the codebook does not have one row for every column of the clean file.
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

library(readr)
source(file.path("scripts", "functions_city_boundary.R"), local = TRUE)

in_path    <- file.path("data", "processed", "get_it_done_clean.rds")
dic_path   <- file.path("data", "raw", "get_it_done_requests_dictionary_datasd.csv")
label_path <- file.path("documentation", "codebook_labels.csv")
out_path   <- file.path("documentation", "codebook.md")
for (p in c(in_path, dic_path, label_path)) if (!file.exists(p)) stop(p, " is missing.")

d      <- readRDS(in_path)
dic    <- as.data.frame(read_csv(dic_path, col_types = cols(.default = col_character())))
labels <- as.data.frame(read_csv(label_path, col_types = cols(.default = col_character())))
n      <- nrow(d)
num    <- function(x) format(x, big.mark = ",", trim = TRUE, scientific = FALSE)

# The stated ranges below rely on the dictionary listing no allowed values
if (any(!is.na(dic$possible_values))) stop("The dictionary now lists allowed values. Update the stated ranges in this script.")

# ---- Hand-written parts ---------------------------------------------------
# dict: the dictionary field that defines the variable (NA if none)
# ok:   TRUE for each value inside the stated range (NULL if no range is stated)
first_day <- as.Date("2025-01-01")
end_2025  <- as.Date("2025-12-31")
last_day  <- as.Date("2026-12-18")
types5 <- c("Pothole", "Graffiti - Public", "Graffiti - Private", "Graffiti - Code Enforcement", "Street Light Maintenance")
yes_no <- function(x) x %in% c(0, 1)
# Worked out again from the coordinates, so a wrong or missing mark is caught
has_location      <- !is.na(d$latitude) & !is.na(d$longitude)
in_city_or_marked <- d$outside_city %in% 1
in_city_or_marked[has_location] <- in_city_or_marked[has_location] |
  inside_city(d$longitude[has_location], d$latitude[has_location])
whole  <- function(x, lo, hi = Inf) x >= lo & x <= hi & x == round(x)
row <- function(variable, dict, units, stated, ok, raw, how, notes = "") {
  list(variable = variable, dict = dict, units = units, stated = stated, ok = ok, raw = raw, how = how, notes = notes)
}
items <- list(
  row("request_id", "service_request_id", "None", "Digits only, no repeats (plan step 3)",
      grepl("^[0-9]+$", d$request_id) & !duplicated(d$request_id),
      "service_request_id", "Renamed (step 18)", "One row per value"),
  row("parent_request_id", "service_request_parent_id", "None", "Digits only, never the row's own ID (data audit)",
      grepl("^[0-9]+$", d$parent_request_id) & d$parent_request_id != d$request_id,
      "service_request_parent_id", "Renamed (step 18)", "Missing means the request is not marked as a duplicate"),
  row("date_submitted", "date_requested", "Date and time; time zone UNDOCUMENTED", "2025-01-01 to 2025-12-31 (plan step 1)",
      as.Date(format(d$date_submitted, "%Y-%m-%d")) >= first_day & as.Date(format(d$date_submitted, "%Y-%m-%d")) <= end_2025,
      "date_requested", "Renamed (step 18); text to date and time (step 19)", "Clock times are exactly as published"),
  row("date_closed", "date_closed", "Date", "From the submission date to 2026-12-18 (plan steps 6 and 8)",
      d$date_closed >= d$submit_date & d$date_closed <= last_day,
      "date_closed", "Text to date (step 19)", "The dictionary says date and time, but the files hold only a date. Missing means still open"),
  row("days_to_close_published", "case_age_days", "Days", "Whole number, 0 or more (dictionary: rounded to the nearest whole day; plan step 6: not negative)",
      whole(d$days_to_close_published, 0),
      "case_age_days", "Renamed (step 18); text to number (step 19)", "Kept to check `days_to_close`"),
  row("request_type", "service_name", "None", paste0("The five types kept: ", paste(types5, collapse = "; "), " (plan step 2)"),
      d$request_type %in% types5,
      "service_name", "Rows limited to five types (step 2); renamed (step 18); text to category (step 19)", "Meaning of each type: UNDOCUMENTED"),
  row("status", "status", "None", "Closed, Referred, In Process, New (City's tips article; see `data_provenance.md`)",
      d$status %in% c("Closed", "Referred", "In Process", "New"),
      "status", "Text to category (step 19)", "The dictionary does not define each status"),
  row("latitude", "lat", "Degrees", "Inside the City of San Diego boundary, or marked in `outside_city` (plan step 11; tested together with longitude)",
      in_city_or_marked, "lat", "Renamed (step 18); text to number (step 19)", "Observed range is rounded to two decimals"),
  row("longitude", "lng", "Degrees", "Inside the City of San Diego boundary, or marked in `outside_city` (plan step 11; tested together with latitude)",
      in_city_or_marked, "lng", "Renamed (step 18); text to number (step 19)", "Observed range is rounded to two decimals"),
  row("council_district", "council_district", "None", "1 to 9 (City's dataset page; see `data_provenance.md`)",
      d$council_district %in% as.character(1:9),
      "council_district", "Text to category (step 19)", "A label, not a quantity"),
  row("community", "comm_plan_name", "None", "Not stated", NULL,
      "comm_plan_name", "Renamed (step 18); text to category (step 19)", "Names left as published (step 13)"),
  row("report_channel", "case_origin", "None", "Mobile, Web, Phone, Crew/Self Generated, CC Self Generate, Email (plan step 14)",
      d$report_channel %in% c("Mobile", "Web", "Phone", "Crew/Self Generated", "CC Self Generate", "Email"),
      "case_origin", "Renamed (step 18); text to category (step 19)", "Meaning of each channel: UNDOCUMENTED"),
  row("raw_file", NA, "None", "The three raw file names (script 02)",
      d$raw_file %in% paste0("get_it_done_requests_", c("closed_2025", "closed_2026", "open"), "_datasd.csv"),
      "None (name of the raw file)", "Added as `source_file` by `scripts/02_combine_files.R`; renamed (step 18); text to category (step 19)"),
  row("was_referred", NA, "0/1 (1 = status is Referred; 0 = any other status)", "0 or 1 (plan step 4)", yes_no(d$was_referred),
      "status", "1 if status is Referred, otherwise 0 (step 4)"),
  row("is_duplicate_report", NA, "0/1 (1 = has a parent request ID; 0 = no parent request ID)", "0 or 1 (plan step 5)", yes_no(d$is_duplicate_report),
      "service_request_parent_id", "1 if there is a parent request ID, otherwise 0 (step 5)"),
  row("days_to_close", NA, "Days", "Whole number, 0 to 716, the days from 2025-01-01 to 2026-12-18 (plan steps 1 and 8)",
      whole(d$days_to_close, 0, as.numeric(last_day - first_day)),
      "date_requested, date_closed, status", "Closing date minus submission date (step 7). Still open: 2026-12-18 minus submission date (step 8)",
      "For open requests this is days open so far. For referred requests it is days until referred"),
  row("outside_city", NA, "0/1 (1 = location is outside the City of San Diego boundary; 0 = location is inside it)", "0 or 1 (plan step 11)", yes_no(d$outside_city),
      "lat, lng", "1 if the location is outside the SanGIS city boundary, otherwise 0 (step 11)", "Missing when there is no location"),
  row("channel_group", NA, "None", "Mobile, Web, Phone, Crew/Self Generated, Other (plan step 14)",
      d$channel_group %in% c("Mobile", "Web", "Phone", "Crew/Self Generated", "Other"),
      "case_origin", "CC Self Generate and Email put into Other; the rest unchanged (step 14)"),
  row("is_crew_reported", NA, "0/1 (1 = report channel is Crew/Self Generated; 0 = any other channel, or none recorded)", "0 or 1 (plan step 15)", yes_no(d$is_crew_reported),
      "case_origin", "1 if the channel is Crew/Self Generated, otherwise 0 (step 15)", "Rows with no channel are 0"),
  row("open_over_30", NA, "0/1 (1 = more than 30 days; 0 = 30 days or fewer)", "0 or 1 (plan step 20)", yes_no(d$open_over_30),
      "date_requested, date_closed, status", "1 if `days_to_close` is more than 30, otherwise 0 (step 20)", "Exactly 30 days is 0. The yes/no target of the linear probability model: `scripts/14_model_over30.R` makes it again as `over_30` with the same coding and checks that the two are equal"),
  row("is_open", NA, "0/1 (1 = status is New or In Process; 0 = status is Closed or Referred)", "0 or 1 (plan step 20)", yes_no(d$is_open),
      "status", "1 if status is New or In Process, otherwise 0 (step 20)"),
  row("repair_group", NA, "None", "Pothole, Graffiti, Streetlight (plan step 20)",
      d$repair_group %in% c("Pothole", "Graffiti", "Streetlight"),
      "service_name", "The three graffiti types combined into Graffiti; Street Light Maintenance shown as Streetlight (step 20)"),
  row("submit_date", NA, "Date", "2025-01-01 to 2025-12-31 (plan step 1)", d$submit_date >= first_day & d$submit_date <= end_2025,
      "date_requested", "Date part of `date_submitted` (step 20)"),
  row("submit_month", NA, "None", "January to December (plan step 20)", d$submit_month %in% month.name,
      "date_requested", "Month of `submit_date` (step 20)"),
  row("submit_weekday", NA, "None", "Monday to Sunday (plan step 20)",
      d$submit_weekday %in% c("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"),
      "date_requested", "Day of the week of `submit_date` (step 20)"),
  row("submit_week", NA, "Date", "Mondays from 2024-12-30 to 2025-12-29 (plan steps 1 and 20)",
      d$submit_week >= as.Date("2024-12-30") & d$submit_week <= as.Date("2025-12-29") & format(d$submit_week, "%u") == "1",
      "date_requested", "The Monday that starts the week of `submit_date` (step 20)", "The first and last weeks are partial"),
  row("backlog_at_submission", NA, "Requests", "Whole number, 0 or more (script 05, step 21)", whole(d$backlog_at_submission, 0),
      "date_requested, date_closed, comm_plan_code, comm_plan_name, service_name, service_request_id",
      "Number of pothole, graffiti and streetlight requests in the same community submitted before the submission day and not yet closed when that day began (step 21)",
      "Includes requests submitted before 2025 and duplicate reports. Missing when there is no community"),
  row("backlog_same_type_at_submission", NA, "Requests", "Whole number, 0 or more (script 05, step 23)", whole(d$backlog_same_type_at_submission, 0),
      "date_requested, date_closed, comm_plan_code, comm_plan_name, service_name, service_request_id",
      "Same count as `backlog_at_submission`, but only requests in the same `repair_group` (step 23)",
      "Never larger than `backlog_at_submission`. Includes requests submitted before 2025 and duplicate reports. Missing when there is no community")
)

# ---- One row per column, or stop ------------------------------------------
vars <- vapply(items, `[[`, "", "variable")
if (!setequal(vars, names(d)) || length(vars) != ncol(d)) {
  stop("The codebook and the clean file do not have the same variables: ",
       paste(c(setdiff(vars, names(d)), setdiff(names(d), vars), vars[duplicated(vars)]), collapse = ", "))
}
if (!setequal(labels$variable, names(d)) || anyDuplicated(labels$variable)) {
  stop(label_path, " must have one row for each variable in the clean file.")
}
items <- items[match(names(d), vars)]

# ---- Computed parts -------------------------------------------------------
type_name <- function(x) {
  if (inherits(x, "POSIXct")) "Date and time" else if (inherits(x, "Date")) "Date" else
    if (is.factor(x)) "Category" else if (is.integer(x)) "Whole number" else if (is.numeric(x)) "Number" else "Text"
}
observed <- function(v) {
  x <- d[[v]][!is.na(d[[v]])]
  if (is.factor(x) || all(x %in% c(0, 1))) {
    t <- table(as.character(x))
    t <- if (is.factor(x) && v %in% c("submit_month", "submit_weekday")) table(droplevels(x)) else t[order(-t, names(t))]
    shown <- if (length(t) > 12) 5 else length(t)
    return(paste0(paste0(names(t)[seq_len(shown)], " (", num(as.integer(t)[seq_len(shown)]), ")", collapse = "; "),
                  if (shown < length(t)) paste0("; and ", length(t) - shown, " more (", length(t), " in all)") else ""))
  }
  if (is.character(x)) return(paste0(num(length(unique(x))), " different values, ", paste(unique(range(nchar(x))), collapse = " to "), " characters long"))
  r <- range(x)
  if (inherits(x, "POSIXct")) r <- format(r, "%Y-%m-%d %H:%M:%S")
  else if (inherits(x, "Date")) r <- format(r)
  else if (v %in% c("latitude", "longitude")) r <- sprintf("%.2f", r)
  else r <- num(r)
  paste(r, collapse = " to ")
}

label <- labels$label[match(names(d), labels$variable)]
label[is.na(label)] <- "UNDOCUMENTED"
definition <- vapply(items, function(i) {
  if (is.na(i$dict)) return("Not in the City's dictionary; defined by this project")
  text <- dic$description[match(i$dict, dic$field)]
  if (is.na(text)) stop("No dictionary description for ", i$dict)
  paste0("\"", trimws(gsub("[\r\n]+", " ", text)), "\" (dictionary, field `", i$dict, "`)")
}, "")
missing <- vapply(d, function(x) sum(is.na(x)), 0L)

# ---- Values outside the stated range --------------------------------------
check <- do.call(rbind, lapply(items, function(i) {
  if (is.null(i$ok)) return(NULL)
  bad <- !is.na(d[[i$variable]]) & !(i$ok %in% TRUE)
  data.frame(variable = i$variable, stated = i$stated, n = sum(bad),
             examples = paste(head(d$request_id[bad], 3), collapse = ", "))
}))
untested <- names(d)[vapply(items, function(i) is.null(i$ok), TRUE)]
out_of_range <- check[check$n > 0, ]

# ---- Write the codebook ---------------------------------------------------
get  <- function(k) vapply(items, `[[`, "", k)
cell <- function(x) gsub("|", "\\|", x, fixed = TRUE)
book <- data.frame(Variable = paste0("`", names(d), "`"), Label = label, Definition = definition,
                   Type = vapply(d, type_name, ""), Units = get("units"), `Allowed values or range (stated)` = get("stated"),
                   `Observed values or range` = vapply(names(d), observed, ""),
                   Missing = paste0(num(missing), " (", ifelse(missing > 0 & 100 * missing / n < 0.1, "<0.1", sprintf("%.1f", 100 * missing / n)), "%)"),
                   `Raw column(s)` = get("raw"), `How it was made` = get("how"), Notes = get("notes"), check.names = FALSE)
if (nrow(book) != ncol(d)) stop("The codebook has ", nrow(book), " rows, but the clean file has ", ncol(d), " columns.")
md <- function(t) c(paste0("| ", paste(names(t), collapse = " | "), " |"), paste0("|", strrep("---|", ncol(t))),
                    paste0("| ", do.call(paste, c(lapply(t, cell), sep = " | ")), " |"))

writeLines(enc2utf8(c(
  "# Codebook", "",
  "_Written by `scripts/06_codebook.R`. To change a label, edit `documentation/codebook_labels.csv` and run the script again._", "",
  paste0("- **File described:** `data/processed/get_it_done_clean.rds`, ", num(n), " rows (one per request) and ", ncol(d), " columns."),
  "- **Computed from that file:** type, observed values and missing shares.",
  "- **Definitions:** quoted from the publisher's data dictionary, `data/raw/get_it_done_requests_dictionary_datasd.csv`. Variables this project created say \"Not in the City's dictionary; defined by this project\"; their meaning is in the label and how-made columns. UNDOCUMENTED marks something about the City's own data that the dictionary does not cover.",
  "- **Stated ranges:** the dictionary lists no allowed values for any column, so each range names its source.",
  "- **Steps:** step numbers refer to `documentation/cleaning_plan.md`, carried out by `scripts/05_clean.R`.", "",
  "## Variables", "", md(book), "",
  "## Checks", "",
  paste0("- **Rows and columns:** ", nrow(book), " codebook rows, ", ncol(d), " columns in the clean file."),
  paste0("- **Labels still UNDOCUMENTED:** ", sum(label == "UNDOCUMENTED"), "."),
  paste0("- **Ranges:** ", nrow(check), " variables checked; ", nrow(out_of_range), " have values outside the stated range. Missing values are not counted as outside.",
         if (length(untested)) paste0(" Not checked, because no range is stated: ", paste0("`", untested, "`", collapse = ", "), ".") else ""), "",
  if (nrow(out_of_range)) c(md(data.frame(Variable = paste0("`", out_of_range$variable, "`"), `Stated range` = out_of_range$stated,
    `Rows outside` = num(out_of_range$n), `Example request_ids` = out_of_range$examples, check.names = FALSE)), ""),
  paste0("**Does not match its definition:** the dictionary defines `case_age_days` as the days between submission and closure, but ",
         num(sum(d$is_open == 1 & !is.na(d$days_to_close_published))), " open requests also have a value in `days_to_close_published`."), "",
  "## Columns in the combined file only", "",
  "`scripts/02_combine_files.R` adds two columns to `data/processed/get_it_done_combined.rds`. `source_file` is the raw file name, and became `raw_file` above. `id_in_multiple_files` is TRUE when a request ID is in more than one raw file, and was removed in step 17.")),
  out_path, useBytes = TRUE)

readr::write_csv(data.frame(measure = c("Rows", "Columns"), value = c(nrow(d), ncol(d))), file.path("output", "tables", "processed_data_shape.csv"))
message("Codebook rows: ", nrow(book), "; columns in the clean file: ", ncol(d), ". Saved output/tables/processed_data_shape.csv")
message("UNDOCUMENTED labels (", sum(label == "UNDOCUMENTED"), "): ", paste(names(d)[label == "UNDOCUMENTED"], collapse = ", "))
message("Outside the stated range: ", if (nrow(out_of_range)) paste0(out_of_range$variable, " ", num(out_of_range$n), " (", out_of_range$examples, ")", collapse = "; ") else "none")
message("Saved ", out_path, ". No data was changed.")
