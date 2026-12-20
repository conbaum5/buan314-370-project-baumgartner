# 10_palette_sample.R
# Tests the project's colors, draws a sample of every category in its color, and
# writes the colors to files the HTML report can use.
#
# Reads:  scripts/figure_style.R (the colors are defined only there)
# Writes: output/figures/palette_sample.png and .pdf
#         output/tables/palette_check.csv   distance between every pair of colors
#         output/figures/palette.json       the colors, by category name
#         docs/palette.css                  the same colors for the HTML report
#
# How the colors are tested: each color is converted to how it looks with the
# three forms of color-vision deficiency, using the published method of Machado,
# Oliveira and Fernandes (2009) at full strength. The distance between every two
# categories of the same variable is then measured in the OKLab color space
# (times 100), where equal distances look about equally different. The script
# stops if a pair is closer than 15 in normal vision or 8 in any deficiency.
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

library(readr)
source(file.path("scripts", "figure_style.R"), local = TRUE)

# ---- Color-vision simulation ----------------------------------------------
visions <- list(
  "Normal vision"              = diag(3),
  "Red-blind (protanopia)"     = rbind(c(0.152286, 1.052583, -0.204868), c(0.114503, 0.786281, 0.099216), c(-0.003882, -0.048116, 1.051998)),
  "Green-blind (deuteranopia)" = rbind(c(0.367322, 0.860646, -0.227968), c(0.280085, 0.672501, 0.047413), c(-0.011820, 0.042940, 0.968881)),
  "Blue-blind (tritanopia)"    = rbind(c(1.255528, -0.076749, -0.178779), c(-0.078411, 0.930809, 0.147602), c(0.004733, 0.691367, 0.303900)))
to_linear <- function(hex) {
  x <- t(col2rgb(hex)) / 255
  ifelse(x <= 0.04045, x / 12.92, ((x + 0.055) / 1.055)^2.4)
}
see <- function(hex, vision) pmin(pmax(to_linear(hex) %*% t(visions[[vision]]), 0), 1)  # one row per color
simulate <- function(hex, vision) {
  x <- see(hex, vision)
  rgb(ifelse(x <= 0.0031308, x * 12.92, 1.055 * x^(1 / 2.4) - 0.055))
}
oklab <- function(linear) {
  cones <- linear %*% t(rbind(c(0.4122214708, 0.5363325363, 0.0514459929), c(0.2119034982, 0.6806995451, 0.1073969566), c(0.0883024619, 0.2817188376, 0.6299787005)))
  cones^(1 / 3) %*% t(rbind(c(0.2104542553, 0.7936177850, -0.0040720468), c(1.9779984951, -2.4285922050, 0.4505937099), c(0.0259040371, 0.7827717662, -0.8086757660)))
}

# ---- Test every pair within a variable ------------------------------------
sets <- list("Request type" = col_repair_group, "Report channel" = col_channel_group, "Request status" = col_status)
check <- do.call(rbind, lapply(names(sets), function(s) {
  colors <- sets[[s]]
  pair <- combn(length(colors), 2)
  gaps <- sapply(names(visions), function(v) {
    p <- oklab(see(colors, v))
    sqrt(rowSums((p[pair[1, ], , drop = FALSE] - p[pair[2, ], , drop = FALSE])^2)) * 100
  })
  gaps <- matrix(gaps, ncol = length(visions), dimnames = list(NULL, names(visions)))
  data.frame(Variable = s, `Category 1` = names(colors)[pair[1, ]], `Category 2` = names(colors)[pair[2, ]], round(gaps, 1), check.names = FALSE)
}))
smallest <- pmin(check[[5]], check[[6]], check[[7]])
check$Result <- ifelse(check[["Normal vision"]] >= 15 & smallest >= 8, "Pass", "FAIL")
write_csv(check, file.path("output", "tables", "palette_check.csv"))
if (any(check$Result != "Pass")) {
  stop("These colors are too close: ", paste(check[["Category 1"]], "and", check[["Category 2"]])[check$Result != "Pass"])
}
message("Palette check: ", nrow(check), " pairs, all pass. Smallest distance: ",
        paste(names(visions), vapply(names(visions), function(v) min(check[[v]]), 0), collapse = "; "))

# ---- Files for the HTML report --------------------------------------------
slug <- function(x) gsub("(^-|-$)", "", gsub("[^a-z0-9]+", "-", tolower(x)))
groups <- list(type = col_repair_group, channel = col_channel_group, status = col_status, correlation = col_diverging, base = col_base)
json <- vapply(names(groups), function(g) {
  paste0("  \"", g, "\": {\n", paste0("    \"", names(groups[[g]]), "\": \"", groups[[g]], "\"", collapse = ",\n"), "\n  }")
}, "")
writeLines(c("{", paste(json, collapse = ",\n"), "}"), file.path("output", "figures", "palette.json"))
css <- unlist(lapply(names(groups), function(g) paste0("  --", g, "-", slug(names(groups[[g]])), ": ", groups[[g]], ";")))
writeLines(c("/* Written by scripts/10_palette_sample.R from scripts/figure_style.R. Do not edit by hand. */",
             ":root {", css, "}"), file.path("docs", "palette.css"))

# ---- Sample figure --------------------------------------------------------
# Each row is a category and each column is a way of seeing its color
panels <- c(names(sets), "Correlation scale")
swatch <- do.call(rbind, lapply(names(sets), function(s) do.call(rbind, lapply(seq_along(visions), function(v) {
  data.frame(panel = s, row = paste0(names(sets[[s]]), "  ", sets[[s]]), x = v, width = 0.94, fill = simulate(sets[[s]], names(visions)[v]))
}))))
steps  <- seq(-1, 1, length.out = 41)
shade  <- scales::div_gradient_pal(col_diverging[["negative"]], col_diverging[["zero"]], col_diverging[["positive"]])((steps + 1) / 2)
ramp   <- do.call(rbind, lapply(seq_along(visions), function(v) {
  data.frame(panel = "Correlation scale", row = "-1 to 1, gray at 0", x = v + steps * 0.47 * 40 / 41, width = 0.96 / 41, fill = simulate(shade, names(visions)[v]))
}))
cells  <- rbind(swatch, ramp)
cells$panel <- factor(cells$panel, levels = panels)
cells$row   <- factor(cells$row, levels = rev(unique(cells$row)))
sample <- ggplot(cells, aes(x, row, fill = fill, width = width)) +
  geom_tile(height = 0.82) +
  scale_fill_identity() +
  scale_x_continuous(breaks = seq_along(visions), labels = sub(" (", "\n(", names(visions), fixed = TRUE), position = "top", expand = c(0.01, 0)) +
  facet_grid(rows = vars(panel), scales = "free_y", space = "free_y", switch = "y") +
  labs(title = "Project colors, and how they look with color-vision deficiency", x = NULL, y = NULL,
       caption = "Simulated with the method of Machado, Oliveira and Fernandes (2009) at full strength.") +
  theme_project() +
  theme(panel.grid.major = element_blank(), strip.placement = "outside", strip.text.y.left = element_text(angle = 0, hjust = 0, vjust = 1),
        panel.spacing = unit(0.9, "lines"))
save_figure(sample, "palette_sample", width = 14, height = 8.5)
message("Saved output/figures/palette.json, docs/palette.css and output/tables/palette_check.csv")
