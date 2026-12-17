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
  save_safely(file.path("output/figures", paste0(name, ".png")), plot, width = 6.5, height = height,
         dpi = 300, device = ragg::agg_png)
  save_safely(file.path("output/figures", paste0(name, ".pdf")), plot, width = 6.5, height = height,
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

# ---- Figure 6: points by starting position (scatter plot) -------------------
s6 <- aggregate(points ~ yards_to_end_zone, drives, mean)
s6$drives <- as.vector(table(drives$yards_to_end_zone)[as.character(s6$yards_to_end_zone)])
s6$few <- s6$drives < 30
# Trend line: local regression (loess) through the means, each weighted by its drives
s6$trend <- fitted(loess(points ~ yards_to_end_zone, data = s6, weights = drives, span = 0.75))

b6 <- aggregate(points ~ field_band, drives, function(x) c(drives = length(x), mean = mean(x)))
b6 <- data.frame(band = b6$field_band, b6$points)
cat("\nNumbers behind the title of figure 6 (mean points by band):\n"); print(b6, row.names = FALSE)
cat("\nNumbers behind the dots of figure 6:\n"); print(s6, row.names = FALSE, digits = 4)

t6b <- read.csv("output/tables/06b_points_by_band.csv", check.names = FALSE)
t6c <- read.csv("output/tables/06c_points_by_yard_line.csv", check.names = FALSE)
t6b <- t6b[match(b6$band, t6b[[1]]), ]
stopifnot(b6$drives == t6b$Drives, abs(b6$mean - t6b[["Mean points"]]) < 0.00051,
          nrow(s6) == nrow(t6c), s6$yards_to_end_zone == t6c[[1]], s6$drives == t6c$Drives,
          abs(s6$points - t6c[["Mean points"]]) < 0.00051, sum(s6$drives) == nrow(drives),
          sprintf("%.2f", b6$mean[match(c("1 to 10", "91 to 99"), b6$band)]) == c("5.60", "1.34"))
cat("Means and counts match tables 06b and 06c.\n")
cat(sprintf("Yard lines with fewer than 30 drives: %d of %d\n", sum(s6$few), nrow(s6)))

# The two band averages named in the title, drawn across the yards they cover
marks <- b6[match(c("1 to 10", "91 to 99"), b6$band), ]
marks$x <- c(1, 91); marks$xend <- c(10, 99)
marks$text <- sprintf("Average %.2f%s(%s drives)", marks$mean, c("\n", " "), comma(marks$drives))
marks$tx <- c(17, 99); marks$ty <- c(6.65, 0.5); marks$hj <- c(0, 1)

# Near-black dots, so they are not mistaken for the gray "other" group. Larger
# dots are drawn first and each has a white outline, so none hides its neighbors.
dots <- s6[!s6$few, ]
dots <- dots[order(-dots$drives), ]
fig6 <- ggplot(s6, aes(yards_to_end_zone, points)) +   # lines first, so they never cover a dot
  geom_line(aes(y = trend), color = ink[["muted"]], linewidth = 0.6) +
  geom_segment(data = marks, aes(x = x - 0.5, xend = xend + 0.5, y = mean, yend = mean),
               color = ink[["text"]], linewidth = 1.3) +
  geom_point(data = dots, aes(size = drives), shape = 21, fill = "#3A3A3A", color = "white", stroke = 0.5) +
  geom_point(data = s6[s6$few, ], shape = 21, size = 1.2, stroke = 0.5, fill = "white", color = "#7A7A7A") +
  geom_text(data = marks, aes(x = tx, y = ty, label = text, hjust = hj), size = 3.7, lineheight = 0.95,
            color = ink[["text"]]) +
  annotate("segment", x = 16.3, xend = 10.6, y = 6.5, yend = 5.75, color = ink[["muted"]], linewidth = 0.35) +
  annotate("segment", x = 12, xend = 1, y = 7.6, yend = 7.6, color = ink[["muted"]],
           arrow = arrow(length = unit(0.08, "inches"), type = "closed")) +
  annotate("text", x = 13.5, y = 7.6, label = "Closer to scoring", hjust = 0, size = 3.7, color = ink[["muted"]]) +
  scale_size_area(max_size = 9, breaks = c(100, 1000, 5000), labels = comma, name = "Number of drives",
                  guide = guide_legend(override.aes = list(color = "white"))) +
  scale_x_continuous(limits = c(0, 100), breaks = seq(0, 100, 20), expand = expansion(add = 1)) +
  scale_y_continuous(limits = c(0, 8), breaks = seq(0, 8, 2), expand = expansion(add = c(0, 0.1))) +
  labs(title = wrap(paste("Drives starting in the 10-yard band closest to the end zone average 5.60 points,",
                          "compared with 1.34 points for drives starting 91 or more yards away"), 62),
       x = lab("yards_to_end_zone"), y = wrap(sub("^Points", "Mean points", lab("points")), 30),
       caption = paste0(wrap(sprintf(paste(
         "Each dot is the mean for one starting yard line. Open dots, all drawn at one size, have fewer than 30 drives",
         "(%d of %d). The thin line is a smoothed average of the dots (loess), where yard lines with more drives count more."),
         sum(s6$few), nrow(s6)), 92), "\n", source_note(nrow(drives)))) +
  theme_project() +
  theme(panel.grid.major.x = element_blank(), legend.position = "inside", legend.position.inside = c(0.99, 0.98),
        legend.justification = c(1, 1), legend.direction = "horizontal", legend.title.position = "top",
        legend.background = element_blank(), legend.margin = margin(0, 0, 0, 0), legend.key.spacing.x = unit(4, "pt"))
save_figure(fig6, "fig06_points_by_position", 5)

# ---- Figure 9: overall gap and same-band gap (dumbbell chart) ---------------
# Same-band gap: takeaway mean minus the other group's mean inside each 10-yard
# band, averaged across bands, each band weighted by its takeaway drives.
ta <- drives[drives$start_type == "takeaway", ]
s9 <- do.call(rbind, lapply(c("turnover_on_downs", "other"), function(g) {
  comp <- drives[drives$start_type == g, ]
  w <- tapply(ta$points, ta$field_band, length)
  by_band <- tapply(ta$points, ta$field_band, mean) - tapply(comp$points, comp$field_band, mean)[names(w)]
  stopifnot(!anyNA(by_band))   # every band can be compared
  data.frame(group = group_labels[[g]], takeaway_drives = nrow(ta), comparison_drives = nrow(comp),
             takeaway_mean = mean(ta$points), comparison_mean = mean(comp$points),
             overall_gap = mean(ta$points) - mean(comp$points), same_band_gap = sum(w * by_band) / sum(w))
}))
s9$group <- factor(s9$group, levels = levels(drives$group))
cat("\nNumbers behind figure 9 (gap in mean points, takeaway minus the other group):\n")
print(s9, row.names = FALSE, digits = 4)
t9 <- read.csv("output/tables/09_overall_and_same_band_gap.csv", check.names = FALSE)
t9 <- t9[t9$Outcome == lab("points"), ]
t9 <- t9[match(s9$group, t9[["Takeaway compared with"]]), ]
stopifnot(abs(s9$overall_gap - t9[["Overall gap"]]) < 0.00051, abs(s9$same_band_gap - t9[["Same-band gap"]]) < 0.00051,
          s9$comparison_drives == t9[["Comparison drives"]], s9$takeaway_drives == t9[["Takeaway drives"]],
          sprintf("%.2f", c(s9$overall_gap, s9$same_band_gap)) == c("0.94", "0.99", "0.47", "-0.10"))
cat("Gaps and counts match table 09.\n")

s9$row <- c(2, 1)
gap_label <- function(...) geom_label(..., fill = "white", border.color = NA, label.padding = unit(0.08, "lines"),
                                      color = ink[["text"]])
tip <- arrow(length = unit(0.08, "inches"), type = "closed")
fig9 <- ggplot(s9, aes(y = row, color = group)) +
  annotate("segment", x = 0, xend = 0, y = 0.5, yend = 3.02, color = ink[["text"]], linewidth = 0.6) +
  gap_label(data = s9[1, ], aes(x = 0, y = 3.13, label = "No difference"), size = 3.7, fontface = "bold") +
  annotate("segment", x = c(0.03, -0.03), xend = c(0.1, -0.1), y = 2.75, yend = 2.75, color = ink[["muted"]], arrow = tip) +
  gap_label(data = s9[1, ], aes(x = 0.12, y = 2.75, label = "Takeaway averages more"), hjust = 0, size = 3.7) +
  gap_label(data = s9[1, ], aes(x = -0.12, y = 2.75, label = "Comparison group\naverages more"), hjust = 1, size = 3.7,
            lineheight = 0.9) +
  gap_label(aes(x = overall_gap, y = row + 0.27, label = sprintf("%.2f", overall_gap)), size = 4.2) +
  gap_label(aes(x = same_band_gap, y = row + 0.27, label = sprintf("%.2f", same_band_gap)), size = 4.2) +
  gap_label(aes(x = overall_gap, y = row - 0.27, label = "All drives"), size = 3.7) +
  gap_label(aes(x = same_band_gap, y = row - 0.27, label = "Same 10-yard band"), size = 3.7) +
  # The arrow runs from the overall gap to the same-band gap and stops at the dot's edge
  geom_segment(aes(x = overall_gap, xend = same_band_gap + 0.045, yend = row), linewidth = 1.3,
               arrow = arrow(length = unit(0.1, "inches"), type = "closed"), linejoin = "mitre") +
  geom_point(aes(x = overall_gap), shape = 21, size = 4.6, stroke = 1.4, fill = "white") +
  geom_point(aes(x = same_band_gap), shape = 16, size = 5.6) +
  scale_color_group(guide = "none") +
  scale_x_continuous(limits = c(-0.5, 1.15), breaks = seq(-0.5, 1, 0.25)) +
  scale_y_continuous(limits = c(0.5, 3.25), breaks = s9$row, expand = c(0, 0),
                     labels = sprintf("%s\n(%s drives)", c("Turnover\non downs", "Other"), comma(s9$comparison_drives))) +
  labs(title = wrap(paste("Compared within the same 10-yard bands, the gap in average points after a takeaway shrinks",
                          "from 0.94 to 0.47 vs turnover on downs drives, and from 0.99 to -0.10 vs other drives"), 62),
       x = sub("^Points", "Gap in mean points", lab("points")), y = "Takeaway compared with",
       caption = paste0(wrap(sprintf(paste(
         "Open dots compare all drives. Filled dots compare drives that started in the same 10-yard band: the gap",
         "inside each band, averaged so that bands with more takeaway drives count more. Takeaway drives: %s."),
         comma(nrow(ta))), 92), "\n", source_note(nrow(drives)))) +
  theme_project() + theme(panel.grid.major.y = element_blank())
save_figure(fig9, "fig09_gap_overall_vs_same_band", 4.8)

# ---- Figure 7: points by band and start group (line chart) ------------------
bands <- c("1 to 10", "11 to 20", "21 to 30", "31 to 40", "41 to 50", "51 to 60",
           "61 to 70", "71 to 80", "81 to 90", "91 to 99")
stopifnot(drives$field_band %in% bands)
s7 <- aggregate(points ~ group + field_band, drives, function(x) c(mean = mean(x), drives = length(x)))
s7 <- data.frame(group = s7$group, band = factor(s7$field_band, levels = bands), mean = s7$points[, "mean"],
                 drives = s7$points[, "drives"])
s7 <- s7[order(s7$band, s7$group), ]
s7$few <- s7$drives < 30
cat("\nNumbers behind figure 7 (mean points by band and start group):\n"); print(s7, row.names = FALSE, digits = 4)

t7a <- read.csv("output/tables/07a_points_by_start_and_band.csv", check.names = FALSE)
t7a <- t7a[match(paste(s7$band, s7$group), paste(t7a[[1]], t7a[[2]])), ]
m7 <- tapply(s7$mean, list(s7$band, s7$group), mean)
higher <- c(sum(m7[, "Takeaway"] > m7[, "Turnover on downs"]), sum(m7[, "Takeaway"] > m7[, "Other"]))
t7c <- read.csv("output/tables/07c_points_bands_higher_lower.csv", check.names = FALSE)
stopifnot(nrow(s7) == 30, s7$drives == t7a$Drives, abs(s7$mean - t7a[["Mean points"]]) < 0.00051,
          sum(s7$drives) == nrow(drives), higher == c(7, 3))
cat("Means and counts match table 07a. Bands where takeaway is higher:", higher[1], "against turnover on downs,",
    higher[2], "against other.\n")

# Two panels, one for each comparison. The takeaway line appears in both.
pairs7 <- c("Turnover on downs", "Other")
panel7 <- setNames(sprintf("Takeaway and %s: takeaway is higher in %d of 10 bands", tolower(pairs7), higher), pairs7)
in_panels <- function(make) {
  out <- do.call(rbind, lapply(pairs7, function(p) cbind(make(p), panel = panel7[[p]])))
  out$panel <- factor(out$panel, levels = panel7)
  out
}
p7 <- in_panels(function(p) s7[s7$group %in% c("Takeaway", p), ])
p7 <- p7[order(p7$panel, -as.numeric(p7$group), p7$band), ]   # takeaway is drawn last, on top
# Bands to shade: takeaway mean is higher
shade7 <- in_panels(function(p) data.frame(x = which(m7[, "Takeaway"] > m7[, p])))
# Lines between neighboring bands; dashed if either end has fewer than 30 drives
lines7 <- do.call(rbind, lapply(split(p7, list(p7$panel, p7$group), drop = TRUE), function(d) {
  d <- d[order(d$band), ]; i <- seq_len(nrow(d) - 1)
  data.frame(panel = d$panel[i], group = d$group[i], x = as.numeric(d$band[i]), xend = as.numeric(d$band[i + 1]),
             y = d$mean[i], yend = d$mean[i + 1], few = d$few[i] | d$few[i + 1])
}))
lines7 <- lines7[order(-as.numeric(lines7$group)), ]
names7 <- data.frame(panel = factor(panel7[c(1, 1, 2, 2)], levels = panel7),
                     group = factor(c("Takeaway", "Turnover on downs", "Takeaway", "Other"), levels = levels(drives$group)),
                     x = c(4.35, 3.0, 3.2, 2.5), y = c(4.75, 1.6, 2.45, 5.65), hjust = c(0, 1, 1, 0),
                     x0 = c(4.3, 3.05, 3.25, 2.45), y0 = c(4.65, 1.75, 2.65, 5.6),
                     x1 = c(3.65, 3.85, 3.88, 2.12), y1 = c(4.05, 2.38, 3.35, 5.38))

fig7 <- ggplot(p7) +
  geom_rect(data = shade7, aes(xmin = x - 0.5, xmax = x + 0.5, ymin = 0, ymax = 6.6), fill = "#E4ECF5") +
  geom_hline(yintercept = c(0, 2, 4, 6), color = ink[["grid"]], linewidth = 0.4) +
  geom_segment(data = lines7, aes(x = x, xend = xend, y = y, yend = yend, color = group, linetype = few), linewidth = 0.9) +
  geom_point(data = function(d) d[!d$few, ], aes(as.numeric(band), mean, color = group), shape = 16, size = 2.4) +
  geom_point(data = function(d) d[d$few, ], aes(as.numeric(band), mean, color = group), shape = 21, size = 2.2,
             stroke = 1.1, fill = "white") +
  geom_segment(data = names7, aes(x = x0, y = y0, xend = x1, yend = y1, color = group), linewidth = 0.4) +
  geom_text(data = names7, aes(x = x, y = y, label = group, hjust = hjust), size = 3.8, fontface = "bold",
            color = ink[["text"]]) +
  annotate("segment", x = 7.9, xend = 7.1, y = 5.1, yend = 5.1, color = ink[["muted"]], arrow = tip) +
  annotate("text", x = 8.0, y = 5.1, label = "Closer to scoring", hjust = 0, size = 3.6, color = ink[["muted"]]) +
  facet_wrap(vars(panel), ncol = 1) +
  scale_color_group(guide = "none") +
  scale_linetype_manual(values = c("FALSE" = "solid", "TRUE" = "22"), guide = "none") +
  scale_x_continuous(breaks = seq_along(bands), labels = sub(" to ", "-", bands), expand = expansion(add = c(0.1, 0.4))) +
  scale_y_continuous(limits = c(0, 6.6), breaks = seq(0, 6, 2), expand = c(0, 0)) +
  labs(title = wrap(paste("Within the same 10-yard band, drives after a takeaway average more points in 7 of 10 bands",
                          "compared with turnover on downs drives, but in only 3 of 10 compared with other drives"), 62),
       x = wrap(paste0(lab("yards_to_end_zone"), ", in 10-yard bands"), 60),
       y = sub("^Points", "Mean points", lab("points")),
       caption = paste0(wrap(paste(
         "Shading marks bands where the takeaway mean is higher. Open dots and dashed lines: fewer than 30 drives.",
         sprintf("Other drives mostly follow a kickoff or punt (%s of %s).", comma(kick_punt), comma(n_other)),
         paste0("Drives: ", paste(sprintf("%s %s", comma(as.vector(table(drives$group))),
                                          c("takeaway", "turnover on downs", "other")), collapse = ", "), ".")), 92),
         "\n", source_note(nrow(drives)))) +
  theme_project() +
  theme(panel.grid.major = element_blank(), panel.spacing = unit(12, "pt"),
        strip.text = element_text(hjust = 0, size = 11.5, margin = margin(b = 4)))
save_figure(fig7, "fig07_points_by_band_and_start", 7.2)

# ---- Figure 9a: same-band gap by part of the game (dot plot, check A) -------
# Gap in mean points, takeaway minus turnover on downs. A band with no drives in
# one of the groups cannot be compared; it is left out and its drives are counted.
same_band <- function(keep, name) {
  a <- drives[keep & drives$start_type == "takeaway", ]
  b <- drives[keep & drives$start_type == "turnover_on_downs", ]
  w <- tapply(a$points, a$field_band, length)
  gap <- tapply(a$points, a$field_band, mean) - tapply(b$points, b$field_band, mean)[names(w)]
  ok <- !is.na(gap)
  data.frame(part = name, gap = sum(w[ok] * gap[ok]) / sum(w[ok]), takeaway_drives = nrow(a), downs_drives = nrow(b),
             takeaway_mean = mean(a$points), downs_mean = mean(b$points), no_comparison = sum(w[!ok]))
}
fourth <- drives$quarter == 4
s9a <- rbind(same_band(TRUE, "All drives"), same_band(fourth, "Fourth quarter"),
             same_band(!fourth, "Rest of the game, with overtime"))
cat("\nNumbers behind figure 9a (same-band gap in mean points, takeaway minus turnover on downs):\n")
print(s9a, row.names = FALSE, digits = 4)
t9a <- read.csv("output/tables/09_check_a_score_and_clock.csv", check.names = FALSE)
t9a <- t9a[t9a$Outcome == lab("points") & t9a[["Takeaway compared with"]] == "Turnover on downs", ]
t9a <- t9a[match(s9a$part, t9a[["Drives included"]]), ]
stopifnot(abs(s9a$gap - t9a[["Same-band gap"]]) < 0.00051, s9a$takeaway_drives == t9a[["Takeaway drives"]],
          s9a$downs_drives == t9a[["Comparison drives"]],
          s9a$no_comparison == t9a[["Takeaway drives in bands with no comparison"]],
          sprintf("%.2f", s9a$gap) == c("0.47", "0.36", "0.05"))
cat("Gaps and counts match table 09_check_a.\n")
q4_share <- round(100 * s9a[2, c("downs_drives", "takeaway_drives")] / s9a[1, c("downs_drives", "takeaway_drives")])

# The rest of the game has no turnover on downs drives in the 1 to 10 band, so the
# fourth quarter is also worked out without that band, for a like-for-like check.
no_band <- unique(ta$field_band[ta$quarter != 4 & !ta$field_band %in%
                                  drives$field_band[drives$start_type == "turnover_on_downs" & !fourth]])
stopifnot(identical(no_band, "1 to 10"))
q4_same <- same_band(fourth & drives$field_band != no_band, "Fourth quarter, same nine bands")
cat("\nFourth quarter without the 1 to 10 band:\n"); print(q4_same, row.names = FALSE, digits = 4)

s9a$row <- c(1, 3, 2)   # fourth quarter on top, the whole-game reference at the bottom
s9a$reference <- s9a$part == "All drives"
orange <- c("FALSE" = group_colors[["Turnover on downs"]], "TRUE" = "#F0C08A")   # paler for the reference row
fig9a <- ggplot(s9a, aes(gap, row)) +
  annotate("segment", x = 0, xend = 0, y = 0.5, yend = 4.02, color = ink[["text"]], linewidth = 0.6) +
  gap_label(data = s9a[1, ], aes(x = 0, y = 4.18, label = "No difference"), size = 3.7, fontface = "bold") +
  annotate("segment", x = 0.02, xend = 0.06, y = 3.75, yend = 3.75, color = ink[["muted"]], arrow = tip) +
  gap_label(data = s9a[1, ], aes(x = 0.07, y = 3.75, label = "Takeaway averages more"), hjust = 0, size = 3.7) +
  geom_segment(aes(x = 0, xend = gap, yend = row, color = reference, linewidth = reference)) +
  geom_point(aes(color = reference, size = reference)) +
  geom_text(aes(x = gap + 0.025, label = sprintf("%.2f", gap)), hjust = 0, size = 4.2, color = ink[["text"]]) +
  annotate("segment", x = -Inf, xend = Inf, y = 1.5, yend = 1.5, color = ink[["muted"]], linewidth = 0.3, linetype = "22") +
  scale_color_manual(values = orange, guide = "none") +
  scale_linewidth_manual(values = c("FALSE" = 1.3, "TRUE" = 0.7), guide = "none") +
  scale_size_manual(values = c("FALSE" = 5.6, "TRUE" = 4), guide = "none") +
  scale_x_continuous(limits = c(-0.1, 0.6), breaks = seq(0, 0.6, 0.2), expand = c(0, 0)) +
  scale_y_continuous(limits = c(0.5, 4.3), breaks = s9a$row, expand = c(0, 0),
                     labels = sprintf("%s\n%s takeaway,\n%s turnover on downs", c("Whole game:", "Fourth quarter:", "Rest of the game:"),
                                      comma(s9a$takeaway_drives), comma(s9a$downs_drives))) +
  labs(title = wrap(paste("Within the same 10-yard bands, drives after a takeaway average 0.36 more points than drives",
                          "after a turnover on downs in the 4th quarter, compared with 0.05 more in the rest of the game"), 64),
       x = "Gap in mean points per drive within the same 10-yard\nbands, takeaway minus turnover on downs",
       y = "Part of the game (drives)",
       caption = paste0(wrap(sprintf(paste(
         "Rest of the game includes overtime and leaves out the 1 to 10 yard band (%d takeaway drives), which has no",
         "turnover on downs drives to compare; without that band, the fourth-quarter gap is %.2f. The whole-game gap is",
         "larger mainly because %d%% of turnover on downs drives start in the fourth quarter (takeaway: %d%%), when both",
         "groups score less."),
         s9a$no_comparison[3], q4_same$gap, q4_share[[1]], q4_share[[2]]), 92), "\n",
         source_note(s9a$takeaway_drives[1] + s9a$downs_drives[1]))) +
  theme_project() + theme(panel.grid.major.y = element_blank())
save_figure(fig9a, "fig09a_gap_by_quarter", 5)

# ---- Correlation heat map (sub-question 6; Prompt 6.4 redrawn in the style) --
# Outcomes of the drive first, then conditions. The first play is not known when
# the drive starts, so it is not one of the starting conditions in the title.
outcomes_c <- c("points", "any_score", "touchdown", "turnover")
starting_c <- c("yards_to_end_zone", "after_takeaway", "score_margin", "spread_offense", "home_offense",
                "half_seconds_left", "quarter", "drive_number", "week", "season")
vars_c <- c(outcomes_c, starting_c, "first_play_deep")
m_c <- cor(drives[vars_c])
saved_c <- as.matrix(read.csv("output/tables/correlation_matrix.csv", check.names = FALSE, row.names = 1))
labels_c <- unname(vapply(vars_c, lab, ""))
stopifnot(setequal(rownames(saved_c), labels_c), setequal(colnames(saved_c), labels_c))
saved_c <- saved_c[labels_c, labels_c]   # same order as the figure
stopifnot(abs(m_c - saved_c) < 0.00006)
with_points <- m_c["points", starting_c]
cat("\nCorrelation of each starting condition with points, strongest first:\n")
print(round(with_points[order(-abs(with_points))], 3))
stopifnot(names(which.max(abs(with_points))) == "yards_to_end_zone",
          sprintf("%.2f", with_points[["yards_to_end_zone"]]) == "-0.22")
cat("All 225 correlations match correlation_matrix.csv.\n")

# Three groups of rows, each under a heading that takes up one row
k <- length(vars_c)
section <- rep(1:3, c(length(outcomes_c), length(starting_c), 1))
place <- seq_len(k) + section          # vertical position of each variable
headings <- data.frame(y = c(1, 6, 17), text = c("How the drive ended", "Known when the drive starts", "First play of the drive"))
cells_c <- expand.grid(row = seq_len(k), col = seq_len(k))
cells_c <- cells_c[cells_c$row > cells_c$col, ]
cells_c$value <- m_c[cbind(cells_c$row, cells_c$col)]
cells_c$text <- sub("^-0\\.00$", "0.00", sprintf("%.2f", cells_c$value))
heat <- ggplot(cells_c, aes(col, place[row])) +
  geom_tile(aes(fill = value), color = "white", linewidth = 0.5) +
  geom_text(aes(label = text, color = abs(value) > 0.75), size = 7 / .pt) +
  geom_text(data = data.frame(row = seq_len(k), col = seq_len(k)), aes(label = row), size = 8 / .pt, fontface = "bold",
            color = ink[["muted"]]) +
  geom_text(data = headings, aes(x = 0.5, y = y + 0.12, label = text), hjust = 0, size = 9 / .pt, fontface = "bold",
            color = ink[["text"]]) +
  annotate("rect", xmin = 0.5, xmax = 1.5, ymin = 6.5, ymax = 16.5, fill = NA, color = ink[["text"]], linewidth = 0.7) +
  scale_fill_correlation() +
  scale_color_manual(values = c("FALSE" = ink[["text"]], "TRUE" = "white"), guide = "none") +
  scale_x_continuous(breaks = NULL, limits = c(0.45, k + 0.55), expand = c(0, 0)) +
  scale_y_reverse(breaks = place, limits = c(max(place) + 0.55, 0.45), expand = c(0, 0),
                  labels = sprintf("%s (%d)", vapply(labels_c, wrap, "", width = 42), seq_len(k))) +
  coord_fixed() +
  labs(title = wrap(paste("Of all the variables in the study known at the start of a drive, yards from the end zone has",
                          "the strongest correlation with points (-0.22)"), 62),
       x = "The same variables, in the same order (number on the diagonal)", y = NULL,
       caption = paste0(wrap(paste(
         "The outline marks how each starting condition is correlated with points. A minus sign means one variable",
         "tends to be lower when the other is higher: drives that start farther away tend to score fewer points. Most of",
         "the strongest colors are pairs related by definition, such as points and touchdowns. Yes/no variables are",
         "coded 1 = yes and 0 = no."), 94),
         "\n", source_note(nrow(drives)))) +
  theme_project() +
  theme(panel.grid.major = element_blank(), axis.text.y = element_text(size = 8, lineheight = 0.9),
        axis.title.x = element_text(size = 9.5), legend.position = "inside",
        legend.position.inside = c(0.97, 0.97), legend.justification = c(1, 1), legend.title = element_text(size = 10),
        legend.text = element_text(size = 9), plot.margin = margin(10, 8, 10, 10))
save_figure(heat, "fig_correlation_heatmap", 6.55)
