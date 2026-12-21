# 17_page_data.R -------------------------------------------------------------------
# Builds the data for the interactive report, docs/index.html: exactly what each
# view in documentation/interactive_plan.md needs, saved as one file,
# docs/data/page_data.json.
#
# Reads:  data/processed/get_it_done_clean.rds, documentation/codebook_labels.csv,
#         report/static/numbers.tex, docs/palette.css, docs/index.html
# Writes: docs/data/page_data.json, and into docs/index.html:
#           - the same data, between the PAGE DATA START and PAGE DATA END markers;
#           - every number in the text (<span class="v" data-v="name">), from report/static/numbers.tex,
#             which 16_report_inputs.R writes, so the page and the PDF print the same numbers.
#
# Every view is a summary; no view gets one row per request, so the file holds no
# request numbers, dates, addresses, descriptions or coordinates. How each view
# summarizes and rounds is recorded in documentation/wrangling_log.md, under
# "Summaries for the interactive page". Nothing is sampled. Changes no data.

library(jsonlite)
if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder (the one that holds CLAUDE.md).")

d      <- readRDS(file.path("data", "processed", "get_it_done_clean.rds"))
labels <- read.csv(file.path("documentation", "codebook_labels.csv"), stringsAsFactors = FALSE)
lab    <- function(v) { x <- labels$label[match(v, labels$variable)]; if (anyNA(x)) stop("No codebook label for ", paste(v[is.na(x)], collapse = ", ")); x }
pct    <- function(k, n) round(100 * k / n, 1)            # shares are shown to one decimal
med    <- function(x) as.numeric(median(x))                # medians are exact (whole or half days)
types  <- c("Pothole", "Graffiti", "Streetlight")
stopifnot(!anyNA(d$days_to_close), !anyNA(d$open_over_30), !anyNA(d$repair_group))

summ <- function(g) data.frame(n = nrow(g), median_days = med(g$days_to_close), over_30_count = sum(g$open_over_30),
                               over_30_percent = pct(sum(g$open_over_30), nrow(g)))

# ---- Heat map: 66 pairs of the 12 numeric variables ---------------------------------
# Same variables, correlations and linked pairs as 08_explore.R. r to 4 decimals.
first <- c("days_to_close", "open_over_30")
vars  <- c(first, setdiff(names(d)[vapply(d, is.numeric, TRUE)], first))
stopifnot(length(vars) == 12)
m <- as.matrix(d[vars]); r <- cor(m, use = "pairwise.complete.obs"); n <- crossprod(!is.na(m))
linked <- list(c("days_to_close", "open_over_30", "open_over_30 is calculated from days_to_close"),
               c("days_to_close", "days_to_close_published", "Two versions of the same number"),
               c("open_over_30", "days_to_close_published", "open_over_30 is calculated from days_to_close, which matches the published number"),
               c("days_to_close", "is_open", "Open requests are counted to Dec 18, 2026, so each has at least 352 days"),
               c("days_to_close_published", "is_open", "Open requests are counted to Dec 18, 2026, so each has at least 352 days"),
               c("open_over_30", "is_open", "Every open request is past 30 days, because of the counting date"),
               c("backlog_at_submission", "backlog_same_type_at_submission", "The backlog of all types includes the backlog of the same type"),
               c("was_referred", "is_open", "Both come from status, and a request has one status"))
why <- function(a, b) { k <- Filter(function(x) setequal(x[1:2], c(a, b)), linked); if (length(k)) k[[1]][3] else NA }
pairs <- do.call(rbind, lapply(2:12, function(i) do.call(rbind, lapply(1:(i - 1), function(j)
  data.frame(a = vars[i], b = vars[j], r = round(r[i, j], 4), n = n[i, j], linked = why(vars[i], vars[j]))))))
stopifnot(nrow(pairs) == 66, sum(!is.na(pairs$linked)) == 8)
# The heat map's short names and order, as in 08_explore.R (Figure 6 in the page)
short <- c(days_to_close = "Days to close", days_to_close_published = "Days to close, as published", open_over_30 = "Open over 30 days",
           is_open = "Still open", is_duplicate_report = "Duplicate report", backlog_same_type_at_submission = "Backlog, same type",
           backlog_at_submission = "Backlog, all types", is_crew_reported = "Crew-logged", was_referred = "Referred",
           latitude = "Latitude", longitude = "Longitude", outside_city = "Outside the city")
