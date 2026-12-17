# 09_models.R
# Part 8 of the project: planning the two models (Prompt 8.1), the linear
# regression for points (Prompt 8.2) and the linear probability model for scoring
# (Prompt 8.3), and predictions for three cases (Prompt 8.4). Ordinary linear
# regression only, fitted on all rows of the processed data.
#
# It reads data/processed/drives.csv and never changes it. Labels come from
# documentation/codebook.md; the figure style from scripts/07_figure_style.R.
# Tables are saved in output/tables:
#   model_plan_evidence.csv    correlation or group averages for each candidate
#   model_plan_deep_pass.csv   the same for the first-play deep pass, split by start
#   model_plan_pairs.csv       correlations between the candidates themselves
#   model_plan_excluded.csv    columns not proposed, with the reason
#   model_points_estimates.csv the estimates of the points model
#   model_points_fit.csv       its equation, R-squared, error size and row counts
#   model_points_check.csv     three predictions worked out by hand
#   model_score_estimates.csv, model_score_fit.csv, model_score_check.csv: the same
#                              for the scoring model
#   model_score_classification.csv  predicted against actual, cutoff 0.5
#   model_scenarios.csv        both predictions for three cases (Prompt 8.4)
#   model_scenarios_check.csv  Case 2 worked out by hand
#   model_turnover_rates.csv   share of drives ending in a turnover, by start and first play
# Figures are saved in output/figures as PNG and PDF:
#   fig_points_predicted_actual, fig_points_errors, fig_score_probability
#
# Usage (project folder as working directory): Rscript scripts/09_models.R
# Packages used (already installed): ggplot2, ragg (figures only).

drives <- read.csv("data/processed/drives.csv", stringsAsFactors = FALSE)
out_dir <- "output/tables"

cb <- readLines("documentation/codebook.md", warn = FALSE, encoding = "UTF-8")
cb <- strsplit(cb[grepl("^\\| `", cb)], " | ", fixed = TRUE)
labels <- setNames(trimws(vapply(cb, `[`, "", 2)), gsub("[|` ]", "", vapply(cb, `[`, "", 1)))
lab <- function(v) {
  if (any(is.na(labels[v]))) stop("No codebook label for ", v)
  unname(labels[v])
}
save_table <- function(x, file, title) {
  write.csv(x, file.path(out_dir, file), row.names = FALSE, na = "")
  cat("\n==== ", title, "  [", file, "]\n", sep = "")
  print(x, row.names = FALSE, right = FALSE)
}

targets <- c("points", "any_score")
numeric_candidates <- c("yards_to_end_zone", "spread_offense", "half_seconds_left", "score_margin")
stopifnot(!anyNA(drives[c(targets, numeric_candidates, "start_type", "home_offense",
                          "after_takeaway", "first_play_deep")]))

# Averages are in points for `points` and in percent of drives for `any_score`
unit <- c(points = "points", any_score = "percentage points")
value <- function(target) if (target == "any_score") 100 * drives[[target]] else drives[[target]]

# ---- 1. Evidence for the six candidates --------------------------------------
numeric_row <- function(target, v) data.frame(
  Target = target, Candidate = v, Label = lab(v), Type = "Numeric", Group = "All drives",
  Drives = nrow(drives), Correlation = round(cor(drives[[v]], drives[[target]]), 4),
  Average = NA, Difference = NA, "Compared with" = "", Unit = "", check.names = FALSE)

group_rows <- function(target, v, groups, reference, keep = rep(TRUE, nrow(drives))) {
  y <- value(target)[keep]; g <- as.character(drives[[v]])[keep]
  avg <- vapply(names(groups), function(k) mean(y[g == k]), 0)
  data.frame(
    Target = target, Candidate = v, Label = lab(v), Type = "Categorical", Group = unname(groups),
    Drives = vapply(names(groups), function(k) sum(g == k), 0L), Correlation = NA,
    Average = round(avg, 3), Difference = ifelse(names(groups) == reference, NA, round(avg - avg[reference], 3)),
    "Compared with" = ifelse(names(groups) == reference, "", groups[reference]),
    Unit = unname(unit[target]), check.names = FALSE, row.names = NULL)
}

