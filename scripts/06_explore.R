# 06_explore.R
# Computes the summary tables that answer the 12 sub-questions in
# documentation/eda_plan.md (Prompt 6.2) and saves them in output/tables. Also runs
# three checks on sub-question 9 (Prompt 6.3), saved as 09_check_a, _b and _c.
# Table names start with the sub-question number: 07a, 07b and 07c answer 7.
#
# It reads data/processed/drives.csv and never changes it.
# Column headings use the labels in documentation/codebook.md.
#
# Same-band gap (defined in the plan): takeaway average minus the other group's
# average inside each 10-yard band, then averaged across bands, with each band
# weighted by its number of takeaway drives. A band where either group has no
# drives cannot be compared; it is left out and the drives lost are reported.
#
# Usage (project folder as working directory): Rscript scripts/06_explore.R
# Also saves the correlation matrix (Prompt 6.4) in output/tables and its heat map
# in output/figures.
# Packages used: ggplot2 and ragg, for the heat map (already installed).

drives <- read.csv("data/processed/drives.csv", stringsAsFactors = FALSE)
out_dir <- "output/tables"
small <- 30        # groups with fewer rows than this are flagged
max_margin <- 21   # sub-question 12: a margin above this, either way, is unusual
min_seconds <- 120 # sub-question 12: fewer seconds left than this is unusual

# ---- Labels and orders ------------------------------------------------------
cb <- readLines("documentation/codebook.md", warn = FALSE, encoding = "UTF-8")
cb <- strsplit(cb[grepl("^\\| `", cb)], " | ", fixed = TRUE)
labels <- setNames(trimws(vapply(cb, `[`, "", 2)), gsub("[|` ]", "", vapply(cb, `[`, "", 1)))
lab <- function(v) {
  if (is.na(labels[v])) stop("No codebook label for ", v)
  unname(labels[v])
}

groups <- c(takeaway = "Takeaway", turnover_on_downs = "Turnover on downs", other = "Other")
bands <- c("1 to 10", "11 to 20", "21 to 30", "31 to 40", "41 to 50", "51 to 60",
           "61 to 70", "71 to 80", "81 to 90", "91 to 99")
stopifnot(drives$start_type %in% names(groups), drives$field_band %in% bands)
drives$group <- factor(groups[drives$start_type], levels = groups)
drives$band <- factor(drives$field_band, levels = bands)
drives$td_pct <- 100 * drives$touchdown   # so that a mean is a percentage

# The two outcomes: column to average, its label, and the unit of a gap
outcomes <- list(
  points = list(col = "points", label = lab("points"), avg = "Mean", unit = "points"),
  touchdown = list(col = "td_pct", label = lab("touchdown"), avg = "Percent yes", unit = "percentage points"))
comparisons <- c("Turnover on downs", "Other")

# ---- Helpers ----------------------------------------------------------------
flag <- function(n) ifelse(n < small, "Yes", "No")
r <- function(x, d = 3) round(x, d)
flag_head <- "Fewer than 30 drives"

saved <- character()
save_table <- function(x, id, name, title) {
  file <- sprintf("%s_%s.csv", id, name)
  write.csv(x, file.path(out_dir, file), row.names = FALSE, na = "")
  saved <<- c(saved, file)
  cat("\n==== ", id, ". ", title, "  [", file, "]\n", sep = "")
  print(x, row.names = FALSE, right = FALSE)
}

# Count, mean, median and spread of one variable, for each group in `by`
summarise_by <- function(v, by, quartiles = FALSE) {
  one <- function(x) {
    q <- unname(quantile(x, c(.25, .5, .75)))
    s <- data.frame(Drives = length(x), Mean = r(mean(x)), Median = q[2], SD = r(sd(x)))
    names(s)[4] <- "Standard deviation"
    if (quartiles) s <- cbind(s, "First quartile" = q[1], "Third quartile" = q[3], Minimum = min(x), Maximum = max(x))
    s
  }
  do.call(rbind, lapply(split(v, by, drop = TRUE), one))
}