stopifnot(setequal(names(short), vars))
heatmap <- list(variables = data.frame(variable = vars, label = lab(vars), short = unname(short[vars]), order = match(vars, names(short))), pairs = pairs)

# ---- Figure 3: boxes and outlying days, by type and graffiti service -----------------
# As in 11_figures.R, the box is worked out on the log of days + 1: hinges at the
# quartiles, whiskers to the furthest request within 1.5 box-lengths. Positions are
# turned back into days and rounded to 2 decimals. Requests beyond the whiskers
# are grouped by their number of days, with a count.
groups <- c(list(Pothole = d$repair_group == "Pothole", Graffiti = d$repair_group == "Graffiti", Streetlight = d$repair_group == "Streetlight"),
            setNames(lapply(c("Graffiti - Code Enforcement", "Graffiti - Private", "Graffiti - Public"), function(t) d$request_type == t),
                     c("Graffiti - Code Enforcement", "Graffiti - Private", "Graffiti - Public")))
box_rows <- list(); dots <- list()
for (k in names(groups)) {
  g <- d[groups[[k]], ]; y <- log1p(g$days_to_close)
  q <- quantile(y, c(0.25, 0.5, 0.75), names = FALSE); iqr <- q[3] - q[1]
  lo <- min(y[y >= q[1] - 1.5 * iqr]); hi <- max(y[y <= q[3] + 1.5 * iqr])
  out <- g$days_to_close[y < lo | y > hi]
  box_rows[[k]] <- data.frame(group = k, level = if (k %in% types) "type" else "graffiti service", summ(g),
                              q1_days = quantile(g$days_to_close, 0.25, names = FALSE), q3_days = quantile(g$days_to_close, 0.75, names = FALSE),
                              still_open_count = sum(g$is_open), still_open_percent = pct(sum(g$is_open), nrow(g)),
                              box_low = round(expm1(q[1]), 2), box_mid = round(expm1(q[2]), 2), box_high = round(expm1(q[3]), 2),
                              whisker_low = round(expm1(lo), 2), whisker_high = round(expm1(hi), 2), outlying_requests = length(out))
  if (length(out)) { t <- table(out); dots[[k]] <- data.frame(group = k, days = as.numeric(names(t)), requests = as.integer(t)) }
}
fig03 <- list(boxes = do.call(rbind, box_rows), outliers = do.call(rbind, dots))
rownames(fig03$boxes) <- NULL; rownames(fig03$outliers) <- NULL

# ---- Figure 8: every community with at least 30 requests of a type --------------------
# The page picks each type's 10 slowest, by median or by share, with ties kept.
cm <- d[!is.na(d$community), ]
fig08_rows <- do.call(rbind, lapply(types, function(t) {
  g <- cm[cm$repair_group == t, ]
  do.call(rbind, lapply(sort(unique(as.character(g$community))), function(c) cbind(repair_group = t, community = c, summ(g[g$community == c, ]))))
}))
# Community names as the figures print them (the same rule as 11_figures.R)
community_name <- function(x) {
  x <- gsub("\\b([a-z])", "\\U\\1", tolower(x), perl = TRUE)
  x <- sub(":", ": ", x, fixed = TRUE)
  sub("Reserve Area-Not A Community Plan", "Reserve area (no community plan)", x, fixed = TRUE)
}
fig08_rows$community_label <- community_name(fig08_rows$community)
fig08 <- list(communities = fig08_rows[fig08_rows$n >= 30, ],
              citywide = do.call(rbind, lapply(types, function(t) cbind(repair_group = t, summ(d[d$repair_group == t, ])))),
              left_out = list(small_groups = sum(fig08_rows$n < 30), small_group_requests = sum(fig08_rows$n[fig08_rows$n < 30]),
                              no_community = sum(is.na(d$community))))
rownames(fig08$communities) <- NULL

# ---- Figure 9: type by month --------------------------------------------------------
months <- levels(factor(d$submit_month, levels = month.name))
fig09 <- do.call(rbind, lapply(types, function(t) do.call(rbind, lapply(month.name, function(mo)
  cbind(repair_group = t, submit_month = mo, summ(d[d$repair_group == t & d$submit_month == mo, ]))))))

