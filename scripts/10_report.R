# 10_report.R
# Part 10 of the project: typesets the static report (Prompt 10.1). It turns
# Cole's draft (documentation/report_draft.md) into a LaTeX project in
# report/static for Overleaf. The words come from the draft unchanged; every
# table, equation and number added by this script is read from a file, never
# typed here.
#
# Reads:  documentation/report_draft.md, documentation/codebook.md,
#         documentation/wrangling_log.md, output/tables (model_*.csv, 07a, 08a, 10, 11, 12b),
#         output/figures (PDF)
# Writes: report/static/main.tex, report/static/sections/*.tex,
#         report/static/tables/*.tex, report/static/references.bib,
#         report/static/figures/*.pdf
#
# To change the report text, edit documentation/report_draft.md and run this
# script again: it replaces everything it writes in report/static.
# Lines starting "% NOTE FOR COLE" in the .tex files are comments for Cole; they
# do not appear in the PDF.
#
# Usage (project folder as working directory): Rscript scripts/10_report.R
# Packages used: none (base R).

draft_file <- "documentation/report_draft.md"
out <- "report/static"
for (d in file.path(out, c("sections", "tables", "figures"))) dir.create(d, recursive = TRUE, showWarnings = FALSE)

draft <- readLines(draft_file, encoding = "UTF-8", warn = FALSE)
if (any(grepl("\\", draft, fixed = TRUE))) stop("The draft contains a backslash; this script does not expect one.")
if (any(grepl("ZZ", draft, fixed = TRUE))) stop("The draft contains 'ZZ', which this script uses for placeholders.")

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
# Replace every occurrence of `from` with `to`, both taken literally
replace_fixed <- function(x, from, to) {
  vapply(x, function(s) {
    m <- gregexpr(from, s, fixed = TRUE)
    if (m[[1]][1] > 0) regmatches(s, m) <- list(rep(to, length(m[[1]])))
    s
  }, character(1), USE.NAMES = FALSE)
}
count_fixed <- function(x, from) sum(vapply(gregexpr(from, x, fixed = TRUE), function(m) sum(m > 0), numeric(1)))
# Replace one occurrence in the draft; stop unless it is there exactly once
replace_once <- function(lines, from, to) {
  n <- count_fixed(lines, from)
  if (n != 1) stop("Expected exactly one '", from, "' in the draft, found ", n)
  replace_fixed(lines, from, to)
}
tex_escape <- function(s) {
  s <- gsub("([&%$#_{}])", "\\\\\\1", s, perl = TRUE)
  s <- gsub("~", "\\\\textasciitilde{}", s, perl = TRUE)
  gsub("\\^", "\\\\textasciicircum{}", s, perl = TRUE)
}
# Markdown text of one paragraph, list item or table cell -> LaTeX
md_inline <- function(s) {
  keep <- character(0)
  stash <- function(value) { keep[length(keep) + 1] <<- value; sprintf("ZZKEEP%dZZ", length(keep)) }
  repeat {                                                    # web addresses
    m <- regexpr("https?://[^ )]+", s, perl = TRUE)
    if (m < 0) break
    u <- sub("[.,;]+$", "", regmatches(s, m))
    s <- sub(u, stash(paste0("\\url{", u, "}")), s, fixed = TRUE)
  }
  repeat {                                                    # `code` -> typewriter
    m <- regexpr("`[^`]+`", s, perl = TRUE)
    if (m < 0) break
    v <- regmatches(s, m)
    code <- replace_fixed(tex_escape(gsub("`", "", v)), "\\_", "\\_\\allowbreak{}")   # long names may break after _
    s <- sub(v, stash(paste0("\\texttt{", code, "}")), s, fixed = TRUE)
  }
  s <- replace_fixed(s, "R^2", stash("$R^2$"))
  s <- tex_escape(s)
  s <- gsub("\\*\\*(.+?)\\*\\*", "\\\\textbf{\\1}", s, perl = TRUE)
  s <- gsub("\\*(.+?)\\*", "\\\\textit{\\1}", s, perl = TRUE)
  s <- gsub("\"(.+?)\"", "``\\1''", s, perl = TRUE)
  s <- gsub("(^|[ (])-([0-9])", "\\1$-$\\2", s, perl = TRUE)  # minus signs
  for (k in rev(seq_along(keep))) s <- replace_fixed(s, sprintf("ZZKEEP%dZZ", k), keep[k])
  s
}
fmt_num <- function(x, digits = 4) {
  v <- trimws(formatC(signif(x, digits), digits = digits, format = "fg", flag = "#"))
  v <- sub("\\.$", "", v)
  sub("^-", "$-$", v)
}
fmt_p <- function(p) ifelse(p < 0.001, "$<$0.001", formatC(p, digits = 3, format = "f"))
fmt_count <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
fmt_value <- function(v) vapply(v, function(x) if (grepl("^[0-9]{4,}$", x)) fmt_count(as.numeric(x)) else md_inline(x), "",
                                USE.NAMES = FALSE)
