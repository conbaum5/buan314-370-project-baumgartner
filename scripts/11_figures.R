# 11_figures.R
# Draws the project's finished figures. Each figure is numbered to match its
# sub-question in documentation/eda_plan.md.
#
# Reads:  data/processed/get_it_done_clean.rds
#         documentation/codebook_labels.csv (axis labels)
#         scripts/figure_style.R (look and colors)
# Writes: output/figures/figNN_....png and .pdf, for these figures:
#           3  days to close by request type (box plot)
#           8  slowest communities for each request type (dot plot)
#           9  share open more than 30 days by month and type (line chart)
#          11  headline numbers with and without some records (bar chart)
#          12  late requests still open or closed, by community (stacked bars)
#         output/tables/figNN_summary.csv, the numbers behind each figure
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

library(readr)
source(file.path("scripts", "figure_style.R"), local = TRUE)

d      <- readRDS(file.path("data", "processed", "get_it_done_clean.rds"))
labels <- read_csv(file.path("documentation", "codebook_labels.csv"), show_col_types = FALSE)
label  <- function(v) labels[[2]][match(v, labels[[1]])]  # a variable's label in the codebook
comma  <- function(x) format(x, big.mark = ",", trim = TRUE)
wrap   <- function(x, width) paste(strwrap(x, width), collapse = "\n")
no_code <- function(x) sub(" (1 = yes)", "", x, fixed = TRUE)  # drops the 0/1 note from a label

# Text sizes for a figure 6.5 inches wide
theme_report <- function(...) {
  theme_project(base_size = 11) +
    theme(plot.title = element_text(size = 12, lineheight = 1.05, margin = margin(b = 8)), ...)
}
# Saves the table behind a figure and prints it
save_table <- function(x, name) {
  write_csv(x, file.path("output", "tables", paste0(name, "_summary.csv")))
  cat("\n", name, "\n", sep = "")
  print(x, row.names = FALSE)
}
# Community names are in capitals in the data. This changes only how they are
# written on a figure.
community_name <- function(x) {
  x <- gsub("\\b([a-z])", "\\U\\1", tolower(x), perl = TRUE)
  x <- sub(":", ": ", x, fixed = TRUE)
  sub("Reserve Area-Not A Community Plan", "Reserve area (no community plan)", x, fixed = TRUE)
}
# n, median days and share over 30 days for one set of requests
headline <- function(g) {
  data.frame(n = nrow(g), median_days = median(g$days_to_close), over_30_count = sum(g$open_over_30),
             over_30_percent = round(100 * mean(g$open_over_30), 1))
}

# ---- Figure 3: days to close by request type ------------------------------
fig03_title <- "Streetlight requests took a median of 370 days to close and 86% were open more than 30 days, compared with 5 days and 16% for potholes and 1 day and 19% for graffiti."

fig03_table <- do.call(rbind, lapply(split(d, d$repair_group), function(g) {
  q <- quantile(g$days_to_close, c(0, 0.25, 0.5, 0.75, 1), names = FALSE)
  data.frame(repair_group = as.character(g$repair_group[1]), n = nrow(g), min_days = q[1], q1_days = q[2], median_days = q[3],
             q3_days = q[4], max_days = q[5], mean_days = round(mean(g$days_to_close), 1), over_30_count = sum(g$open_over_30),
             over_30_percent = round(100 * mean(g$open_over_30), 1), still_open_count = sum(g$is_open))
}))
fig03_table <- fig03_table[order(-fig03_table$median_days), ]  # slowest type first
save_table(fig03_table, "fig03")

# Stop if the numbers typed in the title no longer match the data
in_title <- fig03_table[match(c("Streetlight", "Pothole", "Graffiti"), fig03_table$repair_group), ]
stopifnot(in_title$median_days == c(370, 5, 1),
          round(100 * in_title$over_30_count / in_title$n) == c(86, 16, 19))

# The axis is the log of days + 1, because many requests closed in 0 days and 0
# has no log. The boxes, whiskers and outliers are worked out on that scale.
d$type           <- factor(d$repair_group, levels = fig03_table$repair_group)
fig03_table$type <- factor(fig03_table$repair_group, levels = fig03_table$repair_group)
fig03_table$share  <- sprintf("%.0f%% open more\nthan 30 days\n(%s of %s)", 100 * fig03_table$over_30_count / fig03_table$n,
                              comma(fig03_table$over_30_count), comma(fig03_table$n))