# ---- Figure 11 and the explorer: which requests are counted ------------------------------
keep_rows <- function(ref, dup, crew, sub = rep(TRUE, nrow(d))) sub & (!ref | d$was_referred == 0) & (!dup | d$is_duplicate_report == 0) & (!crew | d$is_crew_reported == 0)
fig11 <- rbind(cbind(requests_included = "All requests",        summ(d[keep_rows(FALSE, FALSE, FALSE), ])),
               cbind(requests_included = "Without referred",    summ(d[keep_rows(TRUE, FALSE, FALSE), ])),
               cbind(requests_included = "Without duplicates",  summ(d[keep_rows(FALSE, TRUE, FALSE), ])),
               cbind(requests_included = "Without crew-logged", summ(d[keep_rows(FALSE, FALSE, TRUE), ])),
               cbind(requests_included = "Without all three",   summ(d[keep_rows(TRUE, TRUE, TRUE), ])))
combos   <- expand.grid(leave_out_referred = c(FALSE, TRUE), leave_out_duplicates = c(FALSE, TRUE), leave_out_crew_logged = c(FALSE, TRUE))
explorer <- do.call(rbind, lapply(c("All types", types), function(t) {
  sub <- if (t == "All types") rep(TRUE, nrow(d)) else d$repair_group == t
  do.call(rbind, lapply(seq_len(nrow(combos)), function(i) {
    k <- keep_rows(combos$leave_out_referred[i], combos$leave_out_duplicates[i], combos$leave_out_crew_logged[i], sub)
    cbind(request_type = t, combos[i, ], of_n = sum(sub), summ(d[k, ]))
  }))
}))
rownames(explorer) <- NULL

# ---- Figure 12: the nine communities, with the type mix -------------------------------------
# Communities with at least 30 requests and more than 40% open more than 30 days, as in 11_figures.R.
by_c  <- do.call(rbind, lapply(sort(unique(as.character(cm$community))), function(c) cbind(community = c, summ(cm[cm$community == c, ]))))
nine  <- by_c$community[by_c$n >= 30 & by_c$over_30_percent > 40]
late  <- cm[cm$open_over_30 == 1 & cm$community %in% nine, ]
late$state <- ifelse(late$is_open == 1, "Still open", "Closed or referred late")
fig12 <- list(
  communities = do.call(rbind, lapply(nine, function(c) { g <- late[late$community == c, ]
    data.frame(community = c, n = by_c$n[by_c$community == c], over_30_count = nrow(g), over_30_percent = by_c$over_30_percent[by_c$community == c],
               still_open_count = sum(g$is_open), closed_late_count = sum(g$is_open == 0),
               still_open_percent = pct(sum(g$is_open), nrow(g)), closed_late_percent = pct(sum(g$is_open == 0), nrow(g)),
               referred_count = sum(g$was_referred), community_label = community_name(c)) })),
  type_mix = do.call(rbind, lapply(nine, function(c) do.call(rbind, lapply(c("Still open", "Closed or referred late"), function(s)
    do.call(rbind, lapply(types, function(t) data.frame(community = c, state = s, repair_group = t,
                                                        requests = sum(late$community == c & late$state == s & late$repair_group == t)))))))))
stopifnot(length(nine) == 9, nrow(fig12$type_mix) == 54)
fig12$communities <- fig12$communities[order(-fig12$communities$still_open_count / fig12$communities$over_30_count), ]  # as the figure orders them
rownames(fig12$communities) <- NULL