md_table <- function(lines) {
  rows <- lines[grepl("^\\|", lines) & !grepl("^\\|[-| ]+\\|$", lines)]
  cells <- lapply(rows, function(l) strsplit(sub(" ?\\|$", "", sub("^\\| ?", "", l)), " | ", fixed = TRUE)[[1]])
  if (any(lengths(cells) != length(cells[[1]]))) stop("A markdown table row has the wrong number of cells")
  m <- do.call(rbind, cells[-1]); colnames(m) <- cells[[1]]; m
}
tex_rows <- function(m) paste0(apply(m, 1, paste, collapse = " & "), r"( \\)")
write_tex <- function(path, lines) writeLines(enc2utf8(lines), file.path(out, path), useBytes = TRUE)
ref_text <- character(0)   # placeholder -> LaTeX reference, filled below

# ---------------------------------------------------------------------------
# Figures: the [FIGURE: ...] markers, in order, give the numbers Cole used
# ---------------------------------------------------------------------------
fig_at <- grep("^\\[FIGURE: ", draft)
figs <- data.frame(
  file  = sub("^\\[FIGURE: output/figures/([^ ]+)\\.png \\|.*$", "\\1", draft[fig_at]),
  title = sub("^.*\\| Title: \"(.*)\"\\]$", "\\1", draft[fig_at]), stringsAsFactors = FALSE)
figs$label <- paste0("fig:", gsub("_", "-", figs$file))
for (f in figs$file) {
  src <- file.path("output/figures", paste0(f, ".pdf"))
  if (!file.exists(src)) stop("Missing figure: ", src)
  file.copy(src, file.path(out, "figures", paste0(f, ".pdf")), overwrite = TRUE, copy.date = TRUE)
}
ref_text[sprintf("ZZFIG%dZZ", seq_len(nrow(figs)))] <- sprintf("~\\ref{%s}", figs$label)  # the tilde keeps "Figure" and its number together
draft[-fig_at] <- gsub("Figures ([0-9]+) and ([0-9]+)", "FiguresZZFIG\\1ZZ andZZFIG\\2ZZ", draft[-fig_at], perl = TRUE)
draft[-fig_at] <- gsub("Figure ([0-9]+)", "FigureZZFIG\\1ZZ", draft[-fig_at], perl = TRUE)
used <- as.integer(unlist(regmatches(draft, gregexpr("(?<=ZZFIG)[0-9]+(?=ZZ)", draft, perl = TRUE))))
if (any(used > nrow(figs))) stop("The draft refers to a figure number that has no figure marker")

# ---------------------------------------------------------------------------
# Table references: where Cole names a table, or gives results a table holds
# ---------------------------------------------------------------------------
tabs <- c(ZZTABKEYZZ = "tab:key-variables", ZZTABPOINTSZZ = "tab:points-model", ZZTABSCOREZZ = "tab:score-model",
          ZZTABCLASSZZ = "tab:classification", ZZTABCASESZZ = "tab:cases",
          ZZTABBANDZZ = "tab:bands", ZZTABSEASONZZ = "tab:seasons", ZZTABCHECKSZZ = "tab:checks")
ref_text[names(tabs)] <- sprintf("Table~\\ref{%s}", tabs)
draft <- replace_once(draft, "Table 1 lists", "ZZTABKEYZZ lists")
# Sub-questions 7-12 name their tables in words ("The band table ..."); each phrase must be there the stated number of times
replace_n <- function(lines, from, to, n) {
  if (count_fixed(lines, from) != n) stop("Expected ", n, " of '", from, "' in the draft, found ", count_fixed(lines, from))
  replace_fixed(lines, from, to)
}
draft <- replace_n(draft, "The band table", "ZZTABBANDZZ", 2)
draft <- replace_n(draft, "The season table", "ZZTABSEASONZZ", 1)
draft <- replace_n(draft, "The checks table", "ZZTABCHECKSZZ", 2)
draft <- replace_once(draft, "0.0410 fewer points, holding the other predictors fixed.",
                      "0.0410 fewer points, holding the other predictors fixed (ZZTABPOINTSZZ).")
draft <- replace_once(draft, "0.782 fewer percentage points in the probability of scoring, holding all other predictors fixed.",
                      "0.782 fewer percentage points in the probability of scoring, holding all other predictors fixed (ZZTABSCOREZZ).")
draft <- replace_once(draft, "(see the classification table)", "(see the classification table, ZZTABCLASSZZ)")
draft <- replace_once(draft, "which is a difference of 1.16 points.", "which is a difference of 1.16 points (ZZTABCASESZZ).")