starts <- c(takeaway = "Takeaway", turnover_on_downs = "Turnover on downs", other = "Other")
evidence <- do.call(rbind, lapply(targets, function(t) rbind(
  do.call(rbind, lapply(numeric_candidates, function(v) numeric_row(t, v))),
  group_rows(t, "start_type", starts, "other"),
  group_rows(t, "home_offense", c("1" = "Home", "0" = "Away"), "0"))))
save_table(evidence, "model_plan_evidence.csv", "Evidence for the six candidates")

# ---- 2. First-play deep pass, all drives and split by how the drive started ---
deep <- c("1" = "Deep pass", "0" = "No deep pass")
splits <- list("All drives" = rep(TRUE, nrow(drives)),
               "After a takeaway" = drives$after_takeaway == 1,
               "All other drives" = drives$after_takeaway == 0)
deep_table <- do.call(rbind, lapply(targets, function(t) do.call(rbind, lapply(names(splits), function(s) {
  k <- splits[[s]]
  x <- group_rows(t, "first_play_deep", deep, "0", k)
  x$Correlation <- round(cor(drives$first_play_deep[k], drives[[t]][k]), 4)
  cbind(Drives_in = s, x[c("Target", "Group", "Drives", "Average", "Difference", "Unit", "Correlation")])
}))))
names(deep_table)[1] <- "Which drives"
save_table(deep_table, "model_plan_deep_pass.csv", "First-play deep pass")

# ---- 3. Are any two candidates correlated above 0.8? ---------------------------
# The groups of start_type enter as yes/no columns, since a category has no correlation
x <- data.frame(drives[numeric_candidates], home_offense = drives$home_offense,
                takeaway_start = drives$after_takeaway,
                turnover_on_downs_start = as.integer(drives$start_type == "turnover_on_downs"),
                first_play_deep = drives$first_play_deep)
m <- cor(x)
ix <- which(upper.tri(m), arr.ind = TRUE)
pairs <- data.frame(First = rownames(m)[ix[, 1]], Second = colnames(m)[ix[, 2]],
                    Correlation = round(m[ix], 4), Drives = nrow(drives),
                    "Above 0.8" = ifelse(abs(m[ix]) > 0.8, "Yes", "No"), check.names = FALSE)
pairs <- pairs[order(-abs(pairs$Correlation)), ]
save_table(pairs, "model_plan_pairs.csv", "Correlations between candidates")

# ---- 4. Columns not proposed ---------------------------------------------------
excluded <- rbind(
  c("points", "The numeric target; another version of any_score, known only after the drive"),
  c("any_score", "The yes-or-no target; another version of points, known only after the drive"),
  c("touchdown", "Another version of both targets; known only after the drive"),
  c("turnover", "Known only after the drive; a drive that scores cannot end in a turnover"),
  c("first_play_deep", "Known only after the first snap; shown separately"),
  c("after_takeaway", "Another version of start_type (its takeaway group)"),
  c("start_detail", "More detailed version of start_type; 15 labels, some with 1 or 2 drives"),
  c("field_band", "Another version of yards_to_end_zone (grouped in tens)"),
  c("quarter", "Known in time, but not in the problem statement; above 0.8 with drive_number"),
  c("drive_number", "Known in time, but not in the problem statement; above 0.8 with quarter"),
  c("season", "Known in time, but not in the problem statement"),
  c("week", "Known in time, but not in the problem statement"),
  c("offense", "Known in time, but not in the problem statement; 32 teams"),
  c("defense", "Known in time, but not in the problem statement; 32 teams"),
  c("game_id", "Identifies the row"))