open_share <- 100 * fig03_table$still_open_count / fig03_table$n
fig03_table$open   <- paste0(ifelse(open_share < 10, sprintf("%.1f", open_share), sprintf("%.0f", open_share)), "% still open (", comma(fig03_table$still_open_count), ")")
fig03_table$middle <- paste0("Median\n", fig03_table$median_days, ifelse(fig03_table$median_days == 1, " day", " days"))

fig03 <- ggplot(d, aes(type, days_to_close)) +
  geom_hline(yintercept = 30, linetype = "dashed", color = col_base[["text-secondary"]], linewidth = 0.4) +
  annotate("text", x = 0.42, y = 30, label = "30 days", hjust = 0, vjust = -0.5, size = 3.2, color = col_base[["text-secondary"]]) +
  geom_boxplot(aes(fill = repair_group), width = 0.5, color = col_base[["text"]], linewidth = 0.5,
               outlier.size = 0.8, outlier.alpha = 0.25) +
  geom_text(data = fig03_table, aes(y = median_days, label = middle), nudge_x = 0.28, hjust = 0, size = 3.2, lineheight = 0.95, color = col_base[["text"]]) +
  geom_text(data = fig03_table, aes(y = 1600, label = share), vjust = 0, size = 3.5, lineheight = 0.95, fontface = "bold", color = col_base[["text"]]) +
  geom_text(data = fig03_table, aes(y = 950, label = open), vjust = 0, size = 3.3, color = col_base[["text"]]) +
  scale_x_discrete(limits = levels(d$type)) +
  scale_fill_type(guide = "none") +
  scale_y_continuous(transform = "log1p", breaks = c(0, 1, 7, 30, 90, 365, 700), limits = c(0, 6600), expand = expansion(mult = c(0.03, 0))) +
  labs(title = wrap(fig03_title, 68), x = sub(":.*", "", label("repair_group")),
       y = wrap(paste0(label("days_to_close"), ", in days, log scale"), 44),
       caption = wrap(caption_project(nrow(d), paste(
         "The vertical axis is the log of days + 1, so requests closed in 0 days can be shown.",
         "Boxes show the middle half of requests and the line is the median; whiskers reach up to 1.5 box lengths on this scale, and points are requests beyond them.",
         "Still open means open on Dec 18, 2026; days for those", comma(sum(d$is_open)), "requests are counted to that date.")), 108)) +
  theme_report(panel.grid.major.x = element_blank(), axis.title.y = element_text(size = 10, margin = margin(r = 10)),
               axis.text.x = element_text(size = 11, face = "bold"))
save_figure(fig03, "fig03_days_to_close_by_type", width = 6.5, height = 6)

# ---- Figure 8: slowest communities for each request type ------------------
fig08_title <- "The slowest communities differ by request type: San Ysidro and La Jolla for potholes, Clairemont Mesa for graffiti, and Black Mountain Ranch for streetlights."

located <- d[!is.na(d$community), ]
groups  <- split(located, list(located$repair_group, located$community), drop = TRUE)
fig08_all <- do.call(rbind, lapply(groups, function(g) {
  data.frame(repair_group = g$repair_group[1], community = as.character(g$community[1]), headline(g))
}))
fig08_small <- fig08_all[fig08_all$n < 30, ]
# The 10 highest medians in each type among groups of 30 or more, with any ties for 10th
fig08_table <- do.call(rbind, lapply(split(fig08_all[fig08_all$n >= 30, ], ~repair_group), function(g) {
  g <- g[order(-g$median_days, -g$over_30_percent), ]
  g[g$median_days >= g$median_days[10], ]
}))
citywide <- tapply(d$days_to_close, d$repair_group, median)
fig08_table$citywide_median <- as.numeric(citywide[as.character(fig08_table$repair_group)])
save_table(fig08_table, "fig08")
top <- function(type, k) fig08_table$community[fig08_table$repair_group == type][seq_len(k)]
stopifnot(top("Pothole", 2) == c("SAN YSIDRO", "LA JOLLA"), top("Graffiti", 1) == "CLAIREMONT MESA",
          top("Streetlight", 1) == "BLACK MOUNTAIN RANCH")