# "Appendix A" (B, C) in the text become cross-references to the appendices
app_labels <- c(A = "app:codebook", B = "app:wrangling_log", C = "app:ai_use_statement")
body_lines <- !grepl("^#", draft)
draft[body_lines] <- gsub("Appendix ([A-C])\\b", "AppendixZZAPP\\1ZZ", draft[body_lines], perl = TRUE)
ref_text[sprintf("ZZAPP%sZZ", names(app_labels))] <- sprintf("~\\ref{%s}", app_labels)

# Comments for Cole, placed above the paragraph that contains the text
# (name = text to find, value = the comment). The earlier three were settled on 2026-12-17.
notes <- setNames(character(0), character(0))
notes_used <- setNames(rep(FALSE, length(notes)), names(notes))

# Tables placed after a heading or after the paragraph that contains a phrase
after_heading <- c("5.1 Points model" = "\\input{tables/points_model}", "5.2 Scoring model" = "\\input{tables/score_model}")
after_paragraph <- c("ZZTABCLASSZZ" = "\\input{tables/classification}", "ZZTABCASESZZ" = "\\input{tables/cases}",
                     "ZZTABBANDZZ" = "\\input{tables/bands}", "ZZTABSEASONZZ" = "\\input{tables/seasons}",
                     "ZZTABCHECKSZZ" = "\\input{tables/checks}")
hooks_used <- setNames(rep(FALSE, length(after_heading) + length(after_paragraph)), c(names(after_heading), names(after_paragraph)))

# ---------------------------------------------------------------------------
# Draft body -> LaTeX
# ---------------------------------------------------------------------------
is_struct <- function(l) l == "" | grepl("^(### |\\[FIGURE: |\\[TABLE 1: |- |[0-9]+\\. )", l)
convert_body <- function(lines) {
  res <- character(0); i <- 1; n <- length(lines)
  while (i <= n) {
    l <- lines[i]
    if (l == "") { i <- i + 1; next }
    if (grepl("^### ", l)) {
      h <- sub("^### ", "", l)
      res <- c(res, "", if (grepl("^[0-9]+\\.[0-9]+ ", h)) paste0("\\subsection{", md_inline(sub("^[0-9]+\\.[0-9]+ ", "", h)), "}")
               else paste0("\\subsection*{", md_inline(h), "}"))
      for (p in names(after_heading)) if (startsWith(h, p)) { res <- c(res, after_heading[[p]]); hooks_used[p] <<- TRUE }
      i <- i + 1; next
    }
    if (grepl("^\\[FIGURE: ", l)) {
      k <- match(i, seq_along(lines)); f <- figs[figs$file == sub("^\\[FIGURE: output/figures/([^ ]+)\\.png.*$", "\\1", l), ]
      res <- c(res, "", r"(\begin{figure}[htbp])", r"(\centering)",
               sprintf(r"(\includegraphics[width=\linewidth,height=0.42\textheight,keepaspectratio]{figures/%s.pdf})", f$file),
               sprintf(r"(\caption{%s})", md_inline(f$title)), sprintf(r"(\label{%s})", f$label), r"(\end{figure})")
      i <- i + 1; next
    }
    if (grepl("^\\[TABLE 1: ", l)) { res <- c(res, "", "\\input{tables/key_variables}"); i <- i + 1; next }
    if (grepl("^- ", l)) {
      j <- i; while (j <= n && grepl("^- ", lines[j])) j <- j + 1
      res <- c(res, "", r"(\begin{itemize})", paste0(r"(  \item )", vapply(sub("^- ", "", lines[i:(j - 1)]), md_inline, "")), r"(\end{itemize})")
      i <- j; next
    }
    if (grepl("^[0-9]+\\. ", l)) {
      j <- i; while (j <= n && grepl("^[0-9]+\\. ", lines[j])) j <- j + 1
      nums <- as.integer(sub("^([0-9]+)\\..*$", "\\1", lines[i:(j - 1)]))
      if (any(diff(nums) != 1)) stop("Numbered sentences are not in order near: ", l)
      res <- c(res, "", sprintf(r"(\begin{enumerate}[start=%d])", nums[1]),
               paste0(r"(  \item )", vapply(sub("^[0-9]+\\. ", "", lines[i:(j - 1)]), md_inline, "")), r"(\end{enumerate})")
      i <- j; next
    }
    j <- i; while (j <= n && !is_struct(lines[j])) j <- j + 1
    text <- paste(lines[i:(j - 1)], collapse = " ")
    res <- c(res, "")
    for (a in names(notes)) if (grepl(a, text, fixed = TRUE)) { res <- c(res, paste("% NOTE FOR COLE:", notes[[a]])); notes_used[a] <<- TRUE }
    res <- c(res, md_inline(text))
    # a table goes after the first paragraph that names it
    for (a in names(after_paragraph)) if (grepl(a, text, fixed = TRUE) && !hooks_used[a]) { res <- c(res, "", after_paragraph[[a]]); hooks_used[a] <<- TRUE }
    i <- j
  }
  res
}

