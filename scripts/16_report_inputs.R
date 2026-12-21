# 16_report_inputs.R -------------------------------------------------------------
# Builds the parts of the static report that come from the results, so that no
# number in the report is typed by hand:
#   report/static/numbers.tex      every number the text uses, written in the text as \val{name}
#   report/static/tables/*.tex     every table and both fitted equations, built from output/tables
#   report/static/figures/*.pdf    copies of the figures the report uses
#   report/static/references.bib   the bibliography; R and package versions come from
#                                  documentation/software_versions.txt
#   output/tables/report_tables.json  the same tables and equations as plain text, cell by
#                                  cell, for the interactive page (read by 17_page_data.R)
# Reads output/tables, output/figures, and documentation/wrangling_log.md, codebook.md and
# software_versions.txt, all written by earlier scripts. Changes no data.
# Stops if a result the text states in words (which slopes are not clearly
# different from zero) no longer holds, so the text can be checked first.

out <- file.path("report", "static")
for (d in c("figures", "tables")) dir.create(file.path(out, d), recursive = TRUE, showWarnings = FALSE)

# ---- Helpers --------------------------------------------------------------------
tab  <- function(name) read.csv(file.path("output", "tables", paste0(name, ".csv")), check.names = FALSE, stringsAsFactors = FALSE)
cnt  <- function(x) formatC(round(as.numeric(x)), format = "d", big.mark = ",")   # 66558 -> 66,558
dec  <- function(x, d) sprintf(paste0("%.", d, "f"), as.numeric(x))              # fixed decimals
med  <- function(x) format(as.numeric(x), trim = TRUE)                            # 13 -> 13, 8.5 -> 8.5
md_n <- function(s) as.numeric(gsub(",", "", s))
word <- function(x, cap = FALSE) {
  w <- c("zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve")[as.integer(x) + 1]
  if (is.na(w)) stop("No word for ", x)
  if (cap) paste0(toupper(substr(w, 1, 1)), substring(w, 2)) else w
}
grab <- function(text, pattern) {                       # first number captured by the pattern
  m <- regmatches(text, regexpr(pattern, text, perl = TRUE))
  if (!length(m)) stop("Not found in the documentation: ", pattern)
  md_n(sub(pattern, "\\1", m, perl = TRUE))
}
pick <- function(df, col, ...) {                        # one cell, from exactly one matching row
  cond <- list(...); keep <- rep(TRUE, nrow(df))
  for (k in names(cond)) keep <- keep & df[[k]] == cond[[k]]
  if (sum(keep) != 1) stop("Expected one row matching ", paste(names(cond), unlist(cond), sep = " = ", collapse = ", "))
  df[[col]][keep]
}
v   <- character()
val <- function(key, value) { if (key %in% names(v)) stop("Number named twice: ", key); v[key] <<- value }
tex <- function(s) {                                    # escape text for LaTeX
  s <- gsub("\\", "\\textbackslash{}", s, fixed = TRUE)
  for (p in list(c("&", "\\&"), c("%", "\\%"), c("$", "\\$"), c("#", "\\#"), c("_", "\\_"), c("{", "\\{"), c("}", "\\}"),
                 c("~", "\\textasciitilde{}"), c("^", "\\textasciicircum{}"))) s <- gsub(p[1], p[2], s, fixed = TRUE)
  s <- gsub("\\textbackslash\\{\\}", "\\textbackslash{}", s, fixed = TRUE)
  gsub(">", "\\textgreater{}", gsub("<", "\\textless{}", s, fixed = TRUE), fixed = TRUE)
}
md_rows <- function(file, start) {                      # rows of a markdown table
  l <- grep(start, readLines(file, warn = FALSE), value = TRUE, perl = TRUE)
  lapply(l, function(x) trimws(strsplit(sub("^\\|", "", sub("\\|\\s*$", "", x)), "|", fixed = TRUE)[[1]]))
}

# ---- How long requests take ---------------------------------------------------------
q01 <- tab("eda_q01_days_spread"); names(q01)[1:3] <- c("stat", "days", "n")
val("n-all",      cnt(q01$n[1]))
val("min-days",   med(pick(q01, "days", stat = "Minimum")))
val("median-all", med(pick(q01, "days", stat = "Median")))
val("mean-all",   dec(pick(q01, "days", stat = "Mean"), 1))
val("max-days",   med(pick(q01, "days", stat = "Maximum")))

q02 <- tab("eda_q02_over_30_and_open"); names(q02)[1:4] <- c("group", "count", "n", "pct")
over30_n <- pick(q02, "count", group = "Total: Open more than 30 days (1 = yes)")
val("over30-n",      cnt(over30_n))
val("over30-pct",    dec(pick(q02, "pct", group = "Total: Open more than 30 days (1 = yes)"), 1))
val("late-closed-n", cnt(pick(q02, "count", group = "Closed or referred after more than 30 days")))
val("open-n",        cnt(pick(q02, "count", group = "Total: Still open on Dec 18, 2026 (1 = yes)")))
val("open-pct",      dec(pick(q02, "pct", group = "Total: Still open on Dec 18, 2026 (1 = yes)"), 1))
val("open-min-days", med(grab(paste(tab("eda_correlation_pairs")[[5]], collapse = " "), "at least (\\d+) days")))

