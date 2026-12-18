# 11_page_data.R
# Builds the data the interactive report needs (Prompt 11.1) and saves them as one
# file: output/page_data.json. Each part of the file is one view listed in
# documentation/interactive_plan.md: the nine report figures and the explorer.
# It then writes the same data into the marked PAGE DATA block of docs/index.html
# (Prompt 11.2), replacing what was there; the rest of the page is not touched.
#
# Everything is worked out again from data/processed/drives.csv, which is never
# changed, and checked against the tables in output/tables (or, for the two
# models, against the model tables). The script stops if a number differs.
# Labels come from documentation/codebook.md; colors from scripts/07_figure_style.R.
# No game, drive, team or player identifiers are written.
#
# Rounding: means, gaps, the trend line and every number the page prints are kept
# to 6 decimals, so the page rounds only once when it shows them (rounding twice
# can move a value: 3.7246 stored as 3.725 would show as 3.73). Plotted-only
# values: model predictions and display shifts 3 decimals, bar percents 2,
# correlations 4 (as in correlation_matrix.csv).
# Sampling: the two points-model figures use 5,000 of the 28,403 drives, drawn
# once at random with seed 314. Both steps are in documentation/wrangling_log.md.
#
# Usage (project folder as working directory): Rscript scripts/11_page_data.R
# Packages used (already installed): jsonlite.

style_only <- TRUE
source("scripts/07_figure_style.R")

drives <- read.csv("data/processed/drives.csv", stringsAsFactors = FALSE)
n <- nrow(drives)
drives$group <- unname(group_labels[drives$start_type])
groups <- unname(group_labels)

cb <- readLines("documentation/codebook.md", warn = FALSE, encoding = "UTF-8")
cb <- strsplit(cb[grepl("^\\| `", cb)], " | ", fixed = TRUE)
labels <- setNames(trimws(vapply(cb, `[`, "", 2)), gsub("[|` ]", "", vapply(cb, `[`, "", 1)))
lab <- function(v) {
  if (is.na(labels[v])) stop("No codebook label for ", v)
  unname(labels[v])
}
table_csv <- function(name) read.csv(file.path("output/tables", name), check.names = FALSE, stringsAsFactors = FALSE)
same <- function(a, b, tol = 0.00051) isTRUE(all(abs(a - b) < tol))
bands <- c("1 to 10", "11 to 20", "21 to 30", "31 to 40", "41 to 50", "51 to 60",
           "61 to 70", "71 to 80", "81 to 90", "91 to 99")
stopifnot(drives$field_band %in% bands)
checks <- list()   # one number per view, shown next to its table at the end
note <- function(view, what, from_file, from_table, table) {
  checks[[length(checks) + 1]] <<- data.frame(View = view, Number = what, "In page_data.json" = as.character(from_file),
                                               "In output/tables" = as.character(from_table), Table = table, check.names = FALSE)
}

# Same-band gap, as in 08_figures.R: takeaway mean minus the comparison mean in
# each band, averaged with each band weighted by its takeaway drives. Bands with
# no comparison drives are left out and their takeaway drives counted.
same_band <- function(d, comparison) {
  a <- d[d$start_type == "takeaway", ]; b <- d[d$start_type == comparison, ]
  w <- tapply(a$points, a$field_band, length)
  gap <- tapply(a$points, a$field_band, mean) - tapply(b$points, b$field_band, mean)[names(w)]
  ok <- !is.na(gap)
  data.frame(takeaway_drives = nrow(a), comparison_drives = nrow(b), takeaway_mean = mean(a$points),
             comparison_mean = mean(b$points), overall_gap = mean(a$points) - mean(b$points),
             same_band_gap = sum(w[ok] * gap[ok]) / sum(w[ok]), bands_compared = sum(ok), no_comparison = sum(w[!ok]))
}