cor_or_na <- function(v, t) if (is.numeric(drives[[v]])) round(cor(drives[[v]], drives[[t]]), 4) else NA
excluded <- data.frame(
  Column = excluded[, 1], Reason = excluded[, 2],
  "Correlation with points" = vapply(excluded[, 1], cor_or_na, 0, t = "points"),
  "Correlation with any_score" = vapply(excluded[, 1], cor_or_na, 0, t = "any_score"),
  Drives = nrow(drives), check.names = FALSE, row.names = NULL)
stopifnot(setequal(c(targets, numeric_candidates, "start_type", "home_offense", excluded$Column), names(drives)))
save_table(excluded, "model_plan_excluded.csv", "Columns not proposed")
cat("quarter with drive_number:", round(cor(drives$quarter, drives$drive_number), 4), "\n")

# ---- 5. Check every correlation against correlation_matrix.csv (Prompt 6.4) ----
saved <- read.csv(file.path(out_dir, "correlation_matrix.csv"), check.names = FALSE, row.names = 1)
in_matrix <- function(a, b) saved[cbind(match(lab(a), rownames(saved)), match(lab(b), names(saved)))]
ev <- evidence[evidence$Type == "Numeric", ]
all_deep <- deep_table[deep_table$`Which drives` == "All drives" & deep_table$Group == "Deep pass", ]
ex <- excluded[!is.na(excluded$`Correlation with points`), ]
p <- pairs
p[c("First", "Second")] <- lapply(p[c("First", "Second")], function(v) sub("takeaway_start", "after_takeaway", v))
p <- p[p$First != "turnover_on_downs_start" & p$Second != "turnover_on_downs_start", ]
ours <- c(ev$Correlation, all_deep$Correlation, ex$`Correlation with points`, ex$`Correlation with any_score`, p$Correlation)
theirs <- c(in_matrix(ev$Candidate, ev$Target), in_matrix(rep("first_play_deep", 2), all_deep$Target),
            in_matrix(ex$Column, rep("points", nrow(ex))), in_matrix(ex$Column, rep("any_score", nrow(ex))),
            in_matrix(p$First, p$Second))
stopifnot(!anyNA(theirs), abs(ours - theirs) < 1e-9)
cat("\nCheck passed:", length(ours), "correlations match correlation_matrix.csv\n")

# ---- 6. Points model (Prompt 8.2) ----------------------------------------------
# Categories are compared with: start_type "other", home_offense 0 (away),
# first_play_deep 0 (not deep). The last term is the product of the deep pass and
# a takeaway start. Nothing is transformed.
model_data <- drives
model_data$start_type <- factor(model_data$start_type, levels = c("other", "takeaway", "turnover_on_downs"))
points_vars <- c("points", "yards_to_end_zone", "spread_offense", "half_seconds_left", "score_margin",
                 "start_type", "home_offense", "first_play_deep", "after_takeaway")
missing_points <- colSums(is.na(model_data[points_vars]))
points_model <- lm(points ~ yards_to_end_zone + spread_offense + half_seconds_left + score_margin +
                     start_type + home_offense + first_play_deep + first_play_deep:after_takeaway,
                   data = model_data)
term_labels <- c(
  "(Intercept)" = "Constant",
  yards_to_end_zone = lab("yards_to_end_zone"), spread_offense = lab("spread_offense"),
  half_seconds_left = lab("half_seconds_left"), score_margin = lab("score_margin"),
  start_typetakeaway = "Started after a takeaway", start_typeturnover_on_downs = "Started after a turnover on downs",
  home_offense = lab("home_offense"), first_play_deep = lab("first_play_deep"),
  "first_play_deep:after_takeaway" = "Deep first pass x started after a takeaway")
compared <- c(start_typetakeaway = "Other starts", start_typeturnover_on_downs = "Other starts",
              home_offense = "Away offense", first_play_deep = "First play not a deep pass")

