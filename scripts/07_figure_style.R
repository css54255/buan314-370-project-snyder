# 07_figure_style.R
# Defines the one style and the fixed colors used by every figure (Prompt 7.1).
#
# Run on its own, it also saves:
#   output/figure_colors.json         the same colors, for the HTML report
#   output/figures/style_sample.png   every category in its color
# and prints the check for color-vision deficiency.
#
# Later figure scripts load only the definitions, with these two lines:
#   style_only <- TRUE
#   source("scripts/07_figure_style.R")
#
# It reads data/processed/drives.csv for the sample and never changes it.
# Usage (project folder as working directory): Rscript scripts/07_figure_style.R
# Packages used (already installed): ggplot2, jsonlite, colorspace, farver, scales, ragg.

library(ggplot2)

# ---- Colors -----------------------------------------------------------------
# start_type is the only variable that figures color by. Order is fixed too.
group_labels <- c(takeaway = "Takeaway", turnover_on_downs = "Turnover on downs", other = "Other")
group_colors <- c("Takeaway" = "#0F5299", "Turnover on downs" = "#DB7900", "Other" = "#737980")

# Correlation heat map only: negative, zero, positive
correlation_colors <- c(negative = "#C51B7D", zero = "#F4F4F4", positive = "#4D9221")

ink <- c(text = "#222222", muted = "#555555", grid = "#E3E3E3", background = "#FFFFFF")

# ---- Style ------------------------------------------------------------------
# Sizes are in points at the report width of 6.5 inches.
theme_project <- function(base_size = 12) {
  theme_minimal(base_size = base_size) +
    theme(text = element_text(color = ink[["text"]]),
          axis.text = element_text(color = ink[["text"]], size = base_size - 1),
          plot.title = element_text(face = "bold", size = base_size + 2, margin = margin(b = 6)),
          plot.subtitle = element_text(margin = margin(b = 8)),
          plot.caption = element_text(color = ink[["muted"]], size = base_size - 2.5, hjust = 0, margin = margin(t = 8)),
          plot.title.position = "plot", plot.caption.position = "plot",
          panel.grid.major = element_line(color = ink[["grid"]], linewidth = 0.4),
          panel.grid.minor = element_blank(),
          strip.text = element_text(face = "bold", size = base_size),
          legend.position = "top", legend.justification = "left",
          legend.text = element_text(size = base_size - 1),
          plot.background = element_rect(fill = ink[["background"]], color = NA),
          plot.margin = margin(10, 14, 10, 10))
}

# Turns start_type codes into labels, in the fixed order
as_group <- function(start_type) {
  stopifnot(start_type %in% names(group_labels))
  factor(group_labels[start_type], levels = group_labels)
}
scale_color_group <- function(...) scale_color_manual(values = group_colors, name = NULL, ...)
scale_fill_group <- function(...) scale_fill_manual(values = group_colors, name = NULL, ...)
scale_fill_correlation <- function(...) {
  scale_fill_gradient2(low = correlation_colors[["negative"]], mid = correlation_colors[["zero"]],
                       high = correlation_colors[["positive"]], midpoint = 0, limits = c(-1, 1),
                       breaks = c(-1, -0.5, 0, 0.5, 1), name = "Correlation", ...)
}

# ---- Everything below is skipped when another script loads this one ---------
# ---- Saving a figure ----------------------------------------------------------
# Draws the figure into a temporary file, then copies it into place. On this
# computer the project folder is synced by OneDrive, and twice during a full
# run (2026-12-17) a PDF could not be opened for writing for a moment. Copying,
# with up to 10 tries a second apart, gets past that; every retry is reported,
# and the script stops if the file still cannot be written. The figure itself
# is the same as when ggsave() writes it directly.
save_safely <- function(filename, plot, ...) {
  tmp <- tempfile(fileext = paste0(".", tools::file_ext(filename)))
  on.exit(unlink(tmp))
  ggsave(tmp, plot, ...)
  for (attempt in 1:10) {
    if (file.copy(tmp, filename, overwrite = TRUE) &&
        identical(unname(tools::md5sum(tmp)), unname(tools::md5sum(filename)))) {
      if (attempt > 1) cat(sprintf("Note: %s was busy; written on try %d.\n", filename, attempt))
      return(invisible(filename))
    }
    Sys.sleep(1)
  }
  stop("Could not write ", filename, " after 10 tries. Is it open in another program?")
}