# ---- Figure 5: starting position by start group (box plots) -----------------
box5 <- do.call(rbind, lapply(groups, function(g) {
  y <- drives$yards_to_end_zone[drives$group == g]
  q <- unname(quantile(y, c(0.25, 0.75)))
  inside <- y[y >= q[1] - 1.5 * diff(q) & y <= q[2] + 1.5 * diff(q)]
  data.frame(group = g, drives = length(y), median = median(y), q1 = q[1], q3 = q[2],
             whisker_low = min(inside), whisker_high = max(inside))
}))
fence <- box5[match(drives$group, box5$group), ]
out5 <- drives[drives$yards_to_end_zone < fence$whisker_low | drives$yards_to_end_zone > fence$whisker_high, ]
dots5 <- aggregate(list(drives = out5$points), out5[c("group", "yards_to_end_zone")], length)
names(dots5)[2] <- "yards"
dots5 <- dots5[order(match(dots5$group, groups), dots5$yards), ]
t5 <- table_csv("05a_start_position_by_start.csv"); t5 <- t5[match(groups, t5[[1]]), ]
stopifnot(box5$drives == t5$Drives, box5$median == t5$Median, box5$q1 == t5[["First quartile"]],
          box5$q3 == t5[["Third quartile"]], sum(dots5$drives) == 1674)
fig05 <- list(boxes = box5, beyond_whiskers = dots5,
              other_after_kickoff_or_punt = sum(drives$start_type == "other" & drives$start_detail %in% c("KICKOFF", "PUNT")),
              other_drives = sum(drives$start_type == "other"))
note("Figure 5", "Median yards, turnover on downs", box5$median[2], t5$Median[2], "05a_start_position_by_start.csv")

# ---- Figure 6: points by starting position (scatter plot) -------------------
s6 <- aggregate(list(mean = drives$points), drives["yards_to_end_zone"], mean)
names(s6)[1] <- "yards"
s6$drives <- as.vector(table(drives$yards_to_end_zone)[as.character(s6$yards)])
s6$trend <- fitted(loess(mean ~ yards, data = s6, weights = drives, span = 0.75))   # as in 08_figures.R
b6 <- aggregate(list(mean = drives$points), drives["field_band"], mean)
b6$drives <- as.vector(table(drives$field_band)[b6$field_band])
b6 <- b6[b6$field_band %in% c("1 to 10", "91 to 99"), c("field_band", "drives", "mean")]
names(b6)[1] <- "band"
t6c <- table_csv("06c_points_by_yard_line.csv"); t6b <- table_csv("06b_points_by_band.csv")
t6b <- t6b[match(b6$band, t6b[[1]]), ]
stopifnot(nrow(s6) == 99, s6$yards == t6c[[1]], s6$drives == t6c$Drives, same(s6$mean, t6c[["Mean points"]]),
          b6$drives == t6b$Drives, same(b6$mean, t6b[["Mean points"]]))
s6$mean <- round(s6$mean, 6); s6$trend <- round(s6$trend, 6); b6$mean <- round(b6$mean, 6)
fig06 <- list(yard_lines = s6[c("yards", "drives", "mean", "trend")], band_means = b6)
note("Figure 6", "Mean points, 1 to 10 band", b6$mean[1], t6b[["Mean points"]][1], "06b_points_by_band.csv")

# ---- Figure 9: overall gap and same-band gap (dumbbell) ---------------------
g9 <- do.call(rbind, lapply(c("turnover_on_downs", "other"), function(g)
  cbind(compared_with = group_labels[[g]], same_band(drives, g))))
t9 <- table_csv("09_overall_and_same_band_gap.csv")
t9 <- t9[t9$Outcome == lab("points"), ]; t9 <- t9[match(g9$compared_with, t9[["Takeaway compared with"]]), ]
stopifnot(g9$takeaway_drives == t9[["Takeaway drives"]], g9$comparison_drives == t9[["Comparison drives"]],
          same(g9$overall_gap, t9[["Overall gap"]]), same(g9$same_band_gap, t9[["Same-band gap"]]))
fig09 <- g9[c("compared_with", "takeaway_drives", "comparison_drives", "overall_gap", "same_band_gap")]
fig09[4:5] <- round(fig09[4:5], 6)
note("Figure 9", "Same-band gap vs other", fig09$same_band_gap[2], t9[["Same-band gap"]][2], "09_overall_and_same_band_gap.csv")