# ---------------------------------------------------------------------------
# Split the draft into its sections
# ---------------------------------------------------------------------------
heads <- grep("^## ", draft)
sec_name <- sub("^## ", "", draft[heads])
sec_body <- lapply(seq_along(heads), function(k) {
  last <- if (k < length(heads)) heads[k + 1] - 1 else length(draft)
  if (heads[k] + 1 > last) character(0) else draft[(heads[k] + 1):last]
})
names(sec_body) <- sec_name
needed <- c("Title page", "Executive summary", "References")
if (!all(needed %in% sec_name)) stop("The draft is missing: ", paste(setdiff(needed, sec_name), collapse = ", "))

# Title page: "title, name, course, date, repository address", then other lines
# (the date may itself contain a comma, so it is everything between course and address)
tp <- sec_body[["Title page"]]; tp <- tp[tp != ""]
p <- strsplit(tp[1], ", ", fixed = TRUE)[[1]]
if (length(p) < 5 || !grepl("^https?://", p[length(p)])) stop("Title page line should be: title, name, course, date, repository address")
parts <- c(title = p[1], author = p[2], course = p[3], date = paste(p[4:(length(p) - 1)], collapse = ", "), repository = p[length(p)])
title_extra <- vapply(tp[-1], md_inline, "", USE.NAMES = FALSE)

# References -> references.bib
refs <- sec_body[["References"]]; refs <- refs[refs != ""]
bib <- character(0)
for (r in refs) {
  m <- regmatches(r, regexec("^(.+?) \\(([0-9]{4})\\)\\. \\*(.+?)\\*\\.? ?(.*)$", r))[[1]]
  if (length(m) != 5) stop("Could not read the reference: ", r)
  authors <- paste(vapply(strsplit(m[2], ", ", fixed = TRUE)[[1]], function(a) {
    w <- strsplit(a, " ", fixed = TRUE)[[1]]; paste0(paste(w[-length(w)], collapse = " "), ", ", w[length(w)], ".")
  }, ""), collapse = " and ")
  key <- paste0(tolower(sub(",.*$", "", authors)), m[3], letters[length(bib) + 1])
  bib <- c(bib, sprintf("@misc{%s,\n  author = {%s},\n  title  = {{%s}},\n  year   = {%s},\n  note   = {%s}\n}\n",
                        key, authors, tex_escape(sub("\\.$", "", m[4])), m[3], md_inline(sub("^[ .]+", "", m[5]))))
}
writeLines(enc2utf8(bib), file.path(out, "references.bib"), useBytes = TRUE)

# ---------------------------------------------------------------------------
# Tables built from the project's files
# ---------------------------------------------------------------------------
float_table <- function(label, caption, spec, header, rows, extra = character(0), size = "\\small") {
  c(r"(\begin{table}[htbp])", r"(\centering)", size, r"(\setlength{\tabcolsep}{4pt})",
    sprintf(r"(\caption{%s})", caption), sprintf(r"(\label{%s})", label),
    sprintf(r"(\begin{tabular}{%s})", spec), r"(\toprule)", header, r"(\midrule)", rows, extra,
    r"(\bottomrule)", r"(\end{tabular})", r"(\end{table})")
}
header_row <- function(h) paste0(paste(vapply(h, md_inline, ""), collapse = " & "), r"( \\)")

# Table 1: key variables, from the codebook
cb_lines <- readLines("documentation/codebook.md", encoding = "UTF-8", warn = FALSE)
cut_at <- grep("^## Meanings", cb_lines)
cb <- md_table(cb_lines[1:(cut_at - 1)])
cb_names <- gsub("`", "", cb[, "Name"])
key_vars <- strsplit(sub("^.*codebook\\.md: (.*)\\]$", "\\1", grep("^\\[TABLE 1: ", draft, value = TRUE)), ", ", fixed = TRUE)[[1]]
if (!all(key_vars %in% cb_names)) stop("Table 1 names a variable not in the codebook: ", paste(setdiff(key_vars, cb_names), collapse = ", "))
kv <- cb[match(key_vars, cb_names), c("Name", "Label", "Units", "Allowed values")]
write_tex("tables/key_variables.tex", float_table(
  "tab:key-variables", r"(Key variables in the processed data, one row per drive. Full definitions are in the codebook (Appendix~\ref{app:codebook}).)",
  "L{3.2cm}L{4.4cm}L{1.9cm}L{5.8cm}", header_row(colnames(kv)), tex_rows(apply(kv, c(1, 2), md_inline))))