estimate_table <- function(model, unit) {
  s <- summary(model)$coefficients; ci <- confint(model)
  stopifnot(rownames(s) %in% names(term_labels), !anyNA(coef(model)))
  data.frame(Term = rownames(s), Label = unname(term_labels[rownames(s)]),
             "Compared with" = ifelse(is.na(compared[rownames(s)]), "", compared[rownames(s)]),
             Estimate = signif(s[, 1], 6), "Standard error" = signif(s[, 2], 4),
             "95% low" = signif(ci[, 1], 4), "95% high" = signif(ci[, 2], 4),
             "p-value" = signif(s[, 4], 3), Unit = unit, Drives = nobs(model),
             check.names = FALSE, row.names = NULL)
}
est <- estimate_table(points_model, "points")
save_table(est, "model_points_estimates.csv", "Points model: estimates")

# The equation as it will be printed: 4 decimals, 6 for seconds (a very small slope)
rounded <- function(model, d = 4) {
  b <- coef(model)
  round(b, ifelse(names(b) == "half_seconds_left", d + 2, d))
}
as_text <- function(name, x, d) sprintf(paste0("%.", if (name == "half_seconds_left") d + 2 else d, "f"), x)
equation <- function(model, target, d = 4) {
  b <- rounded(model, d)
  parts <- vapply(names(b)[-1], function(k)
    paste0(if (b[k] < 0) " - " else " + ", as_text(k, abs(b[k]), d), " x [", term_labels[k], "]"), "")
  paste0("Predicted ", target, " = ", as_text("", b[1], d), paste(parts, collapse = ""))
}
predicted <- fitted(points_model)
error <- model_data$points - predicted          # actual minus predicted
rmse <- sqrt(mean(error^2))
fit <- data.frame(
  Measure = c("Fitted equation", "R-squared", "Root mean squared error (points)", "Drives used",
              "Drives left out for missing values", "Smallest prediction (points)", "Largest prediction (points)",
              "Mean actual points", "Standard deviation of actual points"),
  Value = c(equation(points_model, "points"), sprintf("%.4f", summary(points_model)$r.squared), sprintf("%.3f", rmse),
            nobs(points_model), nrow(model_data) - nobs(points_model),
            sprintf("%.3f", c(min(predicted), max(predicted), mean(model_data$points), sd(model_data$points)))))
write.csv(fit, file.path(out_dir, "model_points_fit.csv"), row.names = FALSE)
cat("\n==== Points model: fit  [model_points_fit.csv]\n")
for (i in seq_len(nrow(fit))) cat(fit$Measure[i], ": ", fit$Value[i], "\n", sep = "")
cat("Missing values by variable:\n"); print(missing_points)
stopifnot(nobs(points_model) == nrow(drives), sum(missing_points) == 0,
          abs(mean(predicted) - mean(drives$points)) < 1e-8)

# Check: three drives worked out by hand from the rounded equation. One per start
# group, drawn at random; the takeaway drive must have opened with a deep pass.
set.seed(314)
pick <- function(keep) { i <- which(keep); i[sample.int(length(i), 1)] }
rows <- c(pick(drives$start_type == "takeaway" & drives$first_play_deep == 1),
          pick(drives$start_type == "turnover_on_downs"), pick(drives$start_type == "other"))
hand_check <- function(model, actual, actual_name, d, file, title) {
  b <- rounded(model, d); X <- model.matrix(model)
  by_hand <- vapply(rows, function(i) sum(X[i, ] * b), 0)
  script <- unname(fitted(model)[rows])
  check <- do.call(rbind, lapply(seq_along(rows), function(j) {
    x <- X[rows[j], ]
    data.frame(Case = j, Game = drives$game_id[rows[j]], Drive = drives$drive_number[rows[j]],
               Term = unname(term_labels[names(b)]), Value = unname(x), Slope = unname(b),
               "Value x slope" = round(unname(x * b), d), "Sum by hand" = round(by_hand[j], d - 1),
               "Script's prediction" = round(script[j], d - 1), Actual = actual[rows[j]], check.names = FALSE)
  }))
  names(check)[ncol(check)] <- actual_name
  save_table(check, file, title)
  stopifnot(abs(by_hand - script) < 0.01)
}
hand_check(points_model, drives$points, "Actual points", 4, "model_points_check.csv",
           "Points model: three predictions by hand")