# ---- Request types --------------------------------------------------------------------
q03 <- tab("eda_q03_request_type"); names(q03)[1:6] <- c("group", "type", "n", "median", "over", "pct")
types <- list(ph = c("Pothole", "All types in this group"), gr = c("Graffiti", "All types in this group"),
              ce = c("Graffiti", "Graffiti - Code Enforcement"), pr = c("Graffiti", "Graffiti - Private"),
              pu = c("Graffiti", "Graffiti - Public"), sl = c("Streetlight", "All types in this group"))
for (k in names(types)) {
  g <- types[[k]]
  val(paste0(k, "-n"),      cnt(pick(q03, "n", group = g[1], type = g[2])))
  val(paste0(k, "-median"), med(pick(q03, "median", group = g[1], type = g[2])))
  val(paste0(k, "-over"),   cnt(pick(q03, "over", group = g[1], type = g[2])))
  val(paste0(k, "-pct"),    dec(pick(q03, "pct", group = g[1], type = g[2]), 1))
}
val("sl-share-of-late", dec(100 * pick(q03, "over", group = "Streetlight", type = "All types in this group") / over30_n, 0))

# ---- Communities within each type ----------------------------------------------------------
q08 <- tab("eda_q08_community_by_type")
val("q08-groups", cnt(nrow(q08)))
val("q08-small",  cnt(sum(grepl("FLAG", q08$small_group))))
f08 <- tab("fig08_summary")
comm <- list(`ph-sanysidro` = c("Pothole", "SAN YSIDRO"), `ph-lajolla` = c("Pothole", "LA JOLLA"),
             `gr-clairemont` = c("Graffiti", "CLAIREMONT MESA"), `sl-bmr` = c("Streetlight", "BLACK MOUNTAIN RANCH"),
             `sl-peninsula` = c("Streetlight", "PENINSULA"), `sl-lajolla` = c("Streetlight", "LA JOLLA"))
for (k in names(comm)) {
  val(paste0("c-", k, "-median"), med(pick(f08, "median_days", repair_group = comm[[k]][1], community = comm[[k]][2])))
  val(paste0("c-", k, "-n"),      cnt(pick(f08, "n", repair_group = comm[[k]][1], community = comm[[k]][2])))
}
for (g in c(ph = "Pothole", gr = "Graffiti", sl = "Streetlight")) {
  city <- unique(f08$citywide_median[f08$repair_group == g]); stopifnot(length(city) == 1)
  val(paste0("c-", names(which(c(ph = "Pothole", gr = "Graffiti", sl = "Streetlight") == g)), "-city"), med(city))
}

# ---- Month submitted -------------------------------------------------------------------
f09 <- tab("fig09_summary")
for (m in c(feb = "February", mar = "March", dec = "December")) {
  k <- names(which(c(feb = "February", mar = "March", dec = "December") == m))
  val(paste0("ph-", k, "-pct"),  dec(pick(f09, "over_30_percent", repair_group = "Pothole", submit_month = m), 1))
  val(paste0("ph-", k, "-over"), cnt(pick(f09, "over_30_count", repair_group = "Pothole", submit_month = m)))
  val(paste0("ph-", k, "-n"),    cnt(pick(f09, "n", repair_group = "Pothole", submit_month = m)))
}
val("ph-mar-pct0", dec(pick(f09, "over_30_percent", repair_group = "Pothole", submit_month = "March"), 0))
maynov <- f09$over_30_percent[f09$repair_group == "Pothole" & f09$submit_month %in% c("May", "June", "July", "August", "September", "October", "November")]
stopifnot(length(maynov) == 7)
val("ph-maynov-min",  dec(min(maynov), 1))
val("ph-maynov-max",  dec(max(maynov), 1))
val("ph-maynov-max0", dec(max(maynov), 0))
for (g in c(gr = "Graffiti", sl = "Streetlight")) {
  k <- names(which(c(gr = "Graffiti", sl = "Streetlight") == g)); p <- f09$over_30_percent[f09$repair_group == g]
  stopifnot(length(p) == 12)
  val(paste0(k, "-month-min"), dec(min(p), 1)); val(paste0(k, "-month-max"), dec(max(p), 1))
}
q07 <- tab("eda_q07_month"); names(q07)[1:2] <- c("month", "n")
stopifnot(nrow(q07) == 12)
val("month-min-n", cnt(min(q07$n))); val("month-max-n", cnt(max(q07$n)))