# Model tables
model_table <- function(est_file, fit_file, label, title, scale = 1, est_col = "Estimate") {
  est <- read.csv(file.path("output/tables", est_file), check.names = FALSE, stringsAsFactors = FALSE)
  fit <- read.csv(file.path("output/tables", fit_file), check.names = FALSE, stringsAsFactors = FALSE)
  unit <- unique(est$Unit)
  rows <- cbind(vapply(est$Label, md_inline, ""), vapply(est$`Compared with`, md_inline, ""),
                fmt_num(est[[est_col]]), fmt_num(scale * est$`Standard error`),
                fmt_num(scale * est$`95% low`), fmt_num(scale * est$`95% high`), fmt_p(est$`p-value`))
  eq <- fit$Value[fit$Measure == "Fitted equation"]
  other <- fit[fit$Measure != "Fitted equation", ]
  fit_text <- paste(paste0(vapply(other$Measure, md_inline, ""), ": ", fmt_value(other$Value)), collapse = "; ")
  float_table(label, sprintf("%s: estimates (in %s) and fit", title, if (scale == 100) "percentage points" else unit),
              "L{4.3cm}L{2.2cm}R{1.5cm}R{1.5cm}R{1.5cm}R{1.5cm}R{1.4cm}",
              header_row(c("Term", "Compared with", "Estimate", "Standard error", "95% low", "95% high", "p-value")),
              tex_rows(rows),
              c(r"(\midrule)", sprintf(r"(\multicolumn{7}{L{15.6cm}}{\textbf{Fit.} %s} \\)", fit_text),
                sprintf(r"(\multicolumn{7}{L{15.6cm}}{\textbf{Fitted equation.} %s} \\)", replace_fixed(md_inline(eq), " - ", " $-$ "))), size = "\\footnotesize")
}
write_tex("tables/points_model.tex", model_table("model_points_estimates.csv", "model_points_fit.csv", "tab:points-model", "Points model"))
write_tex("tables/score_model.tex", model_table("model_score_estimates.csv", "model_score_fit.csv", "tab:score-model",
                                                 "Scoring model (linear probability model)", scale = 100,
                                                 est_col = "Estimate (percentage points)"))

cls <- read.csv("output/tables/model_score_classification.csv", check.names = FALSE, stringsAsFactors = FALSE)
cls_rows <- cbind(vapply(cls[[1]], md_inline, ""), apply(as.matrix(cls[, -1]), c(1, 2), fmt_count))
write_tex("tables/classification.tex", float_table(
  "tab:classification", "Scoring model: predicted against actual result of each drive",
  "L{4cm}R{2.2cm}R{2.2cm}R{2.2cm}", header_row(names(cls)), tex_rows(cls_rows)))

sc <- read.csv("output/tables/model_scenarios.csv", check.names = FALSE, stringsAsFactors = FALSE)
sc_note <- unique(sc$Note)
sc_t <- t(as.matrix(sc[, setdiff(names(sc), c("Case", "Note"))]))
sc_rows <- cbind(vapply(rownames(sc_t), md_inline, ""), apply(sc_t, c(1, 2), function(v) md_inline(trimws(v))))
write_tex("tables/cases.tex", float_table(
  "tab:cases", paste0("Predictions from both models for the three cases. ", if (length(sc_note) == 1) md_inline(paste0(sc_note, ".")) else ""),
  "L{5.2cm}L{3.2cm}L{3.2cm}L{3.2cm}", header_row(c("", sc$Case)), tex_rows(sc_rows)))

# Tables for sub-questions 7-12, from the summary tables of scripts 07 and 08
fmt_fixed <- function(x, d) sub("^-", "$-$", formatC(x + sign(x) * 1e-9, digits = d, format = "f"))   # halves round away from zero, as in the text
grp <- c("Takeaway", "Turnover on downs", "Other")
grp_head <- r"( & \multicolumn{3}{c}{Drives} & \multicolumn{3}{c}{Mean points per drive} & \multicolumn{3}{c}{Touchdown rate (\%)} \\)"
pts <- read.csv("output/tables/07a_points_by_start_and_band.csv", check.names = FALSE, stringsAsFactors = FALSE)
tds <- read.csv("output/tables/08a_touchdown_by_start_and_band.csv", check.names = FALSE, stringsAsFactors = FALSE)
names(pts)[1:2] <- names(tds)[1:2] <- c("band", "group")
bands <- unique(pts$band)
cell <- function(d, b, g, col) d[d$band == b & d$group == g, col]
if (!identical(pts[, c("band", "group", "Drives")], tds[, c("band", "group", "Drives")])) stop("07a and 08a do not hold the same drives")
band_rows <- t(vapply(bands, function(b) c(
  b,
  vapply(grp, function(g) paste0(fmt_count(cell(pts, b, g, "Drives")), if (cell(pts, b, g, "Fewer than 30 drives") == "Yes") "*" else ""), ""),
  vapply(grp, function(g) fmt_fixed(cell(pts, b, g, "Mean points"), 3), ""),
  vapply(grp, function(g) fmt_fixed(cell(tds, b, g, "Touchdown rate (percent)"), 1), "")), character(10)))