# ---- 7. Figures for the points model --------------------------------------------
style_only <- TRUE
source("scripts/07_figure_style.R")
comma <- function(x) format(x, big.mark = ",", trim = TRUE)
wrap <- function(s, width) paste(strwrap(s, width), collapse = "\n")
save_figure <- function(plot, name, height) {
  save_safely(file.path("output/figures", paste0(name, ".png")), plot, width = 6.5, height = height,
         dpi = 300, device = ragg::agg_png)
  save_safely(file.path("output/figures", paste0(name, ".pdf")), plot, width = 6.5, height = height, device = cairo_pdf)
  cat("Saved output/figures/", name, ".png and .pdf\n", sep = "")
}
source_note <- sprintf("Source: nflverse play-by-play, 2021-2025 regular seasons. %s drives.", comma(nrow(drives)))

# Points takes five values, so dots would pile up on five lines. Each dot is moved
# up or down at random by at most 0.3 points and drawn faintly. Only the picture is
# affected; the model and every number use the true values.
spread <- 0.3
set.seed(314)
dots <- data.frame(predicted = predicted, shown = drives$points + runif(nrow(drives), -spread, spread))
dots$error_shown <- dots$shown - dots$predicted
x_scale <- function(high) scale_x_continuous(limits = c(-0.6, high), breaks = 0:8, expand = c(0, 0))
spread_note <- sprintf(paste("Each faint dot is one drive, moved up or down at random by at most %.1f points so that",
                             "overlapping dots can be seen; darker areas hold more drives."), spread)

# The numbers typed in the titles of the two points figures
stopifnot(sprintf("%.1f", max(predicted)) == "5.8", all(predicted[drives$touchdown == 1] < drives$points[drives$touchdown == 1]),
          sprintf("%.2f", c(rmse, mean(drives$points))) == c("2.76", "2.06"))

fig_pa <- ggplot(dots, aes(predicted, shown)) +
  geom_point(shape = 16, size = 0.5, alpha = 0.12, color = "#3A3A3A") +
  geom_abline(slope = 1, intercept = 0, color = ink[["text"]], linewidth = 0.7, linetype = "dashed") +
  annotate("text", x = 5.5, y = 5.0, label = "Predicted = actual", hjust = 0, size = 3.5, color = ink[["text"]]) +
  x_scale(8.4) + scale_y_continuous(limits = c(-0.6, 8.4), breaks = c(0, 3, 6, 7, 8), expand = c(0, 0)) +
  coord_fixed() +
  labs(title = wrap(paste("The points model never predicts more than 5.8 points,",
                          "so it falls short on every touchdown drive"), 62),
       x = "Predicted points on the drive",
       y = "Actual points on the drive",
       caption = paste0(wrap(spread_note, 92), "\n", source_note)) +
  theme_project()
save_figure(fig_pa, "fig_points_predicted_actual", 6.9)

fig_err <- ggplot(dots, aes(predicted, error_shown)) +
  geom_point(shape = 16, size = 0.5, alpha = 0.12, color = "#3A3A3A") +
  geom_hline(yintercept = 0, color = ink[["text"]], linewidth = 0.7, linetype = "dashed") +
  x_scale(6.2) + scale_y_continuous(breaks = seq(-8, 8, 2)) +
  labs(title = wrap(paste("The points model's typical miss is 2.76 points,",
                          "more than the 2.06 points an average drive scores"), 62),
       x = "Predicted points on the drive",
       y = "Error (actual minus predicted points)",
       caption = paste0(wrap(paste(spread_note, "The five bands are the five possible results (0, 3, 6, 7, 8).",
                                   "Dots above the dashed line scored more than predicted."), 92), "\n", source_note)) +
  theme_project()
save_figure(fig_err, "fig_points_errors", 5.4)