# ---- Figures 7 to 9 in the page: the two models ----------------------------------------------
# The same rows, baselines and predictors as 13_model_days.R and 14_model_over30.R, refitted here so
# the page has the predictions; the script stops if the fit differs from the saved fit tables.
baseline   <- c(request_type = "Pothole", council_district = "3", channel_group = "Mobile", submit_month = "January")
predictors <- c("request_type", "council_district", "channel_group", "backlog_same_type_at_submission", "submit_month")
used <- d[rowSums(is.na(d[predictors])) == 0, ]
stopifnot(nrow(used) == 66504)
for (v in names(baseline)) used[[v]] <- relevel(factor(as.character(used[[v]]), levels = levels(factor(d[[v]]))), ref = baseline[[v]])
fit_value <- function(file, measure) { t <- read.csv(file.path("output", "tables", file), stringsAsFactors = FALSE); as.numeric(t$value[t$measure == measure]) }
m_days <- lm(reformulate(predictors, "days_to_close"), data = used)
m_late <- lm(reformulate(predictors, "open_over_30"), data = used)
pred_days <- fitted(m_days); err_days <- used$days_to_close - pred_days; pred_late <- fitted(m_late)
r2_days <- summary(m_days)$r.squared; rmse_days <- sqrt(mean(err_days^2))
stopifnot(round(r2_days, 4) == fit_value("model_days_fit.csv", "R-squared"), round(rmse_days, 2) == fit_value("model_days_fit.csv", "Root mean squared error (days)"),
          round(summary(m_late)$r.squared, 6) == fit_value("model_over30_fit.csv", "R-squared"))
# Figures 7 and 8 have one point per request (66,504), too many for the page, so each is sent as a
# grid of counts: requests are grouped into squares 5 days wide on each axis, and the page draws one
# square per group, darker for more requests. Nothing is sampled.
bin <- 5
grid_counts <- function(x, y) {
  t <- as.data.frame(table(x = floor(x / bin) * bin, y = floor(y / bin) * bin), stringsAsFactors = FALSE)
  t <- t[t$Freq > 0, ]
  list(x = as.numeric(t$x), y = as.numeric(t$y), requests = as.integer(t$Freq))
}
fig_model_days <- list(n = nrow(used), r2 = round(r2_days, 4), rmse = round(rmse_days, 2), bin_days = bin,
                       actual_range = range(used$days_to_close), predicted_range = round(range(pred_days), 2),
                       pred_vs_actual = grid_counts(used$days_to_close, pred_days),
                       residuals = grid_counts(pred_days, err_days), error_range = round(range(err_days), 2))
stopifnot(sum(fig_model_days$pred_vs_actual$requests) == nrow(used), sum(fig_model_days$residuals$requests) == nrow(used))
# Figure 9: the prototype's histogram, bars 0.025 wide starting at 0 (closed on the left), counted for each actual outcome
width <- 0.025
start <- floor(pred_late / width + 1e-9) * width
bars  <- sort(unique(round(start, 3)))
yes   <- used$open_over_30 == 1
fig_model_over30 <- list(n = nrow(used), cutoff = 0.5, bar_width = width, n_yes = sum(yes), n_no = sum(!yes),
                         r2 = round(summary(m_late)$r.squared, 4), predicted_range = round(range(pred_late), 3),
                         bars = data.frame(start = bars, yes = as.integer(table(factor(round(start[yes], 3), levels = bars))),
                                           no = as.integer(table(factor(round(start[!yes], 3), levels = bars)))))
stopifnot(sum(fig_model_over30$bars$yes) == sum(yes), sum(fig_model_over30$bars$no) == sum(!yes))

# ---- Tables 1 to 4 and the two fitted equations ------------------------------------------------
# Taken as they are from output/tables/report_tables.json, which 16_report_inputs.R writes from the
# same cells as the PDF's tables, so the page and the PDF show the same rows, rounding and captions.
report_tables <- jsonlite::fromJSON(file.path("output", "tables", "report_tables.json"), simplifyVector = FALSE)
stopifnot(setequal(names(report_tables$tables), c("key_variables", "cleaning_rows", "confusion", "cases")), length(report_tables$equations) == 2)

# ---- Save -------------------------------------------------------------------------------
records <- c(heatmap = nrow(pairs), fig03_boxes = nrow(fig03$boxes), fig03_outliers = nrow(fig03$outliers),
             fig08_communities = nrow(fig08$communities), fig08_citywide = nrow(fig08$citywide), fig09 = nrow(fig09), fig11 = nrow(fig11),
             explorer = nrow(explorer), fig12_communities = nrow(fig12$communities), fig12_type_mix = nrow(fig12$type_mix),
             model_pred_vs_actual = length(fig_model_days$pred_vs_actual$requests), model_residuals = length(fig_model_days$residuals$requests),
             model_over30_bars = nrow(fig_model_over30$bars),
             tables = sum(vapply(report_tables$tables, function(t) length(t$rows), 0)), equation_terms = sum(vapply(report_tables$equations, function(e) length(e$terms), 0)))