write_tex("tables/bands.tex", float_table(
  "tab:bands", "Mean points per drive and touchdown rate by 10-yard band and start group (TA = takeaway, TOD = turnover on downs, O = Other). * Fewer than 30 drives.",
  "lrrrrrrrrr", c(grp_head, r"(\cmidrule(lr){2-4}\cmidrule(lr){5-7}\cmidrule(lr){8-10})",
                  r"(Yards to the end zone & TA & TOD & O & TA & TOD & O & TA & TOD & O \\)"),
  tex_rows(band_rows), size = "\\footnotesize"))

# Same-band gaps: one row per season, and one row per check (sub-questions 10-12)
gap_head <- c(r"( & & \multicolumn{2}{c}{Points gap} & \multicolumn{2}{c}{Touchdown rate gap (pp)} \\)",
              r"(\cmidrule(lr){3-4}\cmidrule(lr){5-6})")
gap_row <- function(d, key, keyval) {
  g <- function(outcome, vs) d[d[[key]] == keyval & d$Outcome == outcome & d$`Takeaway compared with` == vs, ]
  p_tod <- g("Points the offense scored on the drive", "Turnover on downs")
  c(fmt_count(p_tod$`Takeaway drives`),
    fmt_fixed(p_tod$`Same-band gap`, 3), fmt_fixed(g("Points the offense scored on the drive", "Other")$`Same-band gap`, 3),
    fmt_fixed(g("Drive ended in the offense's touchdown", "Turnover on downs")$`Same-band gap`, 2),
    fmt_fixed(g("Drive ended in the offense's touchdown", "Other")$`Same-band gap`, 2))
}
ssn <- read.csv("output/tables/10_same_band_gap_by_season.csv", check.names = FALSE, stringsAsFactors = FALSE)
season_rows <- t(vapply(unique(ssn$`NFL season`), function(s) c(s, gap_row(ssn, "NFL season", s)), character(6)))
write_tex("tables/seasons.tex", float_table(
  "tab:seasons", "Same-band gaps by season: takeaway drives minus turnover-on-downs (TOD) or Other drives in the same 10-yard band.",
  "lrrrrr", c(gap_head, r"(Season & Takeaway drives & vs TOD & vs Other & vs TOD & vs Other \\)"),
  tex_rows(season_rows), size = "\\footnotesize"))

mk <- read.csv("output/tables/11_without_muffed_kicks.csv", check.names = FALSE, stringsAsFactors = FALSE)
un <- read.csv("output/tables/12b_without_unusual_situations.csv", check.names = FALSE, stringsAsFactors = FALSE)
if (!identical(gap_row(mk, "Takeaways included", "All takeaways"), gap_row(un, "Drives included", "All drives")))
  stop("Tables 11 and 12b do not agree on the all-drives row")
check_rows <- rbind(
  c("All drives", gap_row(un, "Drives included", "All drives")),
  c("Without muffed kicks (sub-question 11)", gap_row(mk, "Takeaways included", "Without muffed kicks")),
  t(vapply(unique(un$`Drives included`)[-1], function(v)
    c(paste0(md_inline(v), " (sub-question 12)"), gap_row(un, "Drives included", v)), character(6))))
write_tex("tables/checks.tex", float_table(
  "tab:checks", "Same-band gaps when muffed-kick takeaways or drives in unusual situations are left out (TOD = turnover on downs).",
  "L{6.2cm}rrrrr", c(gap_head, r"(Drives included & Takeaway drives & vs TOD & vs Other & vs TOD & vs Other \\)"),
  tex_rows(check_rows), size = "\\footnotesize"))