# ---- Figure 7: points by band and start group -------------------------------
means_by <- function(d) {
  m <- expand.grid(group = groups, band = bands, stringsAsFactors = FALSE)
  key <- paste(d$group, d$field_band)
  m$drives <- as.vector(table(factor(key, levels = paste(m$group, m$band))))
  m$mean <- as.vector(tapply(d$points, factor(key, levels = paste(m$group, m$band)), mean))
  m[c("band", "group", "drives", "mean")]
}
m7 <- means_by(drives)
t7a <- table_csv("07a_points_by_start_and_band.csv")
t7a <- t7a[match(paste(m7$band, m7$group), paste(t7a[[1]], t7a[[2]])), ]
stopifnot(nrow(m7) == 30, m7$drives == t7a$Drives, same(m7$mean, t7a[["Mean points"]]))
gaps7 <- do.call(rbind, lapply(c("Turnover on downs", "Other"), function(g) {
  a <- m7[m7$group == "Takeaway", ]; b <- m7[m7$group == g, ]
  data.frame(compared_with = g, band = bands, takeaway_drives = a$drives, comparison_drives = b$drives,
             gap = a$mean - b$mean)
}))
t7b <- table_csv("07b_points_gap_by_band.csv")
stopifnot(nrow(gaps7) == 20, gaps7$compared_with == t7b[[1]], gaps7$band == t7b[[2]],
          gaps7$comparison_drives == t7b[["Comparison drives"]], same(gaps7$gap, t7b[["Gap (points)"]]))
m7$mean <- round(m7$mean, 6); gaps7$gap <- round(gaps7$gap, 6)
fig07 <- list(means = m7, gaps = gaps7)
note("Figure 7", "Mean points, takeaway, 1 to 10 band", m7$mean[1], t7a[["Mean points"]][1], "07a_points_by_start_and_band.csv")

# ---- Figure 9a: same-band gap by part of the game ---------------------------
fourth <- drives$quarter == 4
parts <- list("All drives" = rep(TRUE, n), "Fourth quarter" = fourth, "Rest of the game, with overtime" = !fourth)
g9a <- do.call(rbind, lapply(names(parts), function(p)
  cbind(part = p, same_band(drives[parts[[p]], ], "turnover_on_downs"))))
t9a <- table_csv("09_check_a_score_and_clock.csv")
t9a <- t9a[t9a$Outcome == lab("points") & t9a[["Takeaway compared with"]] == "Turnover on downs", ]
t9a <- t9a[match(g9a$part, t9a[["Drives included"]]), ]
stopifnot(g9a$takeaway_drives == t9a[["Takeaway drives"]], g9a$comparison_drives == t9a[["Comparison drives"]],
          g9a$no_comparison == t9a[["Takeaway drives in bands with no comparison"]],
          same(g9a$same_band_gap, t9a[["Same-band gap"]]))
# Caption numbers of the prototype: the fourth quarter without the 1 to 10 band,
# and the share of each group's drives that start in the fourth quarter
q4_same <- same_band(drives[fourth & drives$field_band != "1 to 10", ], "turnover_on_downs")$same_band_gap
fig09a <- list(parts = g9a[c("part", "takeaway_drives", "comparison_drives", "same_band_gap", "no_comparison")],
               fourth_quarter_without_1_to_10 = round(q4_same, 6),
               percent_in_fourth_quarter = list(
                 turnover_on_downs = round(100 * g9a$comparison_drives[2] / g9a$comparison_drives[1], 6),
                 takeaway = round(100 * g9a$takeaway_drives[2] / g9a$takeaway_drives[1], 6)))
fig09a$parts$same_band_gap <- round(fig09a$parts$same_band_gap, 6)
note("Figure 9a", "Same-band gap, fourth quarter", fig09a$parts$same_band_gap[2], t9a[["Same-band gap"]][2],
     "09_check_a_score_and_clock.csv")