if (!exists("style_only") || !isTRUE(style_only)) {

  # Color file for the HTML report
  jsonlite::write_json(list(start_type = lapply(names(group_labels), function(g)
                              list(value = g, label = group_labels[[g]], color = group_colors[[group_labels[[g]]]])),
                            correlation = as.list(correlation_colors), ink = as.list(ink)),
                       "output/figure_colors.json", auto_unbox = TRUE, pretty = TRUE)

  # Check for color-vision deficiency. Each color is converted to how it looks
  # with each deficiency (Machado et al. 2009 model, full severity), then the
  # distance between every two colors is measured in OKLab x 100.
  # Rule used: at least 15 in normal vision and at least 8 in each simulation.
  oklab <- function(hex) farver::convert_colour(t(grDevices::col2rgb(hex)), "rgb", "oklab")
  distance <- function(a, b) {
    a <- oklab(a); b <- oklab(b)
    100 * sqrt(outer(a[, 1], b[, 1], "-")^2 + outer(a[, 2], b[, 2], "-")^2 + outer(a[, 3], b[, 3], "-")^2)
  }
  stopifnot(abs(distance("#FFFFFF", "#000000") - 100) < 0.5)  # black to white must be 100
  vision <- list("Normal vision" = identity, "Red-blind (protanopia)" = colorspace::protan,
                 "Green-blind (deuteranopia)" = colorspace::deutan, "Blue-blind (tritanopia)" = colorspace::tritan,
                 "Printed in gray" = colorspace::desaturate)
  ramp <- scales::gradient_n_pal(correlation_colors)(seq(0, 1, length.out = 201))
  result <- do.call(rbind, lapply(names(vision), function(v) {
    f <- vision[[v]]; g <- f(unname(group_colors)); m <- distance(g, g)
    data.frame(Vision = v, "Takeaway-Downs" = m[1, 2], "Takeaway-Other" = m[1, 3], "Downs-Other" = m[2, 3],
               "Heat map ends" = distance(f(correlation_colors[["negative"]]), f(correlation_colors[["positive"]]))[1],
               "Heat map-nearest group" = min(distance(g, f(ramp))), check.names = FALSE)
  }))
  cat("Distance between colors (0 = identical, 100 = black to white)\n")
  result[-1] <- round(result[-1], 1)
  print(result, row.names = FALSE)
  cat("\nContrast with white (3 or more is the usual minimum for marks):\n")
  contrast <- setNames(colorspace::contrast_ratio(group_colors, "white"), names(group_colors))
  print(round(contrast, 2))
  stopifnot(result[1, 2:5] >= 15, result[2:4, 2:5] >= 8, contrast >= 3)

  # Sample figure: real averages, so the counts can be checked against table 03a
  drives <- read.csv("data/processed/drives.csv", stringsAsFactors = FALSE)
  drives$group <- as_group(drives$start_type)
  s <- aggregate(points ~ group, drives, mean)
  s$n <- as.vector(table(drives$group)[as.character(s$group)])
  cat("\nNumbers in the sample figure:\n"); print(s, row.names = FALSE)
  bars <- ggplot(s, aes(group, points, fill = group)) +
    geom_col(width = 0.6) +
    geom_text(aes(label = sprintf("%.2f\n(%s drives)", points, format(n, big.mark = ",", trim = TRUE))),
              vjust = -0.25, size = 3.9, lineheight = 0.95, color = ink[["text"]]) +
    scale_fill_group() +
    scale_y_continuous(limits = c(0, 3.8), expand = c(0, 0)) +
    labs(title = "Style sample: each start group in its fixed color", x = "How the drive started",
         y = "Mean points per drive") +
    theme_project() + theme(panel.grid.major.x = element_blank())
  strip <- ggplot(data.frame(value = seq(-1, 1, by = 0.1)), aes(value, 1, fill = value)) +
    geom_tile(width = 0.1) + scale_fill_correlation(guide = "none") +
    scale_x_continuous(breaks = seq(-1, 1, 0.5), expand = c(0, 0)) +
    labs(title = "Color scale kept for the correlation heat map", x = "Correlation", y = NULL,
         caption = sprintf("Source: nflverse play-by-play, 2021-2025 regular seasons. %s drives.",
                           format(nrow(drives), big.mark = ","))) +
    theme_project() + theme(axis.text.y = element_blank(), panel.grid = element_blank(),
                            plot.title = element_text(size = 12))
  ragg::agg_png("output/figures/style_sample.png", width = 6.5, height = 6, units = "in", res = 300)
  grid::grid.newpage()
  print(bars, vp = grid::viewport(y = 1, height = 0.73, just = "top"))
  print(strip, vp = grid::viewport(y = 0, height = 0.27, just = "bottom"))
  invisible(dev.off())
  cat("\nSaved output/figure_colors.json and output/figures/style_sample.png\n")
}