# ---- Report channel ---------------------------------------------------------------------
q06 <- tab("eda_q06_report_channel"); names(q06)[1:6] <- c("by", "group", "n", "median", "over", "pct")
q06 <- q06[grepl("^How it was reported", q06$by), ]
for (ch in c(mobile = "Mobile", web = "Web", phone = "Phone", crew = "Crew/Self Generated", other = "Other")) {
  k <- names(which(c(mobile = "Mobile", web = "Web", phone = "Phone", crew = "Crew/Self Generated", other = "Other") == ch))
  val(paste0(k, "-n"),      cnt(pick(q06, "n", group = ch)))
  val(paste0(k, "-median"), med(pick(q06, "median", group = ch)))
  val(paste0(k, "-over"),   cnt(pick(q06, "over", group = ch)))
  val(paste0(k, "-pct"),    dec(pick(q06, "pct", group = ch), 1))
}
val("other-n-word", word(pick(q06, "n", group = "Other")))
q10 <- tab("eda_q10_channel_by_type"); names(q10)[1:5] <- c("group", "channel", "n", "median", "small")
val("web-sl-share",    dec(100 * pick(q10, "n", group = "Streetlight", channel = "Web") / pick(q06, "n", group = "Web"), 0))
val("mobile-sl-share", dec(100 * pick(q10, "n", group = "Streetlight", channel = "Mobile") / pick(q06, "n", group = "Mobile"), 0))
ph_ch <- q10$median[q10$group == "Pothole" & !grepl("FLAG", q10$small)]       # channels with 30 or more requests
val("ph-channel-min", med(min(ph_ch))); val("ph-channel-max", med(max(ph_ch)))
val("sl-phone-median",  med(pick(q10, "median", group = "Streetlight", channel = "Phone")))
val("sl-mobile-median", med(pick(q10, "median", group = "Streetlight", channel = "Mobile")))
val("sl-phone-n",       cnt(pick(q10, "n", group = "Streetlight", channel = "Phone")))

# ---- Late requests still open, by community --------------------------------------------------
f12 <- tab("fig12_summary")
val("f12-count-word", word(nrow(f12)))
for (cm in c(balboa = "BALBOA PARK", missionbeach = "MISSION BEACH", carmel = "CARMEL VALLEY", scripps = "SCRIPPS MIRAMAR RANCH", downtown = "DOWNTOWN")) {
  k <- names(which(c(balboa = "BALBOA PARK", missionbeach = "MISSION BEACH", carmel = "CARMEL VALLEY", scripps = "SCRIPPS MIRAMAR RANCH", downtown = "DOWNTOWN") == cm))
  val(paste0("so-", k, "-pct"),  dec(pick(f12, "still_open_percent", community = cm), 1))
  val(paste0("so-", k, "-late"), cnt(pick(f12, "over_30_count", community = cm)))
}
val("so-downtown-n", cnt(pick(f12, "n", community = "DOWNTOWN")))

# ---- Which records are counted ------------------------------------------------------------
f11 <- tab("fig11_summary"); n_all <- md_n(v[["n-all"]])
stopifnot(pick(f11, "n", requests_included = "All requests") == n_all)
val("scope-all-median", med(pick(f11, "median_days", requests_included = "All requests")))
val("scope-all-pct",    dec(pick(f11, "over_30_percent", requests_included = "All requests"), 1))
for (s in c(nocrew = "Without crew-logged", nodup = "Without duplicates", none = "Without all three", noref = "Without referred")) {
  k <- names(which(c(nocrew = "Without crew-logged", nodup = "Without duplicates", none = "Without all three", noref = "Without referred") == s))
  val(paste0("scope-", k, "-left"),    cnt(pick(f11, "n", requests_included = s)))
  val(paste0("scope-", k, "-removed"), cnt(n_all - pick(f11, "n", requests_included = s)))
  val(paste0("scope-", k, "-median"),  med(pick(f11, "median_days", requests_included = s)))
  val(paste0("scope-", k, "-pct"),     dec(pick(f11, "over_30_percent", requests_included = s), 1))
}

# ---- Correlations ------------------------------------------------------------------------
cp <- tab("eda_correlation_pairs"); names(cp)[1:4] <- c("a", "b", "r", "n")
corr <- function(x, y) { r <- cp$r[(cp$a == x & cp$b == y) | (cp$a == y & cp$b == x)]; if (length(r) != 1) stop("No single pair: ", x, " / ", y); r }
lab_days <- "Days from submission to closing (open: to Dec 18, 2026)"; lab_over <- "Open more than 30 days (1 = yes)"
val("r-days-over30", dec(corr(lab_days, lab_over), 2))
val("r-over30-dup",  dec(corr(lab_over, "Duplicate of an earlier report (has a parent request) (1 = yes)"), 2))
val("r-over30-crew", dec(corr(lab_over, "Report channel is \"Crew/Self Generated\" (1 = yes)"), 2))
bt <- tab("eda_backlog_by_type"); names(bt)[1:5] <- c("counted", "group", "n", "r_days", "r_over")
bt <- bt[bt$counted == "Open requests of the same type in the same community when submitted", ]
val("r-backlog-days",    dec(pick(bt, "r_days", group = "All types pooled"), 2))
val("r-backlog-over30",  dec(pick(bt, "r_over", group = "All types pooled"), 2))
val("r-backlog-n",       cnt(pick(bt, "n", group = "All types pooled")))
val("r-backlog-sl-days", dec(pick(bt, "r_days", group = "Streetlight"), 2))
val("r-backlog-sl-n",    cnt(pick(bt, "n", group = "Streetlight")))

# ---- Coverage and predictors -----------------------------------------------------------------
cand <- tab("candidate_predictors"); cd <- cand[cand$target == "days_to_close", ]
val("no-community",   cnt(n_all - pick(cd, "n", variable = "community")))
val("no-district",    cnt(n_all - pick(cd, "n", variable = "council_district")))
val("districts-word", word(pick(cd, "groups", variable = "council_district")))
val("weekday-under",  dec(ceiling(2 * max(cand$variation_percent[cand$variable == "submit_weekday"])) / 2, 1))  # rounded up to the next 0.5

