# 11_figures.R
# Draws the project's finished figures. Each figure is numbered to match its
# sub-question in documentation/eda_plan.md.
#
# Reads:  data/processed/get_it_done_clean.rds
#         documentation/codebook_labels.csv (axis labels)
#         scripts/figure_style.R (look and colors)
# Writes: output/figures/fig03_days_to_close_by_type.png and .pdf
#         output/tables/fig03_summary.csv   the numbers behind Figure 3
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

# ---- Figure 3: days to close by request type ------------------------------
fig03_title <- "Streetlight requests took a median of 370 days to close and 86% were open more than 30 days, compared with 5 days and 16% for potholes and 1 day and 19% for graffiti."

fig03_table <- do.call(rbind, lapply(split(d, d$repair_group), function(g) {
  q <- quantile(g$days_to_close, c(0, 0.25, 0.5, 0.75, 1), names = FALSE)
  data.frame(repair_group = as.character(g$repair_group[1]), n = nrow(g), min_days = q[1], q1_days = q[2], median_days = q[3],
             q3_days = q[4], max_days = q[5], mean_days = round(mean(g$days_to_close), 1), over_30_count = sum(g$open_over_30),
             over_30_percent = round(100 * mean(g$open_over_30), 1), still_open_count = sum(g$is_open))
}))
fig03_table <- fig03_table[order(-fig03_table$median_days), ]  # slowest type first
write_csv(fig03_table, file.path("output", "tables", "fig03_summary.csv"))
print(fig03_table, row.names = FALSE)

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
fig03_table$middle <- paste0("Median\n", fig03_table$median_days, ifelse(fig03_table$median_days == 1, " day", " days"))

fig03 <- ggplot(d, aes(type, days_to_close)) +
  geom_hline(yintercept = 30, linetype = "dashed", color = col_base[["text-secondary"]], linewidth = 0.4) +
  annotate("text", x = 0.42, y = 30, label = "30 days", hjust = 0, vjust = -0.5, size = 3.2, color = col_base[["text-secondary"]]) +
  geom_boxplot(aes(fill = repair_group), width = 0.5, color = col_base[["text"]], linewidth = 0.5,
               outlier.size = 0.8, outlier.alpha = 0.25) +
  geom_text(data = fig03_table, aes(y = median_days, label = middle), nudge_x = 0.28, hjust = 0, size = 3.2, lineheight = 0.95, color = col_base[["text"]]) +
  geom_text(data = fig03_table, aes(y = 950, label = share), vjust = 0, size = 3.5, lineheight = 0.95, fontface = "bold", color = col_base[["text"]]) +
  scale_x_discrete(limits = levels(d$type)) +
  scale_fill_type(guide = "none") +
  scale_y_continuous(transform = "log1p", breaks = c(0, 1, 7, 30, 90, 365, 700), limits = c(0, 3800), expand = expansion(mult = c(0.03, 0))) +
  labs(title = wrap(fig03_title, 68), x = sub(":.*", "", label("repair_group")),
       y = wrap(paste0(label("days_to_close"), ", in days, log scale"), 44),
       caption = wrap(caption_project(nrow(d), paste(
         "The vertical axis is the log of days + 1, so requests closed in 0 days can be shown.",
         "Boxes show the middle half of requests and the line is the median; whiskers reach up to 1.5 box lengths on this scale, and points are requests beyond them.",
         "Days for the", comma(sum(d$is_open)), "requests still open are counted to Dec 18, 2026.")), 108)) +
  theme_project(base_size = 11) +
  theme(plot.title = element_text(size = 12, lineheight = 1.05, margin = margin(b = 8)), panel.grid.major.x = element_blank(),
        axis.title.y = element_text(size = 10, margin = margin(r = 10)),
        axis.text.x = element_text(size = 11, face = "bold"))
save_figure(fig03, "fig03_days_to_close_by_type", width = 6.5, height = 5.8)