# ---- Correlation heat map ---------------------------------------------------
# Same variables and order as 08_figures.R
outcomes_c <- c("points", "any_score", "touchdown", "turnover")
starting_c <- c("yards_to_end_zone", "after_takeaway", "score_margin", "spread_offense", "home_offense",
                "half_seconds_left", "quarter", "drive_number", "week", "season")
vars_c <- c(outcomes_c, starting_c, "first_play_deep")
r <- cor(drives[vars_c])
labels_c <- unname(vapply(vars_c, lab, ""))
tc <- as.matrix(read.csv("output/tables/correlation_matrix.csv", check.names = FALSE, row.names = 1))[labels_c, labels_c]
stopifnot(same(r, tc, 0.00006))
pairs_c <- expand.grid(row = seq_along(vars_c), col = seq_along(vars_c))
pairs_c <- pairs_c[pairs_c$row > pairs_c$col, ]
pairs_c$r <- round(r[cbind(pairs_c$row, pairs_c$col)], 4)
stopifnot(nrow(pairs_c) == 105)
heatmap <- list(variables = data.frame(number = seq_along(vars_c), label = labels_c,
                                       section = rep(c("How the drive ended", "Known when the drive starts",
                                                       "First play of the drive"),
                                                     c(length(outcomes_c), length(starting_c), 1))),
                pairs = pairs_c)
note("Correlation heat map", "Points with yards to the end zone", pairs_c$r[pairs_c$row == 5 & pairs_c$col == 1],
     tc[5, 1], "correlation_matrix.csv")

# ---- The two models (same formulas as 09_models.R, fitted on all drives) ----
model_data <- drives
model_data$start_type <- factor(model_data$start_type, levels = c("other", "takeaway", "turnover_on_downs"))
points_model <- lm(points ~ yards_to_end_zone + spread_offense + half_seconds_left + score_margin +
                     start_type + home_offense + first_play_deep + first_play_deep:after_takeaway, data = model_data)
score_model <- lm(any_score ~ yards_to_end_zone + spread_offense + half_seconds_left + score_margin +
                    start_type + home_offense, data = model_data)
predicted <- unname(fitted(points_model)); p_hat <- unname(fitted(score_model))
fit_p <- table_csv("model_points_fit.csv"); fit_p <- setNames(fit_p$Value, fit_p$Measure)
rmse <- sqrt(mean((drives$points - predicted)^2))
stopifnot(nobs(points_model) == n, nobs(score_model) == n,
          sprintf("%.3f", rmse) == fit_p[["Root mean squared error (points)"]],
          sprintf("%.3f", max(predicted)) == fit_p[["Largest prediction (points)"]])

# Points model figures: the same up-and-down shift as 09_models.R (seed 314, at
# most 0.3 points, one per drive in file order), then 5,000 drives at random.
set.seed(314)
shift <- runif(n, -0.3, 0.3)
set.seed(314)
keep <- sort(sample.int(n, 5000))
points_sample <- list(drives_shown = length(keep), drives_in_data = n,
                      predicted = round(predicted[keep], 3), actual = drives$points[keep], shift = round(shift[keep], 3),
                      largest_prediction = round(max(predicted), 6), rmse = round(rmse, 6),
                      mean_actual = round(mean(drives$points), 6))
note("Points model", "Root mean squared error, all drives", points_sample$rmse,
     as.numeric(fit_p[["Root mean squared error (points)"]]), "model_points_fit.csv")

# Scoring model figure: bars 0.025 wide, as in 09_models.R
yes <- drives$any_score == 1
panels <- c("Drives that scored", "Drives that did not score")
edges <- seq(floor(min(p_hat) / 0.025) * 0.025, ceiling(max(p_hat) / 0.025) * 0.025 + 1e-9, by = 0.025)
bars <- do.call(rbind, lapply(1:2, function(k) {
  v <- p_hat[if (k == 1) yes else !yes]
  cnt <- tabulate(findInterval(v, edges + c(-1e-9, rep(0, length(edges) - 1))), length(edges))
  data.frame(panel = panels[k], from = round(edges, 3), to = round(edges + 0.025, 3), drives = cnt,
             percent = round(100 * cnt / length(v), 2))
}))
tsc <- table_csv("model_score_classification.csv")
said <- data.frame(panel = panels, drives = c(sum(yes), sum(!yes)),
                   predicted_yes = c(sum(p_hat >= 0.5 & yes), sum(p_hat >= 0.5 & !yes)))