# Average of an outcome for every group and band, keeping empty cells
band_table <- function(d, o) {
  n <- table(d$group, d$band)
  s <- tapply(d[[o$col]], list(d$group, d$band), sum)
  s[is.na(s)] <- 0
  list(n = unclass(n), mean = ifelse(n > 0, s / n, NA))
}

# Overall gap and same-band gap of takeaway drives against one other group
gaps <- function(d, o, versus) {
  take <- d$group == "Takeaway"; other <- d$group == versus
  b <- band_table(d, o)
  nt <- b$n["Takeaway", ]; no <- b$n[versus, ]
  use <- nt > 0 & no > 0
  diff <- b$mean["Takeaway", ] - b$mean[versus, ]
  list(n_take = sum(take), n_other = sum(other),
       mean_take = mean(d[[o$col]][take]), mean_other = mean(d[[o$col]][other]),
       overall = mean(d[[o$col]][take]) - mean(d[[o$col]][other]),
       same_band = sum(diff[use] * nt[use]) / sum(nt[use]),
       bands_used = sum(use), lost = sum(nt[!use]),
       small_bands = sum(use & (nt < small | no < small)))
}

# One row per outcome and comparison group
gap_rows <- function(d) {
  rows <- list()
  for (o in outcomes) for (v in comparisons) {
    g <- gaps(d, o, v)
    rows[[length(rows) + 1]] <- data.frame(
      "Outcome" = o$label, "Takeaway compared with" = v, "Unit of the gap" = o$unit,
      "Takeaway drives" = g$n_take, "Comparison drives" = g$n_other,
      "Takeaway average" = r(g$mean_take), "Comparison average" = r(g$mean_other),
      "Overall gap" = r(g$overall), "Same-band gap" = r(g$same_band),
      "Bands compared" = g$bands_used, "Takeaway drives in bands with no comparison" = g$lost,
      "Bands compared with fewer than 30 drives in either group" = g$small_bands, check.names = FALSE)
  }
  do.call(rbind, rows)
}

type_head <- lab("start_type")
band_head <- lab("field_band")

# ---- 1. How many points do drives produce? ----------------------------------
point_values <- c(0, 3, 6, 7, 8)
n <- table(factor(drives$points, levels = point_values))
t1 <- data.frame(point_values, as.vector(n), r(100 * as.vector(n) / nrow(drives), 2), flag(as.vector(n)))
names(t1) <- c(lab("points"), "Drives", "Percent of drives", flag_head)
save_table(t1, "01a", "points_distribution", "Points per drive: number and share of drives")

save_table(cbind(Variable = lab("points"), summarise_by(drives$points, rep("All", nrow(drives)))),
           "01b", "points_summary", "Points per drive: center and spread")

# ---- 2. Where do drives start? ----------------------------------------------
save_table(cbind(Variable = lab("yards_to_end_zone"),
                 summarise_by(drives$yards_to_end_zone, rep("All", nrow(drives)), quartiles = TRUE)),
           "02a", "start_position_summary", "Starting field position: center and spread")

n <- as.vector(table(drives$band))
t2 <- data.frame(bands, n, r(100 * n / nrow(drives), 2), flag(n))
names(t2) <- c(band_head, "Drives", "Percent of drives", flag_head)
save_table(t2, "02b", "start_position_bands", "Drives in each 10-yard band")

# ---- 3 and 4. Each outcome by start group -----------------------------------
gap_by_group <- function(o) {
  g <- lapply(comparisons, function(v) gaps(drives, o, v))
  x <- data.frame(comparisons, vapply(g, `[[`, 0, "n_take"), vapply(g, `[[`, 0, "n_other"),
                  r(vapply(g, `[[`, 0, "overall")))
  names(x) <- c("Takeaway compared with", "Takeaway drives", "Comparison drives", paste0("Gap (", o$unit, ")"))
  x
}

s <- summarise_by(drives$points, drives$group)
t3 <- cbind(rownames(s), s, flag(s$Drives))
names(t3)[c(1, ncol(t3))] <- c(type_head, flag_head)
save_table(t3, "03a", "points_by_start", "Points per drive by start group")
save_table(gap_by_group(outcomes$points), "03b", "points_gaps", "Takeaway mean points minus each other group's")

