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

# Drives beyond the whiskers are drawn as small, light dots, spread up and down
# at random so they do not pile up into one dark line (the seed keeps them fixed).
s5$row <- 4 - as.numeric(s5$group)   # takeaway on top
fences <- s5[match(drives$group, s5$group), ]
beyond <- drives[drives$yards_to_end_zone < fences$whisker_low | drives$yards_to_end_zone > fences$whisker_high, ]
stopifnot(nrow(beyond) == sum(s5$dots))
kick_punt <- sum(drives$start_type == "other" & drives$start_detail %in% c("KICKOFF", "PUNT"))
n_other <- s5$drives[s5$group == "Other"]
cat(sprintf("Other drives after a kickoff or punt: %s of %s\n", comma(kick_punt), comma(n_other)))

fig5 <- ggplot(drives, aes(yards_to_end_zone, group, fill = group)) +
  geom_point(data = beyond, position = position_jitter(width = 0, height = 0.16, seed = 314),
             shape = 16, size = 0.45, alpha = 0.2, color = group_colors[["Other"]], show.legend = FALSE) +
  geom_boxplot(width = 0.5, color = ink[["text"]], linewidth = 0.5, staplewidth = 0.4,
               median.color = "white", median.linewidth = 1.1, outliers = FALSE) +
  geom_text(data = s5, aes(x = median, y = row + 0.38, label = paste("Median", median)),
            size = 3.9, color = ink[["text"]]) +
  annotate("segment", x = 12, xend = 1, y = 3.72, yend = 3.72, color = ink[["muted"]],
           arrow = arrow(length = unit(0.08, "inches"), type = "closed")) +
  annotate("text", x = 13.5, y = 3.72, label = "Closer to scoring", hjust = 0, size = 3.7, color = ink[["muted"]]) +
  scale_fill_group(guide = "none") +
  scale_y_discrete(limits = rev(levels(drives$group)), expand = expansion(add = c(0.45, 0.85)),
                   labels = setNames(sprintf("%s\n(%s drives)", s5$group, comma(s5$drives)), s5$group)) +
  scale_x_continuous(limits = c(0, 100), breaks = seq(0, 100, 20), expand = expansion(add = 1)) +
  labs(title = wrap(paste("Drives after a takeaway typically start 50 yards from the end zone,",
                          "compared with 62 after a turnover on downs and 75 for other drives"), 52),
       x = lab("yards_to_end_zone"), y = wrap(lab("start_type"), 24),
       caption = paste0(wrap(sprintf(paste(
         "\"Typically\" means the median, the white line in each box. The box holds the middle half of the",
         "drives. Whiskers reach the farthest drive within 1.5 box lengths of the box; dots are drives beyond",
         "that, spread up and down so they can be seen. Other drives mostly follow a kickoff or punt (%s of %s)."),
         comma(kick_punt), comma(n_other)), 92), "\n", source_note(nrow(drives)))) +
  theme_project() + theme(panel.grid.major.y = element_blank())
save_figure(fig5, "fig05_start_position", 5)