# ---- 8. Scoring model: linear probability model (Prompt 8.3) ---------------------
# The target any_score (1 = touchdown or field goal, 0 = neither) was made in
# cleaning. Same comparison groups as the points model; predictions are not capped.
cutoff <- 0.5
coding <- paste(unlist(cb[vapply(cb, function(x) grepl("`any_score`", x[1], fixed = TRUE), TRUE)]), collapse = " ")
stopifnot(grepl("1 = the drive ended in a touchdown or field goal", coding, fixed = TRUE),
          drives$any_score %in% 0:1, drives$any_score == as.integer(drives$points > 0))
cat("\nCoding of any_score found in the codebook, and it matches the data.\n")

missing_score <- colSums(is.na(model_data[c("any_score", numeric_candidates, "start_type", "home_offense")]))
score_model <- lm(any_score ~ yards_to_end_zone + spread_offense + half_seconds_left + score_margin +
                    start_type + home_offense, data = model_data)
est2 <- estimate_table(score_model, "probability")
est2 <- cbind(est2[1:4], "Estimate (percentage points)" = signif(100 * coef(score_model), 6), est2[5:ncol(est2)])
save_table(est2, "model_score_estimates.csv", "Scoring model: estimates")

p_hat <- fitted(score_model)
yes <- drives$any_score == 1; said_yes <- p_hat >= cutoff
n <- nrow(drives); pct <- function(k, of = n) sprintf("%.2f%%", 100 * k / of)
tab <- data.frame(Predicted = c("Yes (0.5 or more)", "No (below 0.5)", "Total"),
                  "Actual yes" = c(sum(said_yes & yes), sum(!said_yes & yes), sum(yes)),
                  "Actual no" = c(sum(said_yes & !yes), sum(!said_yes & !yes), sum(!yes)),
                  Total = c(sum(said_yes), sum(!said_yes), n), check.names = FALSE)
save_table(tab, "model_score_classification.csv", "Scoring model: predicted against actual")
below <- sum(p_hat < 0); above <- sum(p_hat > 1); right <- sum(said_yes == yes)
fit2 <- data.frame(
  Measure = c("Fitted equation", "R-squared", "Drives used", "Drives left out for missing values",
              "Smallest predicted probability", "Largest predicted probability",
              "Predictions below 0", "Predictions above 1", "Predictions below 0 or above 1",
              "Classified correctly (cutoff 0.5)", "Correct by always guessing the more common category (no score)",
              "Share of yes drives in the data", "Average predicted probability"),
  Value = c(equation(score_model, "probability of a score", 5), sprintf("%.4f", summary(score_model)$r.squared),
            nobs(score_model), n - nobs(score_model), sprintf("%.4f", c(min(p_hat), max(p_hat))),
            sprintf("%d (%s)", c(below, above, below + above), pct(c(below, above, below + above))),
            sprintf("%d of %d (%s)", c(right, max(sum(yes), sum(!yes))), n, pct(c(right, max(sum(yes), sum(!yes))))),
            sprintf("%.6f", c(mean(yes), mean(p_hat)))))
write.csv(fit2, file.path(out_dir, "model_score_fit.csv"), row.names = FALSE)
cat("\n==== Scoring model: fit  [model_score_fit.csv]\n")
for (i in seq_len(nrow(fit2))) cat(fit2$Measure[i], ": ", fit2$Value[i], "\n", sep = "")
cat("Missing values by variable:\n"); print(missing_score)
stopifnot(nobs(score_model) == n, abs(mean(p_hat) - mean(yes)) < 1e-8, sum(yes) < sum(!yes),
          tab$Total[3] == n, right == tab[1, 2] + tab[2, 3])
hand_check(score_model, drives$any_score, "Actual score (1 = yes)", 5, "model_score_check.csv",
           "Scoring model: three predictions by hand")