n <- table(drives$group, factor(drives$points, levels = point_values))
t3c <- do.call(rbind, lapply(groups, function(g) data.frame(
  g, point_values, as.vector(n[g, ]), sum(n[g, ]), r(100 * as.vector(n[g, ]) / sum(n[g, ]), 2), flag(as.vector(n[g, ])))))
names(t3c) <- c(type_head, lab("points"), "Drives", "Drives in the group", "Percent of the group", flag_head)
save_table(t3c, "03c", "points_distribution_by_start", "Share of each start group's drives at each number of points")

n <- table(drives$group, drives$touchdown)
t4 <- data.frame(groups, as.vector(n[, "0"]), as.vector(n[, "1"]), as.vector(rowSums(n)),
                 r(100 * as.vector(n[, "1"] / rowSums(n)), 2), flag(as.vector(rowSums(n))))
names(t4) <- c(type_head, paste0(lab("touchdown"), ": no"), paste0(lab("touchdown"), ": yes"),
               "Drives", "Touchdown rate (percent)", flag_head)
save_table(t4, "04a", "touchdown_by_start", "Touchdown rate by start group")
save_table(gap_by_group(outcomes$touchdown), "04b", "touchdown_gaps", "Takeaway touchdown rate minus each other group's")

# ---- 5. Starting field position by start group ------------------------------
s <- summarise_by(drives$yards_to_end_zone, drives$group, quartiles = TRUE)
t5 <- cbind(rownames(s), Variable = lab("yards_to_end_zone"), s, flag(s$Drives))
names(t5)[c(1, ncol(t5))] <- c(type_head, flag_head)
save_table(t5, "05a", "start_position_by_start", "Starting field position by start group")

n <- table(drives$group, drives$band)
t5b <- do.call(rbind, lapply(groups, function(g) data.frame(
  g, bands, as.vector(n[g, ]), sum(n[g, ]), r(100 * as.vector(n[g, ]) / sum(n[g, ]), 2), flag(as.vector(n[g, ])))))
names(t5b) <- c(type_head, band_head, "Drives", "Drives in the group", "Percent of the group", flag_head)
save_table(t5b, "05b", "bands_by_start", "Share of each start group's drives in each band")

# ---- 6. Points and yards to the end zone ------------------------------------
t6 <- data.frame(lab("yards_to_end_zone"), lab("points"), nrow(drives), r(cor(drives$yards_to_end_zone, drives$points)))
names(t6) <- c("First variable", "Second variable", "Drives", "Correlation")
save_table(t6, "06a", "points_position_correlation", "Correlation of points with yards to the end zone")

s <- summarise_by(drives$points, drives$band)
t6b <- cbind(rownames(s), s, flag(s$Drives))
names(t6b)[c(1, 3, ncol(t6b))] <- c(band_head, "Mean points", flag_head)
save_table(t6b, "06b", "points_by_band", "Points per drive in each 10-yard band")

s <- summarise_by(drives$points, drives$yards_to_end_zone)
t6c <- cbind(as.integer(rownames(s)), s[, c("Drives", "Mean", "Median")], flag(s$Drives))
names(t6c) <- c(lab("yards_to_end_zone"), "Drives", "Mean points", "Median points", flag_head)
save_table(t6c, "06c", "points_by_yard_line", "Points per drive at each starting yard line")

