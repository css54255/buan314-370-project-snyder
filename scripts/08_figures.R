# 08_figures.R
# Makes the report figures (Prompt 7.2) and saves each one in output/figures as
# PNG and PDF, 6.5 inches wide. File numbers match the sub-questions in
# documentation/eda_plan.md: fig05 answers sub-question 5.
#
# It reads data/processed/drives.csv and never changes it. Axis labels come from
# documentation/codebook.md; the style and colors from scripts/07_figure_style.R.
# Each figure's numbers are checked against the tables made by 06_explore.R, and
# the script stops if they differ.
#
# Usage (project folder as working directory): Rscript scripts/08_figures.R
# Packages used (already installed): ggplot2, ragg.

style_only <- TRUE
source("scripts/07_figure_style.R")

# ---- Shared pieces ----------------------------------------------------------
drives <- read.csv("data/processed/drives.csv", stringsAsFactors = FALSE)
drives$group <- as_group(drives$start_type)

cb <- readLines("documentation/codebook.md", warn = FALSE, encoding = "UTF-8")
cb <- strsplit(cb[grepl("^\\| `", cb)], " | ", fixed = TRUE)
labels <- setNames(trimws(vapply(cb, `[`, "", 2)), gsub("[|` ]", "", vapply(cb, `[`, "", 1)))
lab <- function(v) {
  if (is.na(labels[v])) stop("No codebook label for ", v)
  unname(labels[v])
}
comma <- function(x) format(x, big.mark = ",", trim = TRUE)
wrap <- function(s, width) paste(strwrap(s, width), collapse = "\n")
source_note <- function(n) sprintf("Source: nflverse play-by-play, 2021-2025 regular seasons. %s drives.", comma(n))
save_figure <- function(plot, name, height) {
  ggsave(file.path("output/figures", paste0(name, ".png")), plot, width = 6.5, height = height,
         dpi = 300, device = ragg::agg_png)
  ggsave(file.path("output/figures", paste0(name, ".pdf")), plot, width = 6.5, height = height,
         device = cairo_pdf)
  cat("Saved output/figures/", name, ".png and .pdf\n", sep = "")
}

# ---- Figure 5: starting position by start group (box plots) -----------------
s5 <- do.call(rbind, lapply(levels(drives$group), function(g) {
  y <- drives$yards_to_end_zone[drives$group == g]
  q <- unname(quantile(y, c(0.25, 0.75)))
  inside <- y[y >= q[1] - 1.5 * diff(q) & y <= q[2] + 1.5 * diff(q)]
  data.frame(group = g, drives = length(y), median = median(y), q1 = q[1], q3 = q[2],
             whisker_low = min(inside), whisker_high = max(inside), dots = length(y) - length(inside))
}))
s5$group <- factor(s5$group, levels = levels(drives$group))
cat("\nNumbers behind figure 5 (yards to the end zone):\n"); print(s5, row.names = FALSE)

t5 <- read.csv("output/tables/05a_start_position_by_start.csv", check.names = FALSE)
t5 <- t5[match(s5$group, t5[[1]]), ]
stopifnot(s5$drives == t5$Drives, s5$median == t5$Median,
          s5$q1 == t5[["First quartile"]], s5$q3 == t5[["Third quartile"]],
          s5$median == c(50, 62, 75))   # the numbers typed in the title
cat("Medians, quartiles and counts match table 05a.\n")

fig5 <- ggplot(drives, aes(group, yards_to_end_zone, fill = group)) +
  geom_boxplot(width = 0.5, color = ink[["text"]], linewidth = 0.5, staplewidth = 0.4,
               median.color = "white", median.linewidth = 1.1,
               outlier.size = 0.7, outlier.alpha = 0.25) +
  geom_label(data = s5, aes(x = as.numeric(group) + 0.265, y = median, label = paste("Median", median)),
            hjust = 0, size = 3.9, color = ink[["text"]], fill = "white",
             border.color = NA, label.padding = unit(0.1, "lines")) +
  scale_fill_group(guide = "none") +
  scale_x_discrete(labels = setNames(sprintf("%s\n(%s drives)", s5$group, comma(s5$drives)), s5$group),
                   expand = expansion(add = c(0.45, 0.75))) +
  scale_y_continuous(limits = c(0, 100), breaks = seq(0, 100, 20), expand = expansion(add = 1)) +
  labs(title = wrap(paste("Drives after a takeaway typically start 50 yards from the end zone,",
                          "compared with 62 after a turnover on downs and 75 for other drives"), 52),
       x = lab("start_type"), y = wrap(lab("yards_to_end_zone"), 34),
       caption = paste0(wrap(paste("\"Typically\" means the median, the white line in each box. The box holds the middle half",
                                   "of the drives. Whiskers reach the farthest drive within 1.5 box lengths of the box;",
                                   "dots are drives beyond that."), 92),
                        "\n", source_note(nrow(drives)))) +
  theme_project() + theme(panel.grid.major.x = element_blank())
save_figure(fig5, "fig05_start_position", 5)