# Figure: the predictions for the two groups in separate panels. Bars are shares of
# each panel's drives, since the groups differ in size.
panel <- sprintf("%s (%s drives)", c("Drives that scored", "Drives that did not score"), comma(c(sum(yes), sum(!yes))))
h <- do.call(rbind, lapply(1:2, function(k) {
  v <- p_hat[if (k == 1) yes else !yes]
  edges <- seq(floor(min(p_hat) / 0.025) * 0.025, ceiling(max(p_hat) / 0.025) * 0.025 + 1e-9, by = 0.025)
  bin <- findInterval(v, edges + c(-1e-9, rep(0, length(edges) - 1)))
  cnt <- tabulate(bin, length(edges))
  data.frame(panel = panel[k], mid = edges + 0.0125, drives = cnt, share = 100 * cnt / length(v))
}))
h$panel <- factor(h$panel, levels = panel)
stopifnot(sum(h$drives) == n,
          sum(h$drives[h$mid > cutoff]) == sum(said_yes))
said <- data.frame(panel = factor(panel, levels = panel),
                   label = sprintf("%s predicted yes\n(%.1f%%)", comma(tab[1, 2:3]), 100 * unlist(tab[1, 2:3]) / unlist(tab[3, 2:3])))
cat("\nNumbers behind the figure:\n"); print(h[h$drives > 0, ], row.names = FALSE, digits = 3); print(said)
stopifnot(sprintf("%.1f", 100 * unlist(tab[1, 2:3]) / unlist(tab[3, 2:3])) == c("24.9", "9.0"))   # typed in the title
fig_score <- ggplot(h, aes(mid, share)) +
  geom_col(width = 0.0235, fill = "#A8A8A8") +
  geom_vline(xintercept = cutoff, color = ink[["text"]], linewidth = 0.7, linetype = "dashed") +
  geom_text(data = said, aes(x = 0.53, y = Inf, label = label), hjust = 0, vjust = 1.15, size = 3.7,
            lineheight = 0.95, color = ink[["text"]]) +
  facet_wrap(~panel, ncol = 1) +
  scale_x_continuous(breaks = seq(-0.2, 1, 0.1)) + scale_y_continuous(expand = expansion(mult = c(0, 0.22))) +
  labs(title = wrap(paste("The scoring model predicted a score for 24.9% of the drives that scored,",
                          "compared with 9.0% of the drives that did not"), 62),
       x = "Predicted probability of a touchdown or field goal",
       y = "Percent of the panel's drives",
       caption = paste0(wrap(paste("Each bar covers 0.025 of probability. The dashed line is the 0.5 cutoff: drives at or",
                                   "to the right of it are predicted to score."), 92), "\n", source_note)) +
  theme_project() + theme(strip.text = element_text(hjust = 0), panel.grid.major.x = element_blank())
save_figure(fig_score, "fig_score_probability", 5.8)

# ---- 9. Predictions for three cases (Prompt 8.4) ---------------------------------
cases <- data.frame(
  Case = c("1. Takeaway, standard call", "2. Takeaway, deep shot", "3. Ordinary drive (after a kickoff)"),
  start_type = c("takeaway", "takeaway", "other"), yards_to_end_zone = c(50, 50, 75),
  first_play_deep = c(0, 1, 0), score_margin = -4, half_seconds_left = 480, home_offense = 0, spread_offense = -3)
cases$after_takeaway <- as.integer(cases$start_type == "takeaway")
newdata <- cases
newdata$start_type <- factor(newdata$start_type, levels = levels(model_data$start_type))

# Is any value outside the range seen in the data?
check_vars <- c(numeric_candidates, "home_offense", "first_play_deep", "after_takeaway")
ranges <- vapply(check_vars, function(v) range(drives[[v]]), numeric(2))
cat("\nRange of each predictor in the data:\n"); print(ranges)
outside <- vapply(seq_len(nrow(cases)), function(i) {
  x <- unlist(cases[i, check_vars])
  bad <- check_vars[x < ranges[1, ] | x > ranges[2, ]]
  if (!cases$start_type[i] %in% drives$start_type) bad <- c(bad, "start_type")
  if (length(bad)) paste("Yes:", paste(bad, collapse = ", ")) else "No"
}, "")
scenarios <- data.frame(
  Case = cases$Case, "How the drive started" = starts[cases$start_type],
  "Yards to the end zone" = cases$yards_to_end_zone,
  "First play a deep pass" = ifelse(cases$first_play_deep == 1, "Yes", "No"),
  "Score margin" = cases$score_margin, "Seconds left in the half" = cases$half_seconds_left,
  "Home or away" = ifelse(cases$home_offense == 1, "Home", "Away"), "Pregame spread" = cases$spread_offense,
  "Predicted points" = round(predict(points_model, newdata), 3),
  "Predicted probability of a score" = round(predict(score_model, newdata), 4),
  "Any value outside the range in the data" = outside,
  Note = "The deep pass is in the points model only, not in the scoring model",
  check.names = FALSE, row.names = NULL)