fig08_table$row <- paste(fig08_table$repair_group, fig08_table$community, sep = "|")
fig08_table$row <- factor(fig08_table$row, levels = rev(fig08_table$row))
fig08_table$label_at <- fig08_table$median_days + 0.04 * ave(fig08_table$median_days, fig08_table$repair_group, FUN = max)
panel_name <- function(type) paste0(type, " (citywide median: ", citywide[type], ifelse(citywide[type] == 1, " day)", " days)"))
fig08 <- ggplot(fig08_table, aes(median_days, row)) +
  geom_vline(aes(xintercept = citywide_median), linetype = "dashed", color = col_base[["text-secondary"]], linewidth = 0.4) +
  geom_point(aes(size = n, color = repair_group)) +
  geom_text(aes(x = label_at, label = median_days), hjust = 0, size = 3, color = col_base[["text"]]) +
  facet_wrap(vars(repair_group), ncol = 1, scales = "free", labeller = as_labeller(panel_name)) +
  scale_color_type(guide = "none") +
  scale_size_area(max_size = 5.5, breaks = c(100, 1000, 4000), labels = comma, name = "Number of requests",
                  guide = guide_legend(override.aes = list(color = col_base[["text-secondary"]]))) +
  scale_x_continuous(limits = c(0, NA), expand = expansion(mult = c(0.02, 0.09))) +
  scale_y_discrete(labels = function(x) community_name(sub(".*\\|", "", x)), expand = expansion(add = 0.8)) +
  labs(title = wrap(fig08_title, 68), x = wrap(paste0(sub("Days", "Median days", label("days_to_close"), fixed = TRUE), ". Each panel has its own scale."), 54),
       y = label("community"),
       caption = wrap(caption_project(sum(fig08_table$n), paste0(
         "Dashed lines mark the citywide median for each type. Shown are the 10 communities with the highest median for each type, plus ties for 10th. Left out of the ranking: ", nrow(fig08_small),
         " community and type groups with fewer than 30 requests (", comma(sum(fig08_small$n)), " requests), and ",
         comma(sum(is.na(d$community))), " requests with no community recorded.")), 108)) +
  theme_report(legend.position = "top", legend.justification = "left", strip.text = element_text(face = "bold", size = 10, hjust = 0),
               axis.text.y = element_text(size = 9), axis.title = element_text(size = 10), legend.title = element_text(size = 10))
save_figure(fig08, "fig08_slowest_communities_by_type", width = 6.5, height = 8.6)

# ---- Figure 9: share open more than 30 days by month and type -------------
fig09_title <- "Potholes submitted in February and March were open more than 30 days 42% of the time, versus 2.1% or less from May to November; streetlights stayed above 79% all year."

fig09_table <- do.call(rbind, lapply(split(d, list(d$submit_month, d$repair_group)), function(g) {
  data.frame(repair_group = g$repair_group[1], submit_month = g$submit_month[1], headline(g))
}))
save_table(fig09_table, "fig09")
fig09_table$share <- 100 * fig09_table$over_30_count / fig09_table$n
pothole_share <- fig09_table$share[fig09_table$repair_group == "Pothole"]
stopifnot(round(pothole_share[2:3]) == 42, round(pothole_share[5:11], 1) <= 2.1,
          fig09_table$share[fig09_table$repair_group == "Streetlight"] > 79)

