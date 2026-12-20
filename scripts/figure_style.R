# figure_style.R
# The look of every figure in this project: one theme, and one fixed color for
# every category. Every figure script loads it with:
#
#   source(file.path("scripts", "figure_style.R"), local = TRUE)
#
# It has no number because it makes nothing by itself. 10_palette_sample.R uses
# it to draw the sample, test the colors and write the color files.
#
# Rules for figures:
# - A category keeps its color everywhere. Use the scale_..._type(), _channel()
#   and _status() functions below, never a color typed into a figure script.
# - Color by only one of these variables in a figure. Colors were chosen to
#   differ within a variable; some pairs from different variables look alike.
# - Never use color alone: add a legend, or write the names on the figure.

library(ggplot2)

# ---- Colors ---------------------------------------------------------------
# The order here is also the order of bars and legends
col_repair_group  <- c("Pothole" = "#257de0", "Graffiti" = "#f47230", "Streetlight" = "#00b894")
col_channel_group <- c("Mobile" = "#6a4ce2", "Web" = "#f66ba3", "Phone" = "#008a17",
                       "Crew/Self Generated" = "#f2a600", "Other" = "#5a5a5a")
col_status        <- c("Closed" = "#b3b3b3", "Still open on Dec 18, 2026" = "#ec4647")  # Closed includes referred requests
col_diverging     <- c("negative" = "#1757ac", "zero" = "#efefef", "positive" = "#b3261e")
col_base          <- c("text" = "#191919", "text-secondary" = "#666666", "gridline" = "#e6e6e6", "background" = "#ffffff",
                       "neutral-bar" = "#4d4d4d", "neutral-bar-light" = "#cfcfcf")  # for bars that are not colored by a category

# Turns is_open (0 or 1) into the two status names
status_name <- function(is_open) factor(names(col_status)[is_open + 1], levels = names(col_status))

# ---- Color scales ---------------------------------------------------------
fixed_scale <- function(scale, colors, ...) scale(values = colors, limits = names(colors), drop = FALSE, ...)
scale_fill_type     <- function(...) fixed_scale(scale_fill_manual, col_repair_group, ...)
scale_color_type    <- function(...) fixed_scale(scale_color_manual, col_repair_group, ...)
scale_fill_channel  <- function(...) fixed_scale(scale_fill_manual, col_channel_group, ...)
scale_color_channel <- function(...) fixed_scale(scale_color_manual, col_channel_group, ...)
scale_fill_status   <- function(...) fixed_scale(scale_fill_manual, col_status, ...)
scale_color_status  <- function(...) fixed_scale(scale_color_manual, col_status, ...)
# For correlations: blue below zero, light gray at zero, red above
scale_fill_correlation <- function(...) {
  scale_fill_gradient2(low = col_diverging[["negative"]], mid = col_diverging[["zero"]], high = col_diverging[["positive"]],
                       midpoint = 0, limits = c(-1, 1), breaks = c(-1, -0.5, 0, 0.5, 1), name = "Correlation", ...)
}

# ---- Theme ----------------------------------------------------------------
# White background, light gridlines, and text that can be read on a slide
theme_project <- function(base_size = 16) {
  white <- element_rect(fill = col_base[["background"]], color = NA)
  theme_minimal(base_size = base_size) +
    theme(plot.background = white, panel.background = white,
          panel.grid.major = element_line(color = col_base[["gridline"]], linewidth = 0.5), panel.grid.minor = element_blank(),
          text = element_text(color = col_base[["text"]]), axis.text = element_text(color = col_base[["text"]], size = rel(0.9)),
          strip.text = element_text(color = col_base[["text"]], face = "bold", size = rel(1), hjust = 0),
          plot.title = element_text(face = "bold", size = rel(1.3), hjust = 0), plot.title.position = "plot",
          plot.subtitle = element_text(color = col_base[["text-secondary"]], margin = margin(b = 10)),
          plot.caption = element_text(color = col_base[["text-secondary"]], size = rel(0.7), hjust = 0, margin = margin(t = 10)),
          plot.caption.position = "plot", plot.margin = margin(14, 16, 12, 14))
}

# The source line under every figure. n is the number of requests shown.
caption_project <- function(n, note = NULL) {
  paste(c(paste0("Source: City of San Diego, Get It Done (data.sandiego.gov), 2025 requests. n = ",
                 format(n, big.mark = ",", trim = TRUE), " requests."), note), collapse = " ")
}

# ---- Saving ---------------------------------------------------------------
# Saves a PNG (for slides) and a PDF (for LaTeX) in output/figures. Sizes are in
# inches. The PDF's time stamp is fixed, so an unchanged figure gives an
# unchanged file.
save_figure <- function(plot, name, width = 10, height = 6) {
  path <- file.path("output", "figures", paste0(name, c(".png", ".pdf")))
  ggsave(path[1], plot, width = width, height = height, dpi = 300, bg = "white")
  ggsave(path[2], plot, width = width, height = height, device = grDevices::pdf, bg = "white")
  raw  <- readBin(path[2], "raw", file.size(path[2]))
  text <- rawToChar(replace(raw, raw == as.raw(0) | raw > as.raw(127), as.raw(63)))
  for (at in gregexpr("(CreationDate|ModDate) \\(D:[0-9]{14}", text)[[1]]) if (at > 0) {
    digits <- at + regexpr("D:", substr(text, at, at + 30))[1] + 1
    raw[digits + 0:13] <- charToRaw("20260101000000")
  }
  writeBin(raw, path[2])
  message("Saved ", path[1], " and ", path[2])
  invisible(path)
}