save_table(scenarios, "model_scenarios.csv", "Predictions for three cases")

# Case 2 by hand from the rounded equations
case <- 2
by_hand <- do.call(rbind, lapply(list(list("Points", points_model, 4), list("Probability of a score", score_model, 5)), function(k) {
  b <- rounded(k[[2]], k[[3]])
  x <- model.matrix(delete.response(terms(k[[2]])), newdata, xlev = k[[2]]$xlevels)[case, names(b)]
  script <- unname(predict(k[[2]], newdata[case, ]))
  stopifnot(abs(sum(x * b) - script) < 0.01)
  data.frame(Model = k[[1]], Case = cases$Case[case], Term = unname(term_labels[names(b)]), Value = unname(x),
             Slope = unname(b), "Value x slope" = round(unname(x * b), k[[3]]),
             "Sum by hand" = round(sum(x * b), k[[3]] - 1), "Script's prediction" = round(script, k[[3]] - 1),
             check.names = FALSE)
}))
save_table(by_hand, "model_scenarios_check.csv", "Case 2 by hand")

# ---- 10. Turnover rates for the 10% limit -------------------------------------
# Observed shares only; no model. The 95% range is the Wilson score interval,
# which stays between 0 and 1 and works for small groups.
wilson <- function(k, n, z = qnorm(0.975)) {
  p <- k / n; centre <- (p + z^2 / (2 * n)) / (1 + z^2 / n)
  half <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2)) / (1 + z^2 / n)
  cbind(centre - half, centre + half)
}
grid <- expand.grid(first_play_deep = c(1, 0), after_takeaway = c(1, 0))
rates <- do.call(rbind, lapply(seq_len(nrow(grid)), function(i) {
  keep <- drives$after_takeaway == grid$after_takeaway[i] & drives$first_play_deep == grid$first_play_deep[i]
  n_d <- sum(keep); k <- sum(drives$turnover[keep]); ci <- wilson(k, n_d)
  data.frame("How the drive started" = ifelse(grid$after_takeaway[i] == 1, "After a takeaway", "Any other way"),
             "First play" = ifelse(grid$first_play_deep[i] == 1, "Deep pass", "Not a deep pass"),
             Drives = n_d, Turnovers = k, "Turnover rate (percent)" = round(100 * k / n_d, 2),
             "95% low (percent)" = round(100 * ci[1], 2), "95% high (percent)" = round(100 * ci[2], 2),
             "Fewer than 30 drives" = ifelse(n_d < 30, "Yes", "No"), check.names = FALSE)
}))
save_table(rates, "model_turnover_rates.csv", "Turnover rates by start and first play")
dp <- read.csv(file.path(out_dir, "model_plan_deep_pass.csv"), check.names = FALSE)
dp <- dp[dp$`Which drives` != "All drives" & dp$Target == "points", ]
stopifnot(sum(rates$Drives) == nrow(drives), sum(rates$Turnovers) == sum(drives$turnover),
          rates$Drives == dp$Drives[match(paste(rates$`How the drive started`, rates$`First play`),
            paste(sub("All other drives", "Any other way", dp$`Which drives`), sub("No deep pass", "Not a deep pass", dp$Group)))])
cat("Check passed: the groups add up to", nrow(drives), "drives and match model_plan_deep_pass.csv\n")
cat("All drives:", sum(drives$turnover), "turnovers,", round(100 * mean(drives$turnover), 2), "percent\n")