# ---- Model 1: days to close ----------------------------------------------------------------
fit1 <- tab("model_days_fit"); f1 <- function(m) pick(fit1, "value", measure = m)
used <- f1("Rows used")
val("m-used", cnt(used)); val("m-left", cnt(f1("Rows left out")))
val("m-left-pct", dec(100 * f1("Rows left out") / f1("Rows in the processed data"), 2))
val("m-miss-backlog", cnt(f1("Missing backlog_same_type_at_submission")))
val("m-miss-district", cnt(f1("Missing council_district")))
val("m-miss-channel", cnt(f1("Missing channel_group")))
val("m1-r2", dec(f1("R-squared"), 3)); val("m1-r2-pct", dec(100 * f1("R-squared"), 1))
val("m1-rmse", dec(f1("Root mean squared error (days)"), 1)); val("m1-rmse0", dec(f1("Root mean squared error (days)"), 0))
val("m1-below0", cnt(f1("Predictions below 0 days"))); val("m1-below0-pct", dec(100 * f1("Predictions below 0 days") / used, 1))

e1 <- tab("model_days_estimates"); b1 <- function(t) pick(e1, "estimate", term = t); s1 <- function(t) pick(e1, "std_error", term = t)
val("m1-int", dec(b1("(Intercept)"), 2))
val("m1-sl",  dec(b1("request_typeStreet Light Maintenance"), 2))
val("m1-sl-lo", dec(b1("request_typeStreet Light Maintenance") - 1.96 * s1("request_typeStreet Light Maintenance"), 1))
val("m1-sl-hi", dec(b1("request_typeStreet Light Maintenance") + 1.96 * s1("request_typeStreet Light Maintenance"), 1))
val("m1-ce",  dec(b1("request_typeGraffiti - Code Enforcement"), 2))
val("m1-pr",  dec(b1("request_typeGraffiti - Private"), 2))
val("m1-d5",  dec(b1("council_district5"), 2))
val("m1-d4-abs",    dec(abs(b1("council_district4")), 2))
val("m1-phone-abs", dec(abs(b1("channel_groupPhone")), 2))
bk <- "backlog_same_type_at_submission"
val("m1-backlog100-abs", dec(abs(100 * b1(bk)), 2))
val("m1-backlog100-lo",  dec(100 * (abs(b1(bk)) - 1.96 * s1(bk)), 2))
val("m1-backlog100-hi",  dec(100 * (abs(b1(bk)) + 1.96 * s1(bk)), 2))
val("m1-feb", dec(b1("submit_monthFebruary"), 2))
val("m1-mar", dec(b1("submit_monthMarch"), 2))

# ---- Model 2: open more than 30 days ------------------------------------------------------------
fit2 <- tab("model_over30_fit"); f2 <- function(m) pick(fit2, "value", measure = m)
stopifnot(f2("Rows used") == used)
val("m2-r2", dec(f2("R-squared"), 3)); val("m2-r2-pct", dec(100 * f2("R-squared"), 1))
val("m2-avg-pct", dec(100 * f2("Average predicted probability"), 1))
val("m2-min", dec(f2("Smallest predicted probability"), 3)); val("m2-max", dec(f2("Largest predicted probability"), 3))
val("m2-out", cnt(f2("Predictions below 0 or above 1"))); val("m2-out-pct", dec(100 * f2("Share below 0 or above 1"), 1))
val("m2-below", cnt(f2("Predictions below 0"))); val("m2-above", cnt(f2("Predictions above 1")))
tp <- f2("Predicted yes, actual yes"); fp <- f2("Predicted yes, actual no"); fn <- f2("Predicted no, actual yes"); tn <- f2("Predicted no, actual no")
stopifnot(tp + fp + fn + tn == used)
val("m2-acc", dec(100 * f2("Share classified correctly"), 1)); val("m2-base", dec(100 * f2("Share correct by always guessing no"), 1))
val("m2-caught", dec(100 * f2("Share of actual yes rows predicted yes"), 1))
val("m2-tp", cnt(tp)); val("m2-actual-yes", cnt(tp + fn)); val("m2-fp", cnt(fp)); val("m2-flagged", cnt(tp + fp))
val("m2-fp-pct", dec(100 * fp / (tp + fp), 1))

e2 <- tab("model_over30_estimates"); b2 <- function(t) pick(e2, "estimate", term = t); s2 <- function(t) pick(e2, "std_error", term = t)
pts <- function(x, d = 1) dec(100 * x, d)                                   # probability -> percentage points
val("m2-int-pct", pts(b2("(Intercept)")))
val("m2-sl", pts(b2("request_typeStreet Light Maintenance")))
val("m2-sl-lo", pts(b2("request_typeStreet Light Maintenance") - 1.96 * s2("request_typeStreet Light Maintenance")))
val("m2-sl-hi", pts(b2("request_typeStreet Light Maintenance") + 1.96 * s2("request_typeStreet Light Maintenance")))
val("m2-ce", pts(b2("request_typeGraffiti - Code Enforcement")))
val("m2-pu-abs", pts(abs(b2("request_typeGraffiti - Public"))))
val("m2-mar", pts(b2("submit_monthMarch"))); val("m2-mar0", pts(b2("submit_monthMarch"), 0))
val("m2-feb", pts(b2("submit_monthFebruary"))); val("m2-feb0", pts(b2("submit_monthFebruary"), 0))
val("m2-dec", pts(b2("submit_monthDecember")))
val("m2-d1", pts(b2("council_district1"))); val("m2-d4-abs", pts(abs(b2("council_district4"))))
val("m2-backlog100", dec(1e4 * b2(bk), 2))                                   # 100 requests, in percentage points
val("m2-backlog100-lo", dec(1e4 * (b2(bk) - 1.96 * s2(bk)), 2))
val("m2-backlog100-hi", dec(1e4 * (b2(bk) + 1.96 * s2(bk)), 2))

