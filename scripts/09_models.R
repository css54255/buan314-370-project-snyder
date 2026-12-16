# 09_models.R
# Part 8 of the project. So far it holds only the planning step (Prompt 8.1): the
# evidence for each candidate predictor. NO MODEL IS FITTED HERE YET.
#
# It reads data/processed/drives.csv and never changes it. Labels come from
# documentation/codebook.md. Tables are saved in output/tables:
#   model_plan_evidence.csv   correlation or group averages for each candidate
#   model_plan_deep_pass.csv  the same for the first-play deep pass, split by start
#   model_plan_pairs.csv      correlations between the candidates themselves
#   model_plan_excluded.csv   columns not proposed, with the reason
#
# Usage (project folder as working directory): Rscript scripts/09_models.R
# Packages used: none.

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