# Appendix A: codebook (and the meanings of the start labels), Appendix B: wrangling log
long_table <- function(label, caption, spec, header, rows, size = "\\scriptsize") {
  ncol <- length(strsplit(spec, "}", fixed = TRUE)[[1]]) - 0
  c("{", size, r"(\setlength{\tabcolsep}{3pt})", sprintf(r"(\begin{longtable}{%s})", spec),
    sprintf(r"(\caption{%s}\label{%s} \\)", caption, label), r"(\toprule)", header, r"(\midrule)", r"(\endfirsthead)",
    r"(\toprule)", header, r"(\midrule)", r"(\endhead)", r"(\bottomrule)", r"(\endlastfoot)", rows,
    r"(\end{longtable})", "}")
}
cb_cells <- apply(cb, c(1, 2), md_inline)
meanings <- md_table(cb_lines[cut_at:length(cb_lines)])
meanings_title <- md_inline(sub("^## ", "", cb_lines[cut_at]))
codebook_tex <- c(r"(\begin{landscape})",
  long_table("tab:codebook", "Codebook: one row per variable in the processed data",
             "L{2.2cm}L{2.6cm}L{1.4cm}L{1.4cm}L{3.0cm}L{0.9cm}L{2.0cm}L{2.6cm}L{4.8cm}",
             header_row(colnames(cb)), tex_rows(cb_cells)),
  r"(\end{landscape})", "",
  long_table("tab:start-labels", meanings_title, "L{3.4cm}R{1.2cm}L{2.6cm}L{8.2cm}",
             header_row(colnames(meanings)), tex_rows(apply(meanings, c(1, 2), md_inline)), size = "\\footnotesize"))
wl <- md_table(readLines("documentation/wrangling_log.md", encoding = "UTF-8", warn = FALSE))
wrangling_tex <- long_table("tab:wrangling", "Wrangling log: every step that changed rows or columns",
                            "L{0.7cm}L{4.6cm}L{4.0cm}L{1.6cm}L{1.6cm}L{2.7cm}",
                            header_row(colnames(wl)), tex_rows(apply(wl, c(1, 2), md_inline)), size = "\\footnotesize")

# ---------------------------------------------------------------------------
# Section files and main.tex
# ---------------------------------------------------------------------------
slug <- function(s) gsub("^_|_$", "", gsub("[^a-z0-9]+", "_", tolower(s)))
inputs <- character(0); appendix_started <- FALSE; k <- 0
for (s in setdiff(sec_name, "Title page")) {
  k <- k + 1
  body <- sec_body[[s]]
  if (s == "References") {
    file <- sprintf("%02d_references", k)
    tex <- c(r"(\nocite{*})", r"(\bibliographystyle{plain})", r"(\bibliography{references})")
  } else if (grepl("^Appendix [A-Z]: ", s)) {
    title <- sub("^Appendix [A-Z]: ", "", s)
    file <- sprintf("%02d_appendix_%s", k, slug(title))
    tex <- c(sprintf(r"(\section{%s})", md_inline(title)), sprintf(r"(\label{app:%s})", slug(title)), convert_body(body))
    if (title == "Codebook") tex <- c(tex, "", codebook_tex)
    if (title == "Wrangling log") tex <- c(tex, "", wrangling_tex)
    if (!appendix_started) { inputs <- c(inputs, r"(\appendix)"); appendix_started <- TRUE }
  } else if (s == "Executive summary") {
    file <- sprintf("%02d_executive_summary", k)
    tex <- c(r"(\section*{Executive summary})", convert_body(body))
  } else {
    title <- sub("^[0-9]+\\. ", "", s)
    file <- sprintf("%02d_%s", k, slug(title))
    tex <- c(sprintf(r"(\section{%s})", md_inline(title)), sprintf(r"(\label{sec:%s})", slug(title)), convert_body(body))
  }
  for (p in names(ref_text)) tex <- replace_fixed(tex, p, ref_text[[p]])
  write_tex(file.path("sections", paste0(file, ".tex")), tex)
  inputs <- c(inputs, sprintf(r"(\input{sections/%s})", file))
}
if (!all(notes_used)) stop("A note for Cole found no paragraph: ", paste(names(notes)[!notes_used], collapse = "; "))
if (!all(hooks_used)) stop("A table found no place in the text: ", paste(names(hooks_used)[!hooks_used], collapse = "; "))

main <- c(
  "% main.tex: written by scripts/10_report.R from documentation/report_draft.md. Edit the draft, not this file.",
  r"(\documentclass[11pt]{article})", r"(\usepackage[T1]{fontenc})", r"(\usepackage[utf8]{inputenc})",
  r"(\usepackage{lmodern})", r"(\usepackage[margin=1in]{geometry})", r"(\usepackage{graphicx})",
  r"(\usepackage{booktabs})", r"(\usepackage{longtable})", r"(\usepackage{array})", r"(\usepackage{enumitem})",
  r"(\usepackage{pdflscape})", r"(\usepackage[font=small,labelfont=bf]{caption})", r"(\usepackage{microtype})",
  r"(\usepackage{xurl})", r"(\usepackage[hidelinks]{hyperref})",
  r"(\newcolumntype{L}[1]{>{\raggedright\arraybackslash}p{#1}})",
  r"(\newcolumntype{R}[1]{>{\raggedleft\arraybackslash}p{#1}})",
  r"(\setlength{\parindent}{0pt})", r"(\setlength{\parskip}{0.6em})",
  sprintf(r"(\hypersetup{pdftitle={%s}, pdfauthor={%s}})", tex_escape(parts[["title"]]), tex_escape(parts[["author"]])),
  "", r"(\begin{document})", "", r"(\begin{titlepage})", r"(\centering)", r"(\vspace*{3cm})",
  sprintf(r"({\LARGE\bfseries %s\par})", md_inline(parts[["title"]])), r"(\vspace{1.5cm})",
  sprintf(r"({\large %s\par})", md_inline(parts[["author"]])), r"(\vspace{0.5cm})",
  sprintf(r"(%s\par)", md_inline(parts[["course"]])), sprintf(r"(%s\par)", md_inline(parts[["date"]])),
  r"(\vspace{1.5cm})", sprintf(r"(Repository: \url{%s}\par)", parts[["repository"]]),
  "% NOTE FOR COLE: replace the placeholder below with the GitHub Pages address once Part 11 is published.",
  paste0(title_extra, r"(\par)"), r"(\end{titlepage})", "", inputs, "", r"(\end{document})")