# The text names the slopes that are not clearly different from zero (|t| below 1.96).
not_clear <- function(e) sort(e$term[e$term != "(Intercept)" & abs(e$t_value) < 1.96])
if (!identical(not_clear(e1), sort(c("council_district1", "council_district2", "submit_monthApril", "submit_monthMay", "channel_groupOther"))) ||
    !identical(not_clear(e2), sort(c("council_district5", "channel_groupWeb", "channel_groupOther"))))
  stop("The slopes that are not clearly different from zero have changed. Update the text of Section 5 before rebuilding.")

# ---- Three cases -------------------------------------------------------------------------
cs <- tab("model_cases")
val("case1-days",    dec(cs$predicted_days[cs$case == 1], 1))
val("case3-similar", cnt(cs$n_type_channel_district[cs$case == 3]))
val("cases-word",    word(nrow(cs)))

# ---- Cleaning steps, from the wrangling log written by 07_validate.R --------------------------------
wl <- md_rows(file.path("documentation", "wrangling_log.md"), "^\\| \\d+ \\|")
wl_after  <- function(step) md_n(wl[[step]][7])
wl_before <- function(step) md_n(wl[[step]][6])
wl_text   <- paste(vapply(wl, `[`, "", 4), collapse = " ")
stopifnot(wl_after(1) == wl_before(2))
val("rows-combined", cnt(wl_after(1))); val("rows-2025", cnt(wl_after(2)))
val("rows-types", cnt(wl_after(3))); val("rows-dedup", cnt(wl_after(4)))
stopifnot(wl_after(4) == n_all)
val("dup-in-two",    cnt(grab(wl_text, "For (\\d+) requests listed in two files")))
val("long-waits",    cnt(grab(wl_text, "Kept ([\\d,]+) waits over 365 days")))
val("days-differ",   cnt(grab(wl_text, "(\\d+) values differ from the published number")))
val("referred-n",    v[["scope-noref-removed"]])
val("duplicates-n",  v[["scope-nodup-removed"]])
outside <- grab(wl_text, "Marked (\\d+) requests outside the city boundary")
val("outside-n", cnt(outside)); val("outside-word-cap", word(outside, cap = TRUE))

# ---- The City's dashboard count, from output/tables/dashboard_comparison.csv (03_provenance_checks.R) ----------
dc <- tab("dashboard_comparison"); dv <- function(m) pick(dc, "value", measure = m)
stopifnot(dv("Rows submitted in 2025, the three files") == wl_after(2))
val("dashboard-2025", cnt(dv("Requests submitted in 2025, City dashboard")))
val("dashboard-gap", cnt(dv("Dashboard minus files"))); val("dashboard-gap-pct", dec(dv("Difference as % of the files"), 1))

# ---- Size of the processed data, from output/tables/processed_data_shape.csv (06_codebook.R) -----------------
sh <- tab("processed_data_shape")
cb <- md_rows(file.path("documentation", "codebook.md"), "^\\| `")
stopifnot(pick(sh, "value", measure = "Columns") == length(cb), pick(sh, "value", measure = "Rows") == n_all)
val("codebook-cols", cnt(pick(sh, "value", measure = "Columns")))

# ---- Bands of predictions and large misses, from 13_model_days.R ------------------------------------------
bd <- tab("model_days_bands"); ms <- tab("model_days_misses")
val("band1-high", cnt(pick(bd, "shown_high", band = 1)))
val("band2-low",  cnt(pick(bd, "shown_low", band = 2))); val("band2-high", cnt(pick(bd, "shown_high", band = 2)))
val("band3-low",  cnt(pick(bd, "shown_low", band = 3))); val("band3-high", cnt(pick(bd, "shown_high", band = 3)))
val("miss-split", cnt(unique(ms$split_at_days))); val("miss-threshold", cnt(unique(ms$miss_threshold_days)))

# ---- numbers.tex -------------------------------------------------------------------------
writeLines(c("% Written by scripts/16_report_inputs.R from output/tables and the documentation. Do not edit by hand.",
             "% In the text, \\val{name} prints the number with that name.",
             "\\newcommand{\\val}[1]{\\ifcsname val@#1\\endcsname\\csname val@#1\\endcsname\\else\\textbf{??#1??}\\fi}",
             sprintf("\\expandafter\\def\\csname val@%s\\endcsname{%s}", names(v), v)),
           file.path(out, "numbers.tex"))

