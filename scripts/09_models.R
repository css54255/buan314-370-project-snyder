# 09_models.R
# Part 8 of the project: planning the two models (Prompt 8.1) and the linear
# regression for points (Prompt 8.2). Ordinary linear regression only, fitted on
# all rows of the processed data.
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
# Figures are saved in output/figures as PNG and PDF:
#   fig_points_predicted_actual, fig_points_errors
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
rounded <- function(model) {
  b <- coef(model)
  round(b, ifelse(names(b) == "half_seconds_left", 6, 4))
}
as_text <- function(name, x) if (name == "half_seconds_left") sprintf("%.6f", x) else sprintf("%.4f", x)
equation <- function(model, target) {
  b <- rounded(model)
  parts <- vapply(names(b)[-1], function(k)
    paste0(if (b[k] < 0) " - " else " + ", as_text(k, abs(b[k])), " x [", term_labels[k], "]"), "")
  paste0("Predicted ", target, " = ", as_text("", b[1]), paste(parts, collapse = ""))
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
b <- rounded(points_model)
X <- model.matrix(points_model)
check <- do.call(rbind, lapply(seq_along(rows), function(j) {
  x <- X[rows[j], ]
  data.frame(Case = j, Game = drives$game_id[rows[j]], Drive = drives$drive_number[rows[j]],
             Term = unname(term_labels[names(b)]), Value = unname(x), Slope = unname(b),
             "Value x slope" = round(unname(x * b), 4), check.names = FALSE)
}))
totals <- data.frame(Case = seq_along(rows), start = drives$start_type[rows],
                     by_hand = round(vapply(seq_along(rows), function(j) sum(X[rows[j], ] * b), 0), 3),
                     script = round(unname(predicted[rows]), 3), actual = drives$points[rows])
check$"Sum by hand" <- totals$by_hand[check$Case]
check$"Script's prediction" <- totals$script[check$Case]
check$"Actual points" <- totals$actual[check$Case]
save_table(check, "model_points_check.csv", "Points model: three predictions by hand")
print(totals, row.names = FALSE)
stopifnot(abs(totals$by_hand - totals$script) < 0.01)

# ---- 7. Figures for the points model --------------------------------------------
style_only <- TRUE
source("scripts/07_figure_style.R")
comma <- function(x) format(x, big.mark = ",", trim = TRUE)
wrap <- function(s, width) paste(strwrap(s, width), collapse = "\n")
save_figure <- function(plot, name, height) {
  ggsave(file.path("output/figures", paste0(name, ".png")), plot, width = 6.5, height = height,
         dpi = 300, device = ragg::agg_png)
  ggsave(file.path("output/figures", paste0(name, ".pdf")), plot, width = 6.5, height = height, device = cairo_pdf)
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

fig_pa <- ggplot(dots, aes(predicted, shown)) +
  geom_point(shape = 16, size = 0.5, alpha = 0.12, color = "#3A3A3A") +
  geom_abline(slope = 1, intercept = 0, color = ink[["text"]], linewidth = 0.7, linetype = "dashed") +
  annotate("text", x = 5.5, y = 5.0, label = "Predicted = actual", hjust = 0, size = 3.5, color = ink[["text"]]) +
  x_scale(8.4) + scale_y_continuous(limits = c(-0.6, 8.4), breaks = c(0, 3, 6, 7, 8), expand = c(0, 0)) +
  coord_fixed() +
  labs(title = "PLACEHOLDER: Predicted and actual points", x = "Predicted points on the drive",
       y = "Actual points on the drive",
       caption = paste0(wrap(spread_note, 92), "\n", source_note)) +
  theme_project()
save_figure(fig_pa, "fig_points_predicted_actual", 6.9)

fig_err <- ggplot(dots, aes(predicted, error_shown)) +
  geom_point(shape = 16, size = 0.5, alpha = 0.12, color = "#3A3A3A") +
  geom_hline(yintercept = 0, color = ink[["text"]], linewidth = 0.7, linetype = "dashed") +
  x_scale(6.2) + scale_y_continuous(breaks = seq(-8, 8, 2)) +
  labs(title = "PLACEHOLDER: Prediction errors by predicted points", x = "Predicted points on the drive",
       y = "Error (actual minus predicted points)",
       caption = paste0(wrap(paste(spread_note, "The five bands are the five possible results (0, 3, 6, 7, 8).",
                                   "Dots above the dashed line scored more than predicted."), 92), "\n", source_note)) +
  theme_project()
save_figure(fig_err, "fig_points_errors", 5.4)