write_tex("main.tex", main)

# ---------------------------------------------------------------------------
# Checks, and the list of where each figure and table is referred to
# ---------------------------------------------------------------------------
tex_files <- c(file.path(out, "main.tex"), list.files(file.path(out, c("sections", "tables")), full.names = TRUE))
all_tex <- setNames(lapply(tex_files, readLines, encoding = "UTF-8", warn = FALSE), tex_files)
for (f in tex_files) {
  t <- paste(all_tex[[f]][!grepl("^%", all_tex[[f]])], collapse = "\n")
  if (grepl("ZZ", t, fixed = TRUE)) stop("A placeholder was left in ", f)
  t2 <- gsub("\\\\[{}%]", "", t)
  if (lengths(regmatches(t2, gregexpr("{", t2, fixed = TRUE))) != lengths(regmatches(t2, gregexpr("}", t2, fixed = TRUE))))
    stop("Unbalanced braces in ", f)
  b <- regmatches(t, gregexpr("\\\\begin\\{[a-z*]+\\}", t))[[1]]; e <- regmatches(t, gregexpr("\\\\end\\{[a-z*]+\\}", t))[[1]]
  if (!identical(sort(sub("\\\\begin", "", b)), sort(sub("\\\\end", "", e)))) stop("Unmatched \\begin/\\end in ", f)
}
labels <- c(figs$label, unname(tabs), "tab:codebook", "tab:start-labels", "tab:wrangling")
# The appendix tables are referred to through their appendix ("Appendix A", "Appendix B")
search <- setNames(labels, labels)
search[c("tab:codebook", "tab:start-labels", "tab:wrangling")] <- c("app:codebook", "app:codebook", "app:wrangling_log")
captions <- c(figs$title, "Key variables", "Points model", "Scoring model", "Classification table", "Three cases",
              "Points and touchdown rate by band", "Same-band gaps by season", "Same-band gaps under the checks",
              "Codebook", "Meanings of the start labels", "Wrangling log")
cat("\nWhere each figure and table is referred to (numbers as LaTeX will give them):\n")
fig_no <- 0; tab_no <- 0
for (k in seq_along(labels)) {
  is_fig <- startsWith(labels[k], "fig:")
  if (is_fig) fig_no <- fig_no + 1
  where <- character(0)
  for (f in tex_files) {
    hit <- grep(sprintf("\\ref{%s}", search[[k]]), all_tex[[f]], fixed = TRUE)
    if (startsWith(search[[k]], "app:")) hit <- hit[!grepl("^\\\\caption", all_tex[[f]][hit])]  # a table caption pointing to the appendix is not a mention in the text
    for (h in hit) {
      s <- replace_fixed(all_tex[[f]][h], sprintf("\\ref{%s}", search[[k]]), "@@")
      s <- gsub("~?\\\\ref\\{[^}]*\\}", " N", s); s <- gsub("\\\\[a-z]+|[{}$]", "", s); s <- gsub("~@@", " @@", s)
      at <- regexpr("@@", s, fixed = TRUE)
      where <- c(where, sprintf("%s: \"...%s...\"", basename(f), substr(s, max(1, at - 90), at + 1)))
    }
  }
  cat(sprintf("\n%s %s\n  %s\n", if (is_fig) sprintf("Figure %d [%s]", fig_no, labels[k]) else sprintf("[%s]", labels[k]),
              substr(captions[k], 1, 80), if (length(where)) paste(where, collapse = "\n  ") else "NOT REFERRED TO IN THE TEXT"))
}
cat("\nFiles written in", out, ":\n")
cat(paste0("  ", list.files(out, recursive = TRUE)), sep = "\n")
cat("\nDone: the LaTeX project is in report/static.\n")