# ---- Tables -------------------------------------------------------------------------------
# Each table is also kept as plain text, cell by cell, so the interactive page shows exactly the same table.
page_tables <- list()
plain <- function(s) trimws(gsub("\\%", "%", gsub("--", "\u2013", s, fixed = TRUE), fixed = TRUE))
write_table <- function(name, caption, label, spec, header, rows, mid = integer()) {
  page_tables[[name]] <<- list(caption = plain(caption), header = plain(strsplit(header, " & ", fixed = TRUE)[[1]]),
                               rows = lapply(rows, function(r) plain(strsplit(r, " & ", fixed = TRUE)[[1]])), rule_before = as.list(mid))
  body <- character()
  for (i in seq_along(rows)) { if (i %in% mid) body <- c(body, "\\midrule"); body <- c(body, paste(rows[[i]], "\\\\")) }
  writeLines(c("% Written by scripts/16_report_inputs.R. Do not edit by hand.",
               "\\begin{table}[htbp]", "\\centering", "\\small", paste0("\\caption{", caption, "}"), paste0("\\label{", label, "}"),
               paste0("\\begin{tabular}{", spec, "}"), "\\toprule", paste(header, "\\\\"), "\\midrule", body,
               "\\bottomrule", "\\end{tabular}", "\\end{table}"), file.path(out, "tables", paste0(name, ".tex")))
}
districts <- sort(as.integer(c(sub("council_district", "", grep("^council_district", e1$term, value = TRUE)), unique(e1$compared_with[grepl("^council_district", e1$term)]))))
q04 <- tab("eda_q04_community"); names(q04)[2:3] <- c("community", "n")
write_table("key_variables", paste0("Key variables (", v[["n-all"]], " requests)"), "tab:vars",
  ">{\\raggedright}p{3.4cm} >{\\raggedright}p{2.0cm} >{\\raggedright\\arraybackslash}p{9.4cm}", "Variable & Kind & Values in the data",
  list(paste0("Days to close & Number & ", v[["min-days"]], " to ", v[["max-days"]], " days; median ", v[["median-all"]], ", mean ", v[["mean-all"]], ". Open requests counted to Dec 18, 2026"),
       paste0("Open more than 30 days & Yes or no & Yes for ", v[["over30-n"]], " requests (", v[["over30-pct"]], "\\%)"),
       paste0("Still open & Yes or no & Yes for ", v[["open-n"]], " requests (", v[["open-pct"]], "\\%)"),
       paste0("Request type & Category & Pothole ", v[["ph-n"]], "; Graffiti -- Public ", v[["pu-n"]], "; Graffiti -- Code Enforcement ", v[["ce-n"]],
              "; Graffiti -- Private ", v[["pr-n"]], "; Streetlight ", v[["sl-n"]]),
       paste0("Council district & Category & Districts ", min(districts), " to ", max(districts)),
       paste0("Community planning area & Category & The City's planning areas (e.g. Downtown, ", cnt(pick(q04, "n", community = "DOWNTOWN")), " requests)"),
       paste0("Report channel & Category & Mobile app ", v[["mobile-n"]], "; crew-logged ", v[["crew-n"]], "; web ", v[["web-n"]], "; phone ", v[["phone-n"]],
              "; other ", v[["other-n"]], "; missing ", v[["m-miss-channel"]]),
       paste0("Month submitted & Category & January to December 2025; ", v[["month-min-n"]], " to ", v[["month-max-n"]], " requests a month"),
       paste0("Same-type backlog & Number & Requests of the same type already open in the same community on arrival; ",
              cnt(cs$backlog_min_all[1]), " to ", cnt(cs$backlog_max_all[1]))))

write_table("cleaning_rows", "Cleaning steps that changed the row count", "tab:rows",
  ">{\\raggedright}p{6.3cm} >{\\raggedright}p{5.4cm} r", "Decision & Reason & Rows after",
  list(paste0("Stack the three City files & One table for analysis & ", v[["rows-combined"]]),
       paste0("Keep requests submitted in 2025 & The study period & ", v[["rows-2025"]]),
       paste0("Keep the five pothole, graffiti and streetlight types & The problems in the problem statements & ", v[["rows-types"]]),
       paste0("For ", v[["dup-in-two"]], " requests listed in two files, keep the newer row & One row per request, in its latest state & ", v[["rows-dedup"]]),
       paste0("Leave out ", v[["m-left"]], " requests missing a predictor (models only) & A regression cannot use a missing value & ", v[["m-used"]])),
  mid = 5)

cutoff <- 0.5   # the cutoff used in 14_model_over30.R
write_table("confusion", paste0("Predicted against actual, with a cutoff of ", cutoff, " (", v[["m-used"]], " requests)"), "tab:confusion",
  "lrrr", " & Actually over 30 days & Actually not & Total",
  list(paste("Predicted yes &", cnt(tp), "&", cnt(fp), "&", cnt(tp + fp)),
       paste("Predicted no &", cnt(fn), "&", cnt(tn), "&", cnt(fn + tn)),
       paste("Total &", cnt(tp + fn), "&", cnt(fp + tn), "&", cnt(used))),
  mid = 3)