# ---- 7 and 8. Each outcome by start group within bands ----------------------
within_bands <- function(o, id, name, what) {
  b <- band_table(drives, o)
  long <- do.call(rbind, lapply(bands, function(k) data.frame(
    k, groups, as.vector(b$n[, k]), r(as.vector(b$mean[, k])), flag(as.vector(b$n[, k])))))
  names(long) <- c(band_head, type_head, "Drives", what, flag_head)
  save_table(long, paste0(id, "a"), paste0(name, "_by_start_and_band"), paste(what, "by start group within each band"))

  gap <- do.call(rbind, lapply(comparisons, function(v) data.frame(
    v, bands, as.vector(b$n["Takeaway", ]), as.vector(b$n[v, ]),
    as.vector(b$mean["Takeaway", ] - b$mean[v, ]),
    ifelse(b$n["Takeaway", ] < small | b$n[v, ] < small, "Yes", "No"))))
  names(gap) <- c("Takeaway compared with", band_head, "Takeaway drives", "Comparison drives",
                  paste0("Gap (", o$unit, ")"), "Fewer than 30 drives in either group")
  d <- gap[[5]]
  count <- do.call(rbind, lapply(comparisons, function(v) {
    i <- gap[[1]] == v; ok <- gap[[6]] == "No"
    data.frame("Takeaway compared with" = v, "Bands where takeaway is higher" = sum(d[i] > 0, na.rm = TRUE),
               "Bands where takeaway is lower" = sum(d[i] < 0, na.rm = TRUE),
               "Bands that are equal" = sum(d[i] == 0, na.rm = TRUE), "Bands with no comparison" = sum(is.na(d[i])),
               "Higher, bands with 30 or more drives in both groups" = sum(d[i & ok] > 0),
               "Lower, bands with 30 or more drives in both groups" = sum(d[i & ok] < 0),
               "Takeaway drives" = sum(gap[[3]][i]), "Comparison drives" = sum(gap[[4]][i]), check.names = FALSE)
  }))
  gap[[5]] <- r(d)
  save_table(gap, paste0(id, "b"), paste0(name, "_gap_by_band"), "Takeaway average minus each other group's, in each band")
  save_table(count, paste0(id, "c"), paste0(name, "_bands_higher_lower"), "Number of bands where takeaway drives are higher or lower")
}
within_bands(outcomes$points, "07", "points", "Mean points")
within_bands(outcomes$touchdown, "08", "touchdown", "Touchdown rate (percent)")

# ---- 9. Overall gap beside the same-band gap --------------------------------
save_table(gap_rows(drives), "09", "overall_and_same_band_gap", "Overall gap and same-band gap")

# ---- 10. Same-band gap by season --------------------------------------------
t10 <- do.call(rbind, lapply(sort(unique(drives$season)), function(y)
  cbind(Season = y, gap_rows(drives[drives$season == y, ]))))
names(t10)[1] <- lab("season")
t10 <- t10[order(t10$Outcome != lab("points"), t10[["Takeaway compared with"]] != "Turnover on downs", t10[[1]]), ]
save_table(t10, "10", "same_band_gap_by_season", "Overall gap and same-band gap in each season")

# ---- 11. With and without the muffed kicks ----------------------------------
muffed <- drives$start_detail %in% c("MUFFED_PUNT", "MUFFED_KICKOFF", "MUFFED_FG")
stopifnot(drives$start_type[muffed] == "takeaway")
t11 <- rbind(cbind("Takeaways included" = "All takeaways", gap_rows(drives)),
             cbind("Takeaways included" = "Without muffed kicks", gap_rows(drives[!muffed, ])))
t11 <- t11[order(t11$Outcome != lab("points"), t11[["Takeaway compared with"]] != "Turnover on downs"), ]
save_table(t11, "11", "without_muffed_kicks", paste("Results with and without", sum(muffed), "muffed-kick drives"))

# ---- 12. With and without unusual starting situations -----------------------
lopsided <- abs(drives$score_margin) > max_margin
late <- drives$half_seconds_left < min_seconds
situations <- list(lopsided, late, lopsided | late)
names(situations) <- c(sprintf("Margin above %d points either way", max_margin),
                       sprintf("Under %d seconds left in the half or overtime", min_seconds), "Either one")
t12 <- do.call(rbind, lapply(names(situations), function(k) {
  x <- as.vector(tapply(situations[[k]], drives$group, sum)); all <- as.vector(table(drives$group))
  data.frame(k, c(groups, "All drives"), c(x, sum(x)), c(all, sum(all)),
             r(100 * c(x, sum(x)) / c(all, sum(all)), 2), flag(c(x, sum(x))))
}))
names(t12) <- c("Starting situation", type_head, "Drives in the situation", "Drives in the group", "Percent of the group", flag_head)
save_table(t12, "12a", "unusual_situations", "Drives that start in an unusual situation")