fig09_peaks <- fig09_table[fig09_table$repair_group == "Pothole" & fig09_table$submit_month %in% c("February", "March", "December"), ]
fig09 <- ggplot(fig09_table, aes(submit_month, share, color = repair_group, group = repair_group)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.2) +
  geom_text(data = fig09_table[fig09_table$submit_month == "December", ], aes(label = repair_group), hjust = 0, nudge_x = 0.25,
            size = 3.7, fontface = "bold", color = col_base[["text"]]) +
  geom_text(data = fig09_peaks, aes(label = sprintf("%.0f%%", share)), vjust = -0.9, size = 3.5, color = col_base[["text"]]) +
  scale_color_type(guide = "none") +
  scale_x_discrete(labels = function(x) substr(x, 1, 3), expand = expansion(add = c(0.4, 2.3))) +
  scale_y_continuous(limits = c(0, 100), breaks = seq(0, 100, 25), labels = function(x) paste0(x, "%"), expand = expansion(mult = c(0.02, 0.02))) +
  labs(title = wrap(fig09_title, 68), x = paste(label("submit_month"), "(2025)"),
       y = paste(no_code(label("open_over_30")), "(% of requests)"),
       caption = wrap(caption_project(nrow(d), paste0("Each point is one type in one month and stands for ", comma(min(fig09_table$n)), " to ",
                                                      comma(max(fig09_table$n)), " requests. Labeled pothole points: ",
                                                      paste(comma(fig09_peaks$over_30_count), "of", comma(fig09_peaks$n), "in", fig09_peaks$submit_month, collapse = ", "), ".")), 108)) +
  theme_report(panel.grid.major.x = element_blank(), axis.title.y = element_text(size = 10, margin = margin(r = 8)))
save_figure(fig09, "fig09_over_30_by_month_and_type", width = 6.5, height = 5)

# ---- Figure 11: headline numbers with and without some records ------------
fig11_title <- "Leaving out referred, duplicate and crew-logged requests raises the median from 3 to 7 days and the share open more than 30 days from 27.0% to 31.5%."

sets <- list("All requests" = rep(TRUE, nrow(d)), "Without referred" = d$was_referred == 0,
             "Without duplicates" = d$is_duplicate_report == 0, "Without crew-logged" = d$is_crew_reported == 0)
sets[["Without all three"]] <- Reduce(`&`, sets)
fig11_table <- do.call(rbind, lapply(names(sets), function(s) data.frame(requests_included = s, headline(d[sets[[s]], ]))))
save_table(fig11_table, "fig11")
stopifnot(fig11_table$median_days[c(1, 5)] == c(3, 7), fig11_table$over_30_percent[c(1, 5)] == c(27.0, 31.5))

# One row for each bar: five versions in each of two panels
fig11_panels <- c("Median days from\nsubmission to closing", "Open more than 30 days\n(% of requests)")
fig11_share  <- 100 * fig11_table$over_30_count / fig11_table$n
fig11_long   <- data.frame(
  set   = rep(paste0(fig11_table$requests_included, "\n(n = ", comma(fig11_table$n), ")"), 2),
  panel = factor(rep(fig11_panels, each = 5), levels = fig11_panels),
  value = c(fig11_table$median_days, fig11_share),
  text  = c(paste(fig11_table$median_days, "days"), sprintf("%.1f%%", fig11_share)),
  shade = rep(c("neutral-bar", "neutral-bar-light", "neutral-bar-light", "neutral-bar-light", "neutral-bar"), 2))
fig11_long$set   <- factor(fig11_long$set, levels = rev(unique(fig11_long$set)))
fig11_long$label_at <- fig11_long$value + 0.03 * ave(fig11_long$value, fig11_long$panel, FUN = max)
fig11 <- ggplot(fig11_long, aes(value, set)) +
  geom_col(aes(fill = shade), width = 0.68) +
  geom_label(aes(x = label_at, label = text), hjust = 0, size = 3.5, fontface = "bold", color = col_base[["text"]],
             fill = col_base[["background"]], linewidth = 0, label.padding = unit(1.5, "pt")) +
  facet_wrap(vars(panel), nrow = 1, scales = "free_x") +
  scale_fill_manual(values = col_base, guide = "none") +
  scale_x_continuous(breaks = function(range) if (range[2] < 20) seq(0, 8, 2) else seq(0, 40, 10), expand = expansion(mult = c(0, 0.32))) +
  labs(title = wrap(fig11_title, 68), x = NULL, y = "Requests included",
       caption = wrap(caption_project(nrow(d), paste(
         "Dark bars are the two versions compared in the title. The top row uses all requests and the rows below leave some out.",
         "Days for requests still open are counted to Dec 18, 2026.")), 108)) +
  theme_report(panel.grid.major.y = element_blank(), panel.spacing = unit(16, "pt"), strip.text = element_text(face = "bold", size = 10, hjust = 0),
               axis.title.y = element_text(size = 10, margin = margin(r = 10)))