said$percent_predicted_yes <- round(100 * said$predicted_yes / said$drives, 6)
stopifnot(nrow(bars) == 92, sum(bars$drives) == n, said$drives == unlist(tsc[3, 2:3]),
          said$predicted_yes == unlist(tsc[1, 2:3]))
score_bars <- list(cutoff = 0.5, bar_width = 0.025, panels = said, bars = bars)
note("Scoring model", "Drives that scored, predicted yes", said$predicted_yes[1], tsc[1, 2], "model_score_classification.csv")

# ---- Explorer ---------------------------------------------------------------
seasons <- c("All seasons", as.character(sort(unique(drives$season))))
ex_means <- do.call(rbind, lapply(seasons, function(s) {
  d <- if (s == "All seasons") drives else drives[drives$season == as.integer(s), ]
  cbind(season = s, means_by(d))
}))
ex_sum <- do.call(rbind, lapply(seasons, function(s) {
  d <- if (s == "All seasons") drives else drives[drives$season == as.integer(s), ]
  do.call(rbind, lapply(c("turnover_on_downs", "other"), function(g)
    cbind(season = s, compared_with = group_labels[[g]], same_band(d, g))))
}))
all7 <- ex_means[ex_means$season == "All seasons", ]
t10 <- table_csv("10_same_band_gap_by_season.csv"); t10 <- t10[t10$Outcome == lab("points"), ]
t10 <- rbind(cbind(season = "All seasons", t9[setdiff(names(t9), "Outcome")]),
             cbind(season = as.character(t10[[1]]), t10[setdiff(names(t10), c("NFL season", "Outcome"))]))
t10 <- t10[match(paste(ex_sum$season, ex_sum$compared_with), paste(t10$season, t10[["Takeaway compared with"]])), ]
stopifnot(nrow(ex_means) == 180, all7$drives == m7$drives, same(all7$mean, t7a[["Mean points"]]),
          tapply(ex_means$drives, ex_means$season, sum)[seasons[-1]] == as.vector(table(drives$season)),
          nrow(ex_sum) == 12, ex_sum$takeaway_drives == t10[["Takeaway drives"]],
          ex_sum$comparison_drives == t10[["Comparison drives"]], ex_sum$bands_compared == t10[["Bands compared"]],
          same(ex_sum$same_band_gap, t10[["Same-band gap"]]))
ex_means$mean <- round(ex_means$mean, 6)
ex_sum[c("takeaway_mean", "comparison_mean", "overall_gap", "same_band_gap")] <-
  round(ex_sum[c("takeaway_mean", "comparison_mean", "overall_gap", "same_band_gap")], 6)
explorer <- list(seasons = seasons, compared_with = c("Turnover on downs", "Other"), means = ex_means, summary = ex_sum)
r21 <- which(ex_sum$season == "2021" & ex_sum$compared_with == "Turnover on downs")
note("Explorer", "Same-band gap, 2021 vs turnover on downs", ex_sum$same_band_gap[r21], t10[["Same-band gap"]][r21],
     "10_same_band_gap_by_season.csv")

# ---- Write the file -----------------------------------------------------------
page <- list(
  about = list(written_by = "scripts/11_page_data.R", source = "nflverse play-by-play, 2021-2025 regular seasons",
               drives = n),
  labels = as.list(sapply(c("start_type", "yards_to_end_zone", "field_band", "points", "any_score", "season",
                            "quarter"), lab)),
  groups = lapply(names(group_labels), function(g) list(label = group_labels[[g]], color = group_colors[[group_labels[[g]]]])),
  bands = bands,
  colors = list(correlation = as.list(correlation_colors), ink = as.list(ink)),
  fig05 = fig05, fig06 = fig06, fig09 = fig09, fig07 = fig07, fig09a = fig09a, heatmap = heatmap,
  points_model = points_sample, score_model = score_bars, explorer = explorer)