type_name <- c("Pothole" = "Pothole", "Street Light Maintenance" = "Streetlight", "Graffiti - Code Enforcement" = "Code Enforcement graffiti",
               "Graffiti - Private" = "private-property graffiti", "Graffiti - Public" = "public graffiti")
channel_name <- c(Mobile = "mobile app", Web = "web", Phone = "phone", "Crew/Self Generated" = "crew-logged", Other = "other")
write_table("cases", paste("Predictions for", word(nrow(cs)), "example requests"), "tab:cases",
  ">{\\raggedright}p{8.2cm} r r", "Case & Predicted days & Chance over 30 days",
  lapply(seq_len(nrow(cs)), function(i) with(cs[i, ], paste0(case, ". ", type_name[[request_type]], ", ", channel_name[[channel_group]], ", District ", council_district,
    ", ", submit_month, ", backlog of ", cnt(backlog_same_type_at_submission), " & ", dec(predicted_days, 1), " & ", dec(100 * predicted_probability_over_30, 1), "\\%"))))

# ---- Fitted equations ------------------------------------------------------------------------------
page_equations <- list()
equation <- function(e, lhs, digits, backlog_coef) {
  label <- function(t) {
    if (startsWith(t, "request_type")) c("Graffiti - Code Enforcement" = "Graffiti -- Code Enforcement", "Graffiti - Private" = "Graffiti -- Private",
                                         "Graffiti - Public" = "Graffiti -- Public", "Street Light Maintenance" = "Streetlight")[[sub("request_type", "", t)]]
    else if (startsWith(t, "council_district")) paste0("D", sub("council_district", "", t))
    else if (startsWith(t, "channel_group")) c(Web = "Web", Phone = "Phone", "Crew/Self Generated" = "Crew-logged", Other = "Other")[[sub("channel_group", "", t)]]
    else if (startsWith(t, "submit_month")) substr(sub("submit_month", "", t), 1, 3)
    else stop("No label for ", t)
  }
  page_equations[[lhs]] <<- list(left = lhs, intercept = dec(e$estimate[1], digits), terms = lapply(seq_len(nrow(e))[-1], function(i) {
    b <- e$estimate[i]
    list(sign = if (b < 0) "\u2212" else "+", coefficient = if (e$term[i] == bk) backlog_coef(abs(b)) else dec(abs(b), digits),
         label = if (e$term[i] == bk) "Backlog" else plain(label(e$term[i])), times = e$term[i] == bk)
  }))
  terms <- vapply(seq_len(nrow(e))[-1], function(i) {
    b <- e$estimate[i]; s <- if (b < 0) "-" else "+"
    if (e$term[i] == bk) paste0(s, " ", backlog_coef(abs(b)), " \\times \\text{Backlog}")
    else paste0(s, " ", dec(abs(b), digits), "\\,[\\text{", label(e$term[i]), "}]")
  }, "")
  vis <- function(s) nchar(gsub("\\\\[a-z]+|[{}\\[\\],]", "", s, perl = TRUE))
  lines <- character(); cur <- dec(e$estimate[1], digits)
  for (x in terms) if (vis(paste(cur, x)) > 62) { lines <- c(lines, cur); cur <- x } else cur <- paste(cur, x)
  lines <- c(lines, cur)
  c("\\begin{align*}", paste0("\\text{", lhs, "} = {} & ", lines[1], " \\\\"),
    if (length(lines) > 2) paste0("& ", lines[2:(length(lines) - 1)], " \\\\"), paste0("& ", lines[length(lines)]), "\\end{align*}")
}
stopifnot(e1$term[1] == "(Intercept)", e2$term[1] == "(Intercept)")
writeLines(c("% Written by scripts/16_report_inputs.R from output/tables/model_days_estimates.csv. Do not edit by hand.",
             equation(e1, "Predicted days", 2, function(b) dec(b, 4))), file.path(out, "tables", "equation_days.tex"))
writeLines(c("% Written by scripts/16_report_inputs.R from output/tables/model_over30_estimates.csv. Do not edit by hand.",
             equation(e2, "Predicted probability", 4, function(b) format(signif(b, 3), scientific = FALSE))), file.path(out, "tables", "equation_over30.tex"))
jsonlite::write_json(list(tables = page_tables, equations = unname(page_equations)), file.path("output", "tables", "report_tables.json"),
                     auto_unbox = TRUE, pretty = TRUE)