t12b <- rbind(cbind("Drives included" = "All drives", gap_rows(drives)),
              do.call(rbind, lapply(names(situations), function(k)
                cbind("Drives included" = paste("Without:", k), gap_rows(drives[!situations[[k]], ])))))
t12b <- t12b[order(t12b$Outcome != lab("points"), t12b[["Takeaway compared with"]] != "Turnover on downs"), ]
save_table(t12b, "12b", "without_unusual_situations", "Results with and without unusual starting situations")

# ---- Checks on sub-question 9 (Prompt 6.3) ----------------------------------
# Each check recomputes the gaps on part of the data, to see whether another
# explanation accounts for the result in table 09.
gaps_for <- function(parts, head) {
  x <- do.call(rbind, lapply(names(parts), function(k) cbind(k, gap_rows(drives[parts[[k]], ]))))
  names(x)[1] <- head
  x[order(x$Outcome != lab("points"), x[["Takeaway compared with"]] != "Turnover on downs"), ]
}
everything <- rep(TRUE, nrow(drives))

# A. The score and the clock when the drive starts
check_a <- gaps_for(list("All drives" = everything,
                         "Offense starts behind" = drives$score_margin < 0,
                         "Score tied" = drives$score_margin == 0,
                         "Offense starts ahead" = drives$score_margin > 0,
                         "Fourth quarter" = drives$quarter == 4,
                         "Rest of the game, with overtime" = drives$quarter != 4), "Drives included")
save_table(check_a, "09", "check_a_score_and_clock", "Check A: gaps by score and by quarter")

# B. Without the two bands closest to the end zone
check_b <- gaps_for(list("All drives" = everything,
                         "Without bands 1 to 10 and 11 to 20" = drives$yards_to_end_zone > 20), "Drives included")
save_table(check_b, "09", "check_b_without_closest_bands", "Check B: gaps without the two closest bands")

# C. "Other" split by how the offense got the ball
not_other <- drives$start_type != "other"
kick <- drives$start_detail == "KICKOFF"; punt <- drives$start_detail == "PUNT"
check_c <- gaps_for(list("All other drives" = everything,
                         "Kickoff drives only" = not_other | kick,
                         "Punt drives only" = not_other | punt,
                         "Remaining other drives (missed or blocked kicks, onside kicks)" = not_other | !(kick | punt)),
                    "Other drives included")
check_c <- check_c[check_c[["Takeaway compared with"]] == "Other", ]
save_table(check_c, "09", "check_c_other_by_kind", "Check C: takeaway against each kind of other drive")

# ---- Correlation matrix (Prompt 6.4) ----------------------------------------
# Every numeric variable in the processed data, including the six yes/no
# variables coded 0 and 1. Outcomes first, then what is known at the start.
cor_vars <- c("points", "any_score", "touchdown", "turnover", "yards_to_end_zone", "after_takeaway",
              "score_margin", "spread_offense", "home_offense", "first_play_deep",
              "half_seconds_left", "quarter", "drive_number", "week", "season")
is_number <- names(drives)[vapply(drives, is.numeric, TRUE)]
stopifnot(setequal(cor_vars, setdiff(is_number, "td_pct")), !anyNA(drives[cor_vars]))
cor_labels <- vapply(cor_vars, lab, "")
m <- cor(drives[cor_vars])
dimnames(m) <- list(cor_labels, cor_labels)
write.csv(data.frame(Variable = cor_labels, r(m, 4), check.names = FALSE),
          file.path(out_dir, "correlation_matrix.csv"), row.names = FALSE)
saved <- c(saved, "correlation_matrix.csv")

# Pairs at 0.2 or more in absolute value, strongest first. Pairs that are
# related by how the variables are defined are marked.
by_definition <- function(a, b) {
  pair <- c(a, b)
  if (all(pair %in% c("points", "any_score", "touchdown"))) return("Yes: measures of the same result")
  if ("turnover" %in% pair && any(c("points", "any_score", "touchdown") %in% pair))
    return("Yes: a drive that ends in a score cannot end in a turnover")
  if (all(pair %in% c("half_seconds_left", "quarter", "drive_number"))) return("Yes: both follow the game clock")
  "No"
}
p <- which(lower.tri(m) & abs(m) >= 0.2, arr.ind = TRUE)
pairs <- data.frame(cor_labels[p[, "col"]], cor_labels[p[, "row"]], r(m[p]), nrow(drives),
                    mapply(by_definition, cor_vars[p[, "col"]], cor_vars[p[, "row"]]))