out <- "output/page_data.json"
jsonlite::write_json(page, out, auto_unbox = TRUE, digits = NA, na = "null", dataframe = "rows")
back <- jsonlite::fromJSON(out)
stopifnot(back$about$drives == n, length(back$points_model$predicted) == 5000)
# No identifiers: no game ID or team code anywhere in the file, and no field named for one
text <- paste(readLines(out, warn = FALSE), collapse = "")
teams <- unique(c(drives$offense, drives$defense))
stopifnot(!any(vapply(unique(drives$game_id), grepl, TRUE, x = text, fixed = TRUE)),
          !any(vapply(paste0("\"", teams, "\""), grepl, TRUE, x = text, fixed = TRUE)),
          !grepl("\"(game_id|drive_number|offense|defense|week|player[a-z_]*)\":", text))

# ---- Write the same data into the page (Prompt 11.2) --------------------------
# docs/index.html holds the data between two marker lines. Everything between
# them is replaced with the file written above, so the page is rebuilt whenever
# the data change. "</" is written as "<\/" so the data cannot end the block
# early; JSON reads both the same way.
page_file <- "docs/index.html"
html <- readLines(page_file, warn = FALSE, encoding = "UTF-8")
begin <- grep("<!-- BEGIN PAGE DATA", html, fixed = TRUE)
end <- grep("<!-- END PAGE DATA -->", html, fixed = TRUE)
stopifnot(length(begin) == 1, length(end) == 1, end - begin >= 3,
          html[begin + 1] == '<script type="application/json" id="page-data">', html[end - 1] == "</script>")
block <- gsub("</", "<\\/", text, fixed = TRUE)
html <- c(html[seq_len(begin + 1)], block, html[(end - 1):length(html)])
con <- file(page_file, open = "wb")
writeLines(enc2utf8(html), con, sep = "\n", useBytes = TRUE)
close(con)
inside <- readLines(page_file, warn = FALSE, encoding = "UTF-8")
inside <- inside[(grep("<!-- BEGIN PAGE DATA", inside, fixed = TRUE) + 2):(grep("<!-- END PAGE DATA -->", inside, fixed = TRUE) - 2)]
stopifnot(identical(jsonlite::fromJSON(paste(inside, collapse = "\n")), back))
cat(sprintf("Wrote the data into %s (page is now %s bytes).\n", page_file, format(file.size(page_file), big.mark = ",")))

# ---- Report -------------------------------------------------------------------
records <- data.frame(
  View = c("Figure 5", "Figure 6", "Figure 9", "Figure 7", "Figure 9a", "Correlation heat map",
           "Points model figures (2)", "Scoring model figure", "Explorer"),
  Records = c(sprintf("%d boxes, %d dot positions (%s drives)", nrow(box5), nrow(dots5), format(sum(dots5$drives), big.mark = ",")),
              sprintf("%d yard lines, %d band means", nrow(s6), nrow(b6)),
              sprintf("%d gap rows", nrow(fig09)),
              sprintf("%d means, %d gaps", nrow(m7), nrow(gaps7)),
              sprintf("%d parts of the game", nrow(g9a)),
              sprintf("%d variables, %d pairs", length(vars_c), nrow(pairs_c)),
              sprintf("%s drives of %s", format(length(keep), big.mark = ","), format(n, big.mark = ",")),
              sprintf("%d bars (%d empty), 2 panels", nrow(bars), sum(bars$drives == 0)),
              sprintf("%d means (%d with no drives), %d summary rows", nrow(ex_means), sum(ex_means$drives == 0), nrow(ex_sum))))
cat(sprintf("\nSaved %s: %.1f KB (%s bytes)\n\nRecords for each view:\n", out, file.size(out) / 1024,
            format(file.size(out), big.mark = ",")))
print(records, row.names = FALSE, right = FALSE)
cat("\nOne number per view, from page_data.json and from its table:\n")
print(do.call(rbind, checks), row.names = FALSE, right = FALSE)
cat("\nAll checks against output/tables passed.\n")