# ---- Appendix A (codebook) and B (wrangling log) ---------------------------------------------------------
breakable <- function(s) gsub("\\_", "\\_\\allowbreak{}", s, fixed = TRUE)                 # long names may wrap at underscores
shorten   <- function(s, n) {
  s <- gsub("`", "", s, fixed = TRUE); if (nchar(s) <= n) return(s)
  s <- sub(" [^ ]*$", "", substr(s, 1, n)); paste0(sub("[;,]+$", "", s), " ...")
}
short_files <- function(s) gsub("\\_datasd.csv", "", gsub("get\\_it\\_done\\_requests\\_", "", s, fixed = TRUE), fixed = TRUE)
long_table <- function(name, label, caption, spec, header, rows, ncol) {
  writeLines(c("% Written by scripts/16_report_inputs.R. Do not edit by hand.",
               "{\\footnotesize", "\\setlength{\\tabcolsep}{4pt}", paste0("\\begin{longtable}{", spec, "}"),
               paste0("\\caption{", caption, "}\\label{", label, "}\\\\"),
               paste("\\toprule", header, "\\\\ \\midrule \\endfirsthead"),
               paste0("\\multicolumn{", ncol, "}{l}{\\emph{Table~\\ref{", label, "}, continued}} \\\\"),
               paste("\\toprule", header, "\\\\ \\midrule \\endhead"),
               paste(rows, "\\\\"), "\\bottomrule", "\\end{longtable}", "}"), file.path(out, "tables", paste0(name, ".tex")))
}
long_table("codebook", "tab:codebook", "Codebook of the processed data",
  ">{\\raggedright}p{3.0cm} >{\\raggedright}p{3.6cm} >{\\raggedright}p{1.5cm} >{\\raggedright}p{4.6cm} >{\\raggedright\\arraybackslash}p{1.5cm}",
  "Column & Label & Kind & Values in the data & Missing",
  vapply(cb, function(c) breakable(short_files(paste(tex(gsub("`", "", c[1])), tex(c[2]), tex(c[4]), tex(shorten(c[7], 120)), tex(c[8]), sep = " & "))), ""), 5)
long_table("wrangling_log", "tab:wrangling", "Wrangling log: every change to the data, in order",
  "r >{\\raggedright}p{2.2cm} >{\\raggedright}p{6.2cm} >{\\raggedright}p{3.2cm} r",
  "Step & Script & What was done & Why & Rows after",
  vapply(wl, function(c) breakable(paste(c[1], tex(c[3]), tex(gsub("`", "", c[4])), tex(gsub("`", "", c[5])), tex(c[7]), sep = " & ")), ""), 5)

# ---- Figures ---------------------------------------------------------------------------------------
figures <- c("fig03_days_to_close_by_type", "fig08_slowest_communities_by_type", "fig09_over_30_by_month_and_type",
             "fig12_late_requests_still_open", "fig11_headline_by_records_included", "eda_correlation_heatmap",
             "fig_model_days_pred_vs_actual", "fig_model_days_residuals", "fig_model_over30_pred_by_actual")
src <- file.path("output", "figures", paste0(figures, ".pdf"))
if (!all(file.exists(src))) stop("Missing figure: ", paste(src[!file.exists(src)], collapse = ", "))
stopifnot(all(file.copy(src, file.path(out, "figures"), overwrite = TRUE)))
old <- setdiff(list.files(file.path(out, "figures")), basename(src))
if (length(old)) message("Figures in report/static/figures that the report does not use: ", paste(old, collapse = ", "))

# ---- Bibliography ------------------------------------------------------------------------------
sv <- readLines(file.path("documentation", "software_versions.txt"), warn = FALSE)
r_version <- sub("^R version ([0-9.]+).*", "\\1", grep("^R version", sv, value = TRUE)[1])
loaded <- sv[(grep("^PACKAGES THE SCRIPTS LOAD", sv) + 2):(grep("^PACKAGES THOSE NEED", sv) - 2)]
loaded <- trimws(loaded[nzchar(trimws(loaded))])
pkgs   <- paste(sub("\\s+", " ", loaded), collapse = ", ")
writeLines(c("% Written by scripts/16_report_inputs.R. R and package versions come from documentation/software_versions.txt.",
  "@misc{sd_getitdone,",
  "  author = {{City of San Diego, Performance \\& Analytics Department}},",
  "  title = {{Get It Done requests}},",
  "  year = {2026},",
  "  howpublished = {Data set: requests closed in 2025, closed in 2026, open requests, and data dictionary. City of San Diego Open Data Portal. \\url{https://data.sandiego.gov/datasets/get-it-done-311/}},",
  "  note = {Retrieved December 19, 2026. Released under the Open Data Commons Public Domain Dedication and Licence}",
  "}", "",
  "@misc{sd_dashboard,",
  "  author = {{City of San Diego}},",
  "  title = {{Get It Done 311 reports by year}},",
  "  year = {2026},",
  "  howpublished = {Dashboard. \\url{https://data.sandiego.gov/help/dashboards/getitdone-311-reports-by-year/}},",
  "  note = {Retrieved December 19, 2026}",
  "}", "",
  "@misc{sangis_boundary,",
  "  author = {{SanGIS / SANDAG}},",
  "  title = {{Municipal boundaries}},",
  "  year = {2026},",
  "  howpublished = {Map file. \\url{https://data.sandiego.gov/datasets/gis-city-boundary/}},",
  "  note = {Retrieved December 19, 2026}",
  "}", "",
  "@manual{r_core,",
  "  author = {{R Core Team}},",
  paste0("  title = {{R: A language and environment for statistical computing (Version ", r_version, ")}},"),
  "  organization = {R Foundation for Statistical Computing},",
  "  year = {2026},",
  "  note = {\\url{https://www.R-project.org/}}",
  "}", "",
  "@misc{r_packages,",
  "  author = {{CRAN}},",
  paste0("  title = {{R packages used: ", pkgs, "}},"),
  "  year = {2026},",
  "  howpublished = {\\url{https://cran.r-project.org/}}",
  "}"), file.path(out, "references.bib"))

message("Wrote ", length(v), " numbers, 8 tables and equations, ", length(figures), " figures and the bibliography to ", out)