names(pairs) <- c("First variable", "Second variable", "Correlation", "Drives", "Related by definition")
pairs <- pairs[order(-abs(m[p])), ]
write.csv(pairs, file.path(out_dir, "correlation_pairs.csv"), row.names = FALSE)
saved <- c(saved, "correlation_pairs.csv")
cat("\n==== Pairs with a correlation of 0.2 or more in absolute value\n")
print(pairs, row.names = FALSE, right = FALSE)

# Heat map. Rows carry the full label and a number; columns carry the number.
# Each pair appears once (the matrix is symmetric).
library(ggplot2)
k <- length(cor_vars)
wrapped <- vapply(cor_labels, function(s) paste(strwrap(s, 44), collapse = "\n"), "")
cells <- expand.grid(row = seq_len(k), col = seq_len(k))
cells <- cells[cells$row >= cells$col, ]
cells$value <- m[cbind(cells$row, cells$col)]
cells$text <- sub("^-0\\.00$", "0.00", sprintf("%.2f", cells$value))
heat <- ggplot(cells, aes(col, row, fill = value)) +
  geom_tile(color = "white", linewidth = 0.8) +
  geom_text(aes(label = text, color = abs(value) > 0.55), size = 2.9) +
  scale_fill_gradient2(low = "#b3302f", mid = "#efefef", high = "#1c5cab", midpoint = 0,
                       limits = c(-1, 1), breaks = c(-1, -0.5, 0, 0.5, 1), name = "Correlation") +
  scale_color_manual(values = c("FALSE" = "#222222", "TRUE" = "white"), guide = "none") +
  scale_x_continuous(breaks = seq_len(k), labels = seq_len(k), expand = c(0, 0)) +
  scale_y_reverse(breaks = seq_len(k), labels = sprintf("%s  (%d)", wrapped, seq_len(k)), expand = c(0, 0)) +
  coord_fixed() +
  labs(title = "Correlations between the numeric variables",
       subtitle = sprintf("%s drives, 2021-2025 regular seasons. Column numbers match the row numbers.\nYes/no variables are coded 1 = yes, 0 = no.",
                          format(nrow(drives), big.mark = ",")),
       x = NULL, y = NULL) +
  theme_minimal(base_size = 10) +
  theme(panel.grid = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold", size = 13), axis.text = element_text(color = "#222222"),
        axis.text.y = element_text(lineheight = 0.9), legend.position = "inside",
        legend.position.inside = c(0.82, 0.78), plot.background = element_rect(fill = "white", color = NA))
# ragg is named so that, if it cannot load, the script stops instead of quietly
# drawing with another device (found in the fresh-copy test, 2026-12-17)
ggsave("output/figures/correlation_heatmap.png", heat, width = 10, height = 7.6, dpi = 300,
       device = ragg::agg_png)

# ---- Check that the counts add up -------------------------------------------
N <- nrow(drives)
checks <- c("01a" = sum(t1$Drives), "01b" = N, "02a" = N, "02b" = sum(t2$Drives), "03a" = sum(t3$Drives),
            "03c" = sum(t3c$Drives), "04a" = sum(t4$Drives), "05a" = sum(t5$Drives), "05b" = sum(t5b$Drives),
            "06b" = sum(t6b$Drives), "06c" = sum(t6c$Drives))
for (id in c("07a", "08a")) {
  f <- list.files(out_dir, paste0("^", id), full.names = TRUE)
  checks[id] <- sum(read.csv(f, check.names = FALSE)$Drives)
}
cat("\nCounts add up to", N, "drives:\n")
print(checks)
if (any(checks != N)) stop("These tables do not add up: ", paste(names(checks)[checks != N], collapse = ", "))
cat(length(saved), "tables saved in", out_dir, "\n")