used_vars <- c("days_to_close", "open_over_30", "is_open", "repair_group", "request_type", "community", "submit_month",
               "was_referred", "is_duplicate_report", "is_crew_reported")
page <- list(
  meta = list(source = "City of San Diego Get It Done requests submitted in 2025 (data.sandiego.gov), downloaded 2026-12-19",
              counted_to = "2026-12-18", built_by = "scripts/17_page_data.R from data/processed/get_it_done_clean.rds",
              requests = nrow(d), records = as.list(records),
              labels = setNames(as.list(lab(used_vars)), used_vars)),
  heatmap = heatmap, fig03 = fig03, fig08 = fig08, fig09 = fig09, fig11 = fig11, explorer = explorer, fig12 = fig12,
  fig_model_days = fig_model_days, fig_model_over30 = fig_model_over30,
  tables = report_tables$tables, equations = report_tables$equations)
dir.create(file.path("docs", "data"), recursive = TRUE, showWarnings = FALSE)
out <- file.path("docs", "data", "page_data.json")
json <- as.character(toJSON(page, dataframe = "rows", na = "null", auto_unbox = TRUE, digits = NA))
writeLines(json, out, useBytes = TRUE)

# ---- Write the data and the text's numbers into the page ------------------------------------
html_path <- file.path("docs", "index.html")
html <- paste(readLines(html_path, encoding = "UTF-8", warn = FALSE), collapse = "\n")
start <- "<!-- PAGE DATA START -->"; end <- "<!-- PAGE DATA END -->"
for (m in c(start, end)) if (lengths(regmatches(html, gregexpr(m, html, fixed = TRUE))) != 1) stop("docs/index.html must hold the marker ", m, " exactly once.")
if (grepl("</", json, fixed = TRUE) || grepl("<!--", json, fixed = TRUE)) stop("The data hold '</' or '<!--', which would break the script block in the page.")
before <- substr(html, 1, regexpr(start, html, fixed = TRUE) - 1)
after  <- substr(html, regexpr(end, html, fixed = TRUE) + nchar(end), nchar(html))
html   <- paste0(before, start, "\n<script id=\"page-data\" type=\"application/json\">", json, "</script>\n", end, after)

tex  <- readLines(file.path("report", "static", "numbers.tex"), encoding = "UTF-8")
defs <- regmatches(tex, regexec("^\\\\expandafter\\\\def\\\\csname val@(.+)\\\\endcsname\\{(.*)\\}$", tex))
defs <- defs[lengths(defs) == 3]
nums <- setNames(vapply(defs, `[`, "", 3), vapply(defs, `[`, "", 2))
nums <- sub("^-", "\u2212", nums)                       # a true minus sign for negative numbers
spans <- gregexpr('<span class="v" data-v="([^"]+)">[^<]*</span>', html)
found <- regmatches(html, spans)[[1]]
keys  <- sub('^<span class="v" data-v="([^"]+)">.*$', "\\1", found)
if (!length(keys)) stop("docs/index.html has no numbers to fill in.")
if (any(!keys %in% names(nums))) stop("These numbers in docs/index.html are not in report/static/numbers.tex: ", paste(unique(keys[!keys %in% names(nums)]), collapse = ", "))
regmatches(html, spans) <- list(paste0('<span class="v" data-v="', keys, '">', nums[keys], "</span>"))

# The page's colors must be the project palette (docs/palette.css, written from figure_style.R)
pal <- regmatches(readLines(file.path("docs", "palette.css")), regexpr("--[a-z0-9-]+: #[0-9a-f]{6};", readLines(file.path("docs", "palette.css"))))
if (!length(pal) || !all(vapply(pal, grepl, TRUE, x = html, fixed = TRUE))) stop("The colors in docs/index.html do not match docs/palette.css.")

con <- file(html_path, open = "wb"); writeBin(charToRaw(enc2utf8(paste0(html, "\n"))), con); close(con)
message("Wrote the data block and ", length(keys), " numbers (", length(unique(keys)), " different) into ", html_path)
message("Saved ", out, " (", format(file.size(out), big.mark = ","), " bytes): ", paste(names(records), records, sep = " ", collapse = ", "))