save_figure(fig11, "fig11_headline_by_records_included", width = 6.5, height = 4.8)

# ---- Figure 12: late requests still open or closed, by community ----------
fig12_title <- "In five of the nine slowest communities, most requests open more than 30 days are still open; in the other four, most were closed late."

fig12_all <- do.call(rbind, lapply(split(located, located$community, drop = TRUE), function(g) {
  late <- g[g$open_over_30 == 1, ]
  data.frame(community = as.character(g$community[1]), headline(g), still_open_count = sum(late$is_open), closed_late_count = sum(late$is_open == 0),
             referred_count = sum(late$was_referred))
}))
# The slowest communities: 30 or more requests, and over 40% of them open more than 30 days
fig12_table <- fig12_all[fig12_all$n >= 30 & fig12_all$over_30_count / fig12_all$n > 0.4, ]
fig12_table$still_open_percent  <- round(100 * fig12_table$still_open_count / fig12_table$over_30_count, 1)
fig12_table$closed_late_percent <- round(100 * fig12_table$closed_late_count / fig12_table$over_30_count, 1)
fig12_table <- fig12_table[order(-fig12_table$still_open_percent), ]
save_table(fig12_table, "fig12")
stopifnot(nrow(fig12_table) == 9, sum(fig12_table$still_open_percent > 50) == 5, sum(fig12_table$closed_late_percent > 50) == 4)

fig12_long <- rbind(data.frame(community = fig12_table$community, is_open = 1, count = fig12_table$still_open_count),
                    data.frame(community = fig12_table$community, is_open = 0, count = fig12_table$closed_late_count))
fig12_long$status    <- status_name(fig12_long$is_open)
fig12_long$community <- factor(fig12_long$community, levels = rev(fig12_table$community))
fig12_long$share     <- 100 * fig12_long$count / fig12_table$over_30_count[match(fig12_long$community, fig12_table$community)]
# Each name carries its share over 30 days, because the bars are not in that order
fig12_names <- setNames(sprintf("%s\n%.0f%% over 30 days", community_name(fig12_table$community), 100 * fig12_table$over_30_count / fig12_table$n),
                        fig12_table$community)
fig12 <- ggplot(fig12_long, aes(share, community)) +
  geom_col(aes(fill = status), width = 0.72, color = col_base[["background"]], linewidth = 0.6) +
  geom_text(aes(group = status, label = sprintf("%s (%.0f%%)", comma(count), share)), position = position_stack(vjust = 0.5), size = 3.2, color = col_base[["text"]]) +
  geom_text(data = fig12_table, aes(x = 101.5, y = community, label = paste("n =", comma(over_30_count))), hjust = 0, size = 3.2, color = col_base[["text"]]) +
  scale_fill_status(name = NULL, guide = guide_legend(reverse = TRUE)) +
  scale_x_continuous(limits = c(0, 119), breaks = seq(0, 100, 25), labels = function(x) paste0(x, "%"), expand = c(0, 0)) +
  scale_y_discrete(labels = fig12_names) +
  labs(title = wrap(fig12_title, 60),
       subtitle = wrap("Ordered by the share still open, not by slowness. Under each name is the share of all the community's requests open more than 30 days.", 84), x = "% of the community's requests open more than 30 days", y = label("community"),
       caption = wrap(caption_project(sum(fig12_table$over_30_count), paste(
         "Only requests open more than 30 days are shown. The slowest communities are those with 30 or more requests and over 40% of them open more than 30 days.",
         "Closed includes", sum(fig12_table$referred_count), "requests with the status Referred.")), 108)) +
  theme_report(panel.grid.major.y = element_blank(), legend.position = "top", legend.box.spacing = unit(2, "pt"), plot.subtitle = element_text(size = 10, lineheight = 1.05, margin = margin(b = 4)),
               axis.text.y = element_text(size = 9, lineheight = 1), legend.justification = "left", axis.title = element_text(size = 10))
save_figure(fig12, "fig12_late_requests_still_open", width = 6.5, height = 6.4)
