# Number audit of the static report (Prompt 10.2)

Date: 2026-12-17. Read-only check: nothing in the report was changed.

**What was checked.** Every number in the report text in report/static: main.tex (title page), the section files in report/static/sections, the tables in report/static/tables, the figure captions, the table notes, the two appendix tables and references.bib.
**Allowed sources.** The files in output/tables, documentation/wrangling_log.md, documentation/codebook.md and documentation/data_provenance.md. Added at my request after the first run: documentation/proposal.md, documentation/cleaning_plan.md and README.md.
**How.** A scratch script (scratch/audit_numbers.R) pulled out every number and searched the allowed sources for it. Claude then checked each match by hand and corrected the ones that pointed to the wrong cell (scratch/audit_write.R). Numbers that are labels (sub-question and section numbers, band labels such as 1-10, the course number, the date) are listed as labels, not data.
**Rounding.** Where the report rounds a source value, the 'How' column says so and gives the source value. Where a number is worked out from two or more cells (a difference, a sum, a ratio), the cell column shows the arithmetic.

**Totals.** 1060 numbers found: 318 in the text and captions, 742 in the tables and appendices.

| How the number matches | Count |
|---|---|
| same value | 744 |
| same value, rounded | 95 |
| same text | 37 |
| label | 34 |
| source cell x 100 (the table shows percentage points), rounded | 26 |
| band label (same text) | 22 |
| same range | 16 |
| rounded to 2 decimals | 14 |
| printed as <0.001 | 11 |
| sum of cells | 9 |
| difference of two cells | 5 |
| rounded to 4 decimals | 5 |
| same value, written as a word in the source | 5 |
| NO SOURCE in the allowed files | 4 |
| proportion x 100 (percent) | 3 |
| reading of two cells | 3 |
| same value without its sign (the sentence says 'fewer' or 'lower') | 3 |
| conversion of one cell (100 minus 75) | 2 |
| proportion x 100, rounded (0.0710 and 0.0791) | 2 |
| range of the allowed values (0, 3, 6, 7, 8) | 2 |
| ratio of two cells x 100 | 2 |
| ratio of two cells x 100, rounded to 1 decimal | 2 |
| rounded to 4 decimals; sign written as 'fewer' | 2 |
| sum of three cells | 2 |
| difference of two cells, rounded to 1 decimal | 1 |
| difference of two cells, rounded to 2 decimals | 1 |
| difference of two cells, rounded to 4 decimals | 1 |
| rounded to 1 decimal | 1 |
| rounded to 3 decimals; sign written as 'fewer' | 1 |
| rounded to 4 decimals; sign written as 'less' | 1 |
| rounded to 4 decimals; sign written as 'smaller' | 1 |
| rounded to 6 decimals | 1 |
| same value, sign written as 'trailing' | 1 |
| same value, sign written as 'underdog' | 1 |

## List 1: Numbers that do not match their source

None. Every number that has a source matches it, allowing for the rounding noted below.

## List 2: Numbers with no source

These numbers are not in any of the allowed sources. The 'Where it is' column says where each one does come from, if anywhere.

**Decision (2026-12-17):** I reviewed the numbers with no source and kept them as written. After the proofread (2026-12-17), '4 decisions' became 'Four decisions', so the 4 numbers left are a football conversion of yard lines to yards from the end zone, not data values.

| Section | Sentence | Number | Where it is |
|---|---|---|---|
| Exploratory analysis > Sub-question 2: Where do drives start? | The mean of 70.8 yards away falls between a team's own 20- and 40-yard lines, which is 60 to 80 yards from the opponent's end zone. | 20 | a football conversion (own 20 to 40 yard line = 60 to 80 yards from the end zone), not in a data file |
| Exploratory analysis > Sub-question 2: Where do drives start? | The mean of 70.8 yards away falls between a team's own 20- and 40-yard lines, which is 60 to 80 yards from the opponent's end zone. | 40 | a football conversion (own 20 to 40 yard line = 60 to 80 yards from the end zone), not in a data file |
| Exploratory analysis > Sub-question 2: Where do drives start? | The mean of 70.8 yards away falls between a team's own 20- and 40-yard lines, which is 60 to 80 yards from the opponent's end zone. | 60 | a football conversion (own 20 to 40 yard line = 60 to 80 yards from the end zone), not in a data file |
| Exploratory analysis > Sub-question 2: Where do drives start? | The mean of 70.8 yards away falls between a team's own 20- and 40-yard lines, which is 60 to 80 yards from the opponent's end zone. | 80 | a football conversion (own 20 to 40 yard line = 60 to 80 yards from the end zone), not in a data file |

## Full list, sentence by sentence

Each sentence is followed by its numbers. 'Same value' means the report shows the source value exactly.

### Executive summary

> Across 28,403 regular-season drives from 2021 to 2025, drives following a takeaway averaged 2.95 points scored per drive compared with 1.96 points per drive for Other drives.

| Number | Source file | Cell | How |
|---|---|---|---|
| 28,403 | 01b_points_summary.csv | row 1 [Drives] = 28403 | same value |
| 2021 | codebook.md | line 13 (`season`) [Allowed values] | same range |
| 2025 | codebook.md | line 13 (`season`) [Allowed values] | same range |
| 2.95 | 03a_points_by_start.csv | row Takeaway [Mean] = 2.948 | rounded to 2 decimals |
| 1.96 | 03a_points_by_start.csv | row Other [Mean] = 1.958 | rounded to 2 decimals |

> Drives following a takeaway started at a median of 50 yards from the end zone, which is 25 yards shorter than the 75-yard median for Other drives.

| Number | Source file | Cell | How |
|---|---|---|---|
| 50 | 05a_start_position_by_start.csv | row 1 (Takeaway / Yards to the opponent's end zone at the start of the drive / No) [Median] | same value |
| 25 | 05a_start_position_by_start.csv | row Other [Median] 75 minus row Takeaway [Median] 50 | difference of two cells |
| 75 | 05a_start_position_by_start.csv | row 3 (Other / Yards to the opponent's end zone at the start of the drive / No) [Median] | same value |

> After comparing drives within the same 10-yard band, the gap between takeaway drives and Other drives falls to -0.10 points, and the remaining advantage over drives after a turnover on downs is larger in the 4th quarter (0.36 points) than in the rest of the game (0.05 points).

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | codebook.md | line 21 (`field_band`) [Label] | same text |
| -0.10 | 09_overall_and_same_band_gap.csv | row Points / Other [Same-band gap] = -0.102 | rounded to 2 decimals |
| 4 | 09_check_a_score_and_clock.csv | row label 'Fourth quarter' [Drives included] | same value, written as a word in the source |
| 0.36 | 09_check_a_score_and_clock.csv | row Fourth quarter / Points / Turnover on downs [Same-band gap] = 0.364 | rounded to 2 decimals |
| 0.05 | 09_check_a_score_and_clock.csv | row Rest of the game, with overtime / Points / Turnover on downs [Same-band gap] = 0.048 | rounded to 2 decimals |

> Two linear models built on information known at the first snap capture how starting field position lowers expected points (0.041 fewer points for each extra yard), but explain only 7-8% of the variation from drive to drive.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.041 | model_points_estimates.csv | row yards_to_end_zone [Estimate] = -0.0409829 | rounded to 3 decimals; sign written as 'fewer' |
| 7 | model_points_fit.csv | row 'R-squared' [Value] | proportion x 100, rounded (0.0710 and 0.0791) |
| 8 | model_score_fit.csv | row 'R-squared' [Value] | proportion x 100, rounded (0.0710 and 0.0791) |

### Business problem

> This report addresses the descriptive and predictive statements found below, and it comes back to the prescriptive statement in Section 8.

| Number | Source file | Cell | How |
|---|---|---|---|
| 8 | (label, not a data value) | section number | label |

> An NFL play caller, whether it be the head coach or offensive coordinator, needs to know the points per drive and the touchdown rate for drives that start after a takeaway, turnover on downs, or any other way, compared over the 2021-2025 regular seasons for drives within the same 10-yard band of starting field position.

| Number | Source file | Cell | How |
|---|---|---|---|
| 2021 | codebook.md | line 13 (`season`) [Allowed values] | same range |
| 2025 | codebook.md | line 13 (`season`) [Allowed values] | same range |
| 10 | codebook.md | line 21 (`field_band`) [Label] | same text |

> At the first snap of the drive, the NFL play caller wants to predict the points his offense will score on a drive (0-8) and whether it results in a score (touchdown or field goal) using drives from the 2021-2025 NFL regular seasons based on how the drive started, his offense's starting field position, the score margin, how much time is left in the half, whether his team is at home or away, and the pregame point spread, so he can determine how aggressively he should call plays after the team's defense or special teams produces a takeaway.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 8 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 2021 | codebook.md | line 13 (`season`) [Allowed values] | same range |
| 2025 | codebook.md | line 13 (`season`) [Allowed values] | same range |

> With these predictions based on drives from the 2021-2025 NFL regular seasons, the play caller must decide how often he should call a deep pass of 20+ air yards on the first play of post-takeaway drives to maximize his offense's expected points per drive, while keeping the chance of the drive ending in a turnover under 10%.

| Number | Source file | Cell | How |
|---|---|---|---|
| 2021 | codebook.md | line 13 (`season`) [Allowed values] | same range |
| 2025 | codebook.md | line 13 (`season`) [Allowed values] | same range |
| 20 | codebook.md | line 31 (`first_play_deep`) [Label] | same text |
| 10 | proposal.md | line 22 (Constraint: ... stays below 10%) and line 24 (Statement: ... under 10%) | same value |

> This would allow him to determine a 20+ air yard pass rate in his game plan before the game starts.

| Number | Source file | Cell | How |
|---|---|---|---|
| 20 | codebook.md | line 31 (`first_play_deep`) [Label] | same text |

### Data

> The data are nflverse's public play-by-play files from the 2021 to 2025 NFL regular seasons.

| Number | Source file | Cell | How |
|---|---|---|---|
| 2021 | codebook.md | line 13 (`season`) [Allowed values] | same range |
| 2025 | codebook.md | line 13 (`season`) [Allowed values] | same range |

> In the raw files, there are 247,284 plays.

| Number | Source file | Cell | How |
|---|---|---|---|
| 247,284 | data_provenance.md | line 39 (**All five data files**) [This run] | same value |

> After cleaning, each row is one offensive drive, for a total of 28,403 regular-season drives.

| Number | Source file | Cell | How |
|---|---|---|---|
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

### Preparing the data

> Postseason data (11,351 plays) were removed because the questions are based on the regular season, and with higher stakes in the postseason, situational nuance is factored in more heavily with the season on the line.

| Number | Source file | Cell | How |
|---|---|---|---|
| 11,351 | wrangling_log.md | line 6 (2) [What changed] | same value |

> Drives in which the offense did not run a play, along with drives where the offense only knelt to run out the clock (228 and 939 drives, respectively), were removed because there was not an attempt to score on these drives.

| Number | Source file | Cell | How |
|---|---|---|---|
| 228 | wrangling_log.md | line 9 (5) [What changed] | same value |
| 939 | wrangling_log.md | line 11 (7) [What changed] | same value |

> This did not change the row count; it placed the 82 muffed-kick drives in the takeaway group.

| Number | Source file | Cell | How |
|---|---|---|---|
| 82 | codebook.md | start-label table: MUFFED_PUNT 79 + MUFFED_KICKOFF 2 + MUFFED_FG 1 = 82 | sum of three cells |

> These cleaning decisions took the data from 247,284 plays to 28,403 drives.

| Number | Source file | Cell | How |
|---|---|---|---|
| 247,284 | wrangling_log.md | line 5 (1) [Rows before] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

### Exploratory analysis (heading)

> Sub-question 1: How many points do drives produce?

| Number | Source file | Cell | How |
|---|---|---|---|
| 1 | (label, not a data value) | sub-question number | label |

> Sub-question 2: Where do drives start?

| Number | Source file | Cell | How |
|---|---|---|---|
| 2 | (label, not a data value) | sub-question number | label |

> Sub-question 3: How many points per drive does each start group produce?

| Number | Source file | Cell | How |
|---|---|---|---|
| 3 | (label, not a data value) | sub-question number | label |

> Sub-question 4: What share of each start group's drives end in a touchdown?

| Number | Source file | Cell | How |
|---|---|---|---|
| 4 | (label, not a data value) | sub-question number | label |

> Sub-question 5: How different is starting field position between the start groups?

| Number | Source file | Cell | How |
|---|---|---|---|
| 5 | (label, not a data value) | sub-question number | label |

> Sub-question 6: How do points change with yards to the end zone?

| Number | Source file | Cell | How |
|---|---|---|---|
| 6 | (label, not a data value) | sub-question number | label |

> Sub-question 7: Within the same band, how do points per drive compare across the start groups?

| Number | Source file | Cell | How |
|---|---|---|---|
| 7 | (label, not a data value) | sub-question number | label |

> Sub-question 8: Within the same band, how do touchdown rates compare across the start groups?

| Number | Source file | Cell | How |
|---|---|---|---|
| 8 | (label, not a data value) | sub-question number | label |

> Sub-question 9: How much of the takeaway group's gap is left once drives are compared within the same band?

| Number | Source file | Cell | How |
|---|---|---|---|
| 9 | (label, not a data value) | sub-question number | label |

> Sub-question 10: Is the same-band gap similar in every season?

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | (label, not a data value) | sub-question number | label |

> Sub-question 11: Does the answer change when special teams takeaways are left out?

| Number | Source file | Cell | How |
|---|---|---|---|
| 11 | (label, not a data value) | sub-question number | label |

> Sub-question 12: Do drives with unusual starting situations change the answer?

| Number | Source file | Cell | How |
|---|---|---|---|
| 12 | (label, not a data value) | sub-question number | label |

### Exploratory analysis > Sub-question 1: How many points do drives produce?

> The mean is 2.062 points per drive, with a median of 0 and a standard deviation of 2.865 (28,403 drives).

| Number | Source file | Cell | How |
|---|---|---|---|
| 2.062 | 01b_points_summary.csv | row 1 (Points the offense scored on the drive) [Mean] | same value |
| 0 | 01b_points_summary.csv | row 1 (Points the offense scored on the drive) [Median] | same value |
| 2.865 | 01b_points_summary.csv | row 1 (Points the offense scored on the drive) [Standard deviation] | same value |
| 28,403 | 01b_points_summary.csv | row 1 (Points the offense scored on the drive) [Drives] | same value |

> These statistics reflect that the largest number of drives end with 0 points.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | 01b_points_summary.csv | row 1 (Points the offense scored on the drive) [Median] | same value |

### Exploratory analysis > Sub-question 2: Where do drives start?

> The mean starting field position is 70.8 yards from the opponent's end zone, and the median is 75 yards (28,403 drives).

| Number | Source file | Cell | How |
|---|---|---|---|
| 70.8 | 02a_start_position_summary.csv | row 1 (Yards to the opponent's end zone at the start of the drive) [Mean] | same value, rounded |
| 75 | 02a_start_position_summary.csv | row 1 (Yards to the opponent's end zone at the start of the drive) [Median] | same value |
| 28,403 | 02a_start_position_summary.csv | row 1 (Yards to the opponent's end zone at the start of the drive) [Drives] | same value |

> The mean of 70.8 yards away falls between a team's own 20- and 40-yard lines, which is 60 to 80 yards from the opponent's end zone.

| Number | Source file | Cell | How |
|---|---|---|---|
| 70.8 | 02a_start_position_summary.csv | row 1 (Yards to the opponent's end zone at the start of the drive) [Mean] | same value, rounded |
| 20 |  | a football conversion (own 20 to 40 yard line = 60 to 80 yards from the end zone), not in a data file | NO SOURCE in the allowed files |
| 40 |  | a football conversion (own 20 to 40 yard line = 60 to 80 yards from the end zone), not in a data file | NO SOURCE in the allowed files |
| 60 |  | a football conversion (own 20 to 40 yard line = 60 to 80 yards from the end zone), not in a data file | NO SOURCE in the allowed files |
| 80 |  | a football conversion (own 20 to 40 yard line = 60 to 80 yards from the end zone), not in a data file | NO SOURCE in the allowed files |

> Sub-questions 1 and 2 set the baseline for the project.

| Number | Source file | Cell | How |
|---|---|---|---|
| 1 | (label, not a data value) | sub-question number | label |
| 2 | (label, not a data value) | sub-question number | label |

### Exploratory analysis > Sub-question 3: How many points per drive does each start group produce?

> Mean points scored on post-takeaway (TA) drives are 2.948, while drives after a turnover on downs (TOD) and Other drives (O) average 2.006 and 1.958, respectively (2,922 takeaway, 1,426 turnover on downs and 24,055 Other drives).

| Number | Source file | Cell | How |
|---|---|---|---|
| 2.948 | 03a_points_by_start.csv | row 1 (Takeaway / No) [Mean] | same value |
| 2.006 | 03a_points_by_start.csv | row 2 (Turnover on downs / No) [Mean] | same value |
| 1.958 | 03a_points_by_start.csv | row 3 (Other / No) [Mean] | same value |
| 2,922 | 03a_points_by_start.csv | row 1 (Takeaway / No) [Drives] | same value |
| 1,426 | 03a_points_by_start.csv | row 2 (Turnover on downs / No) [Drives] | same value |
| 24,055 | 03a_points_by_start.csv | row 3 (Other / No) [Drives] | same value |

### Exploratory analysis > Sub-question 4: What share of each start group's drives end in a touchdown?

> The touchdown rate is 31.72% for drives after a takeaway, 20.83% for drives after a turnover on downs, and 21.78% for Other drives (2,922 takeaway, 1,426 turnover on downs and 24,055 Other drives).

| Number | Source file | Cell | How |
|---|---|---|---|
| 31.72 | 04a_touchdown_by_start.csv | row 1 (Takeaway / No) [Touchdown rate (percent)] | same value |
| 20.83 | 04a_touchdown_by_start.csv | row 2 (Turnover on downs / No) [Touchdown rate (percent)] | same value |
| 21.78 | 04a_touchdown_by_start.csv | row 3 (Other / No) [Touchdown rate (percent)] | same value |
| 2,922 | 04a_touchdown_by_start.csv | row 1 (Takeaway / No) [Drives] | same value |
| 1,426 | 04a_touchdown_by_start.csv | row 2 (Turnover on downs / No) [Drives] | same value |
| 24,055 | 04a_touchdown_by_start.csv | row 3 (Other / No) [Drives] | same value |

### Exploratory analysis > Sub-question 5: How different is starting field position between the start groups?

> The mean distance to the end zone is 50.6 yards after a takeaway, 63.2 after a turnover on downs and 73.7 for Other drives; the medians are 50, 62 and 75 yards, respectively (2,922 takeaway, 1,426 turnover on downs and 24,055 Other drives).

| Number | Source file | Cell | How |
|---|---|---|---|
| 50.6 | 05a_start_position_by_start.csv | row 1 (Takeaway / Yards to the opponent's end zone at the start of the drive / No) [Mean] | same value, rounded |
| 63.2 | 05a_start_position_by_start.csv | row 2 (Turnover on downs / Yards to the opponent's end zone at the start of the drive / No) [Mean] | same value, rounded |
| 73.7 | 05a_start_position_by_start.csv | row 3 (Other / Yards to the opponent's end zone at the start of the drive / No) [Mean] | same value, rounded |
| 50 | 05a_start_position_by_start.csv | row 1 (Takeaway / Yards to the opponent's end zone at the start of the drive / No) [Median] | same value |
| 62 | 05a_start_position_by_start.csv | row 2 (Turnover on downs / Yards to the opponent's end zone at the start of the drive / No) [Median] | same value |
| 75 | 05a_start_position_by_start.csv | row 3 (Other / Yards to the opponent's end zone at the start of the drive / No) [Median] | same value |
| 2,922 | 05a_start_position_by_start.csv | row 1 (Takeaway / Yards to the opponent's end zone at the start of the drive / No) [Drives] | same value |
| 1,426 | 05a_start_position_by_start.csv | row 2 (Turnover on downs / Yards to the opponent's end zone at the start of the drive / No) [Drives] | same value |
| 24,055 | 05a_start_position_by_start.csv | row 3 (Other / Yards to the opponent's end zone at the start of the drive / No) [Drives] | same value |

> Sub-questions 3-5 take a look at the raw differences between the start groups.

| Number | Source file | Cell | How |
|---|---|---|---|
| 3 | (label, not a data value) | sub-question number | label |
| 5 | (label, not a data value) | sub-question number | label |

### Exploratory analysis > Sub-question 5: How different is starting field position between the start groups? > figure caption

> Drives after a takeaway typically start 50 yards from the end zone, compared with 62 after a turnover on downs and 75 for other drives

| Number | Source file | Cell | How |
|---|---|---|---|
| 50 | 05a_start_position_by_start.csv | row 1 (Takeaway / Yards to the opponent's end zone at the start of the drive / No) [Median] | same value |
| 62 | 05a_start_position_by_start.csv | row 2 (Turnover on downs / Yards to the opponent's end zone at the start of the drive / No) [Median] | same value |
| 75 | 05a_start_position_by_start.csv | row 3 (Other / Yards to the opponent's end zone at the start of the drive / No) [Median] | same value |

### Exploratory analysis > Sub-question 6: How do points change with yards to the end zone?

> The mean points per drive for each starting band (in parentheses, yards to the opponent's end zone) are: (1-10) 5.602 points, (11-20) 4.611 points, (21-30) 4.312 points, (31-40) 3.388 points, (41-50) 2.846 points, (51-60) 2.546 points, (61-70) 2.163 points, (71-80) 1.854 points, (81-90) 1.490 points, (91-99) 1.344 points, with a correlation coefficient of -0.223 (28,403 drives).

| Number | Source file | Cell | How |
|---|---|---|---|
| 1 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 10 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 5.602 | 06b_points_by_band.csv | row 1 (1 to 10 / No) [Mean points] | same value |
| 11 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 20 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 4.611 | 06b_points_by_band.csv | row 2 (11 to 20 / No) [Mean points] | same value |
| 21 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 30 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 4.312 | 06b_points_by_band.csv | row 3 (21 to 30 / No) [Mean points] | same value |
| 31 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 40 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 3.388 | 06b_points_by_band.csv | row 4 (31 to 40 / No) [Mean points] | same value |
| 41 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 50 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 2.846 | 06b_points_by_band.csv | row 5 (41 to 50 / No) [Mean points] | same value |
| 51 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 60 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 2.546 | 06b_points_by_band.csv | row 6 (51 to 60 / No) [Mean points] | same value |
| 61 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 70 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 2.163 | 06b_points_by_band.csv | row 7 (61 to 70 / No) [Mean points] | same value |
| 71 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 80 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 1.854 | 06b_points_by_band.csv | row 8 (71 to 80 / No) [Mean points] | same value |
| 81 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 90 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 1.490 | 06b_points_by_band.csv | row 9 (81 to 90 / No) [Mean points] | same value |
| 91 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 99 | codebook.md | line 21 (`field_band`) [Allowed values] | band label (same text) |
| 1.344 | 06b_points_by_band.csv | row 10 (91 to 99 / No) [Mean points] | same value |
| -0.223 | 06a_points_position_correlation.csv | row 1 (Yards to the opponent's end zone at the start of the drive / Points the offense scored on the drive) [Correlation] | same value |
| 28,403 | 06a_points_position_correlation.csv | row 1 (Yards to the opponent's end zone at the start of the drive / Points the offense scored on the drive) [Drives] | same value |

### Exploratory analysis > Sub-question 6: How do points change with yards to the end zone? > figure caption

> Drives starting in the 10-yard band closest to the end zone average 5.60 points, compared with 1.34 points for drives starting 91 or more yards away

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | codebook.md | line 21 (`field_band`) [Label] | same text |
| 5.60 | 06b_points_by_band.csv | row 1 (1 to 10 / No) [Mean points] | same value, rounded |
| 1.34 | 06b_points_by_band.csv | row 10 (91 to 99 / No) [Mean points] | same value, rounded |
| 91 | 06b_points_by_band.csv | row 10 (91 to 99 / No) [10-yard band of the starting position] | same value |

### Exploratory analysis > Sub-question 7: Within the same band, how do points per drive compare across the start groups?

> Table gives the mean points per drive for takeaway (TA), turnover on downs (TOD) and Other (O) drives in each 10-yard band (2,922 TA, 1,426 TOD and 24,055 O drives; fewer than 30 drives in 1-10 for TOD (4) and O (16), and in 11-20 for TOD (23)).

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | codebook.md | `field_band` [Label] (10-yard band) | same text |
| 2,922 | 07c_points_bands_higher_lower.csv | row 1 (Turnover on downs) [Takeaway drives] | same value |
| 1,426 | 07c_points_bands_higher_lower.csv | row 1 (Turnover on downs) [Comparison drives] | same value |
| 24,055 | 07c_points_bands_higher_lower.csv | row 2 (Other) [Comparison drives] | same value |
| 30 | 07a_points_by_start_and_band.csv | header [Fewer than 30 drives] | same text |
| 1 | 07a_points_by_start_and_band.csv | row 1 (1 to 10 / Takeaway / No) [10-yard band of the starting position] | same value |
| 10 | codebook.md | `field_band` [Label] (10-yard band) | same text |
| 4 | 07a_points_by_start_and_band.csv | row 2 (1 to 10 / Turnover on downs / Yes) [Drives] | same value |
| 16 | 07a_points_by_start_and_band.csv | row 3 (1 to 10 / Other / Yes) [Drives] | same value |
| 11 | 07a_points_by_start_and_band.csv | row 4 (11 to 20 / Takeaway / No) [10-yard band of the starting position] | same value |
| 20 | 07a_points_by_start_and_band.csv | row 4 (11 to 20 / Takeaway / No) [10-yard band of the starting position] | same value |
| 23 | 07a_points_by_start_and_band.csv | row 5 (11 to 20 / Turnover on downs / Yes) [Drives] | same value |

> Takeaway drives score more in 7 of the 10 bands vs TOD, and in only 3 of 10 vs Other (Figure).

| Number | Source file | Cell | How |
|---|---|---|---|
| 7 | 07c_points_bands_higher_lower.csv | row 2 (Other) [Bands where takeaway is lower] | same value |
| 10 | 07c_points_bands_higher_lower.csv | row Turnover on downs: higher 7 + lower 3 + equal 0 + no comparison 0 = 10 bands | sum of cells |
| 3 | 07c_points_bands_higher_lower.csv | row Other [Bands where takeaway is higher] = 3 | same value |
| 10 | 07c_points_bands_higher_lower.csv | row Turnover on downs: higher 7 + lower 3 + equal 0 + no comparison 0 = 10 bands | sum of cells |

### Exploratory analysis > Sub-question 7: Within the same band, how do points per drive compare across the start groups? > figure caption

> Within the same 10-yard band, drives after a takeaway average more points in 7 of 10 bands compared with turnover on downs drives, but in only 3 of 10 compared with other drives

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | 07c_points_bands_higher_lower.csv | higher + lower + equal + no comparison = 10 bands (either row) | sum of cells |
| 7 | 07c_points_bands_higher_lower.csv | row 1 (Turnover on downs) [Bands where takeaway is higher] | same value |
| 10 | 07c_points_bands_higher_lower.csv | higher + lower + equal + no comparison = 10 bands (either row) | sum of cells |
| 3 | 07c_points_bands_higher_lower.csv | row Other [Bands where takeaway is higher] = 3 | same value |
| 10 | 07c_points_bands_higher_lower.csv | higher + lower + equal + no comparison = 10 bands (either row) | sum of cells |

### Exploratory analysis > Sub-question 8: Within the same band, how do touchdown rates compare across the start groups?

> Table also gives the touchdown rate for each start group in each 10-yard band (same drives as in sub-question 7).

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | codebook.md | line 21 (`field_band`) [Label] | same text |
| 7 | (label, not a data value) | sub-question number | label |

> The takeaway touchdown rate is higher in 7 of 10 bands vs TOD, and in 3 of 10 vs Other.

| Number | Source file | Cell | How |
|---|---|---|---|
| 7 | 08c_touchdown_bands_higher_lower.csv | row 1 (Turnover on downs) [Bands where takeaway is higher] | same value |
| 10 | 08c_touchdown_bands_higher_lower.csv | row Turnover on downs: higher 7 + lower 2 + equal 1 + no comparison 0 = 10 bands | sum of cells |
| 3 | 08c_touchdown_bands_higher_lower.csv | row 2 (Other) [Bands where takeaway is higher] | same value |
| 10 | 08c_touchdown_bands_higher_lower.csv | row Turnover on downs: higher 7 + lower 2 + equal 1 + no comparison 0 = 10 bands | sum of cells |

### Exploratory analysis > Sub-question 9: How much of the takeaway group's gap is left once drives are compared within the same band?

> From the overall gap to the same-band gap, TA vs TOD goes from 0.942 to 0.466 points, and from 10.9 to 6.74 percentage points in touchdown rate; TA vs O goes from 0.990 to -0.102 points, and from 9.95 to -2.27 percentage points (2,922 TA, 1,426 TOD and 24,055 O drives).

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.942 | 09_overall_and_same_band_gap.csv | row 1 (Points the offense scored on the drive / Turnover on downs / points) [Overall gap] | same value |
| 0.466 | 09_overall_and_same_band_gap.csv | row 1 (Points the offense scored on the drive / Turnover on downs / points) [Same-band gap] | same value |
| 10.9 | 09_overall_and_same_band_gap.csv | row 3 (Drive ended in the offense's touchdown / Turnover on downs / percentage points) [Overall gap] | same value, rounded |
| 6.74 | 09_overall_and_same_band_gap.csv | row 3 (Drive ended in the offense's touchdown / Turnover on downs / percentage points) [Same-band gap] | same value, rounded |
| 0.990 | 09_overall_and_same_band_gap.csv | row 2 (Points the offense scored on the drive / Other / points) [Overall gap] | same value |
| -0.102 | 09_overall_and_same_band_gap.csv | row 2 (Points the offense scored on the drive / Other / points) [Same-band gap] | same value |
| 9.95 | 09_overall_and_same_band_gap.csv | row 4 (Drive ended in the offense's touchdown / Other / percentage points) [Overall gap] | same value |
| -2.27 | 09_overall_and_same_band_gap.csv | row 4 (Drive ended in the offense's touchdown / Other / percentage points) [Same-band gap] | same value, rounded |
| 2,922 | 09_overall_and_same_band_gap.csv | row 3 (Drive ended in the offense's touchdown / Turnover on downs / percentage points) [Takeaway drives] | same value |
| 1,426 | 09_overall_and_same_band_gap.csv | row 3 (Drive ended in the offense's touchdown / Turnover on downs / percentage points) [Comparison drives] | same value |
| 24,055 | 09_overall_and_same_band_gap.csv | row 4 (Drive ended in the offense's touchdown / Other / percentage points) [Comparison drives] | same value |

> My reading is that within the same 10-yard band, takeaway drives averaged more points than TOD drives, but slightly fewer than Other drives in 7 of the 10 bands.

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | 07c_points_bands_higher_lower.csv | higher + lower + equal + no comparison = 10 bands | sum of cells |
| 7 | 07c_points_bands_higher_lower.csv | row Other [Bands where takeaway is lower] = 7 | same value |
| 10 | 07c_points_bands_higher_lower.csv | higher + lower + equal + no comparison = 10 bands | sum of cells |

> After running checks, I found that the gap vs TOD was 0.364 points in the 4th quarter, but only 0.048 in the rest of the game (Figure).

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.364 | 09_check_a_score_and_clock.csv | row 5 (Fourth quarter / Points the offense scored on the drive / Turnover on downs) [Same-band gap] | same value |
| 4 | 09_check_a_score_and_clock.csv | row label 'Fourth quarter' [Drives included] | same value, written as a word in the source |
| 0.048 | 09_check_a_score_and_clock.csv | row 6 (Rest of the game, with overtime / Points the offense scored on the drive / Turnover on downs) [Same-band gap] | same value |

> With the field position comparisons done, sub-questions 10 to 12 check whether the gaps between start groups hold up.

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | (label, not a data value) | sub-question number | label |
| 12 | (label, not a data value) | sub-question number | label |

### Exploratory analysis > Sub-question 9: How much of the takeaway group's gap is left once drives are compared within the same band? > figure caption

> Compared within the same 10-yard bands, the gap in average points after a takeaway shrinks from 0.94 to 0.47 vs turnover on downs drives, and from 0.99 to -0.10 vs other drives

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | codebook.md | line 21 (`field_band`) [Label] | same text |
| 0.94 | 09_overall_and_same_band_gap.csv | row Points / Turnover on downs [Overall gap] = 0.942 | rounded to 2 decimals |
| 0.47 | 09_overall_and_same_band_gap.csv | row Points / Turnover on downs [Same-band gap] = 0.466 | rounded to 2 decimals |
| 0.99 | 09_overall_and_same_band_gap.csv | row Points / Other [Overall gap] = 0.99 | same value |
| -0.10 | 09_overall_and_same_band_gap.csv | row Points / Other [Same-band gap] = -0.102 | rounded to 2 decimals |

> Within the same 10-yard bands, drives after a takeaway average 0.36 more points than drives after a turnover on downs in the 4th quarter, compared with 0.05 more in the rest of the game

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | codebook.md | line 21 (`field_band`) [Label] | same text |
| 0.36 | 09_check_a_score_and_clock.csv | row Fourth quarter / Points / Turnover on downs [Same-band gap] = 0.364 | rounded to 2 decimals |
| 4 | 09_check_a_score_and_clock.csv | row label 'Fourth quarter' [Drives included] | same value, written as a word in the source |
| 0.05 | 09_check_a_score_and_clock.csv | row 6 (Rest of the game, with overtime / Points the offense scored on the drive / Turnover on downs) [Same-band gap] | same value, rounded |

### Exploratory analysis > Sub-question 10: Is the same-band gap similar in every season?

> The points gap ranges from 0.073 to 0.837 vs TOD, and from -0.616 to 0.101 vs Other.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.073 | 10_same_band_gap_by_season.csv | row 1 (Points the offense scored on the drive / Turnover on downs / points) [Same-band gap] | same value |
| 0.837 | 10_same_band_gap_by_season.csv | row 5 (Points the offense scored on the drive / Turnover on downs / points) [Same-band gap] | same value |
| -0.616 | 10_same_band_gap_by_season.csv | row 8 (Points the offense scored on the drive / Other / points) [Same-band gap] | same value |
| 0.101 | 10_same_band_gap_by_season.csv | row 9 (Points the offense scored on the drive / Other / points) [Same-band gap] | same value |

### Exploratory analysis > Sub-question 11: Does the answer change when special teams takeaways are left out?

> Table gives the takeaway averages and same-band gaps with and without the muffed-kick drives (2,922 and 2,840 takeaway drives).

| Number | Source file | Cell | How |
|---|---|---|---|
| 2,922 | 11_without_muffed_kicks.csv | row 1 (All takeaways / Points the offense scored on the drive / Turnover on downs) [Takeaway drives] | same value |
| 2,840 | 11_without_muffed_kicks.csv | row 2 (Without muffed kicks / Points the offense scored on the drive / Turnover on downs) [Takeaway drives] | same value |

> Mean points per takeaway drive go from 2.948 to 2.926, and the touchdown rate from 31.72% to 31.55%.

| Number | Source file | Cell | How |
|---|---|---|---|
| 2.948 | 11_without_muffed_kicks.csv | row 1 (All takeaways / Points the offense scored on the drive / Turnover on downs) [Takeaway average] | same value |
| 2.926 | 11_without_muffed_kicks.csv | row 2 (Without muffed kicks / Points the offense scored on the drive / Turnover on downs) [Takeaway average] | same value |
| 31.72 | 11_without_muffed_kicks.csv | row 5 (All takeaways / Drive ended in the offense's touchdown / Turnover on downs) [Takeaway average] | same value, rounded |
| 31.55 | 11_without_muffed_kicks.csv | row 6 (Without muffed kicks / Drive ended in the offense's touchdown / Turnover on downs) [Takeaway average] | same value, rounded |

> The points gap changed by only 0.014 vs TOD and 0.023 vs Other.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.014 | 11_without_muffed_kicks.csv | row Without muffed kicks / Points / Turnover on downs [Same-band gap] 0.480 minus row All takeaways 0.466 | difference of two cells |
| 0.023 | 11_without_muffed_kicks.csv | row Without muffed kicks / Points / Other [Same-band gap] -0.079 minus row All takeaways -0.102 | difference of two cells |

### Exploratory analysis > Sub-question 12: Do drives with unusual starting situations change the answer?

> Table also gives the same-band gaps without drives in unusual situations: score margins above 21 points, under 120 seconds left in the half or in overtime, or either one (2,450 takeaway drives remain when both are left out).

| Number | Source file | Cell | How |
|---|---|---|---|
| 21 | 12b_without_unusual_situations.csv | row 2 (Without: Margin above 21 points either way / Points the offense scored on the drive / Turnover on downs) [Drives included] | same value |
| 120 | 12b_without_unusual_situations.csv | row 3 (Without: Under 120 seconds left in the half or overtime / Points the offense scored on the drive / Turnover on downs) [Drives included] | same value |
| 2,450 | 12b_without_unusual_situations.csv | row 4 (Without: Either one / Points the offense scored on the drive / Turnover on downs) [Takeaway drives] | same value |

> The gap goes from 0.466 to 0.333 vs TOD, and from -0.102 to -0.131 vs Other.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.466 | 12b_without_unusual_situations.csv | row 1 (All drives / Points the offense scored on the drive / Turnover on downs) [Same-band gap] | same value |
| 0.333 | 12b_without_unusual_situations.csv | row 4 (Without: Either one / Points the offense scored on the drive / Turnover on downs) [Same-band gap] | same value |
| -0.102 | 12b_without_unusual_situations.csv | row 5 (All drives / Points the offense scored on the drive / Other) [Same-band gap] | same value |
| -0.131 | 12b_without_unusual_situations.csv | row 8 (Without: Either one / Points the offense scored on the drive / Other) [Same-band gap] | same value |

### Exploratory analysis > Correlation matrix > figure caption

> Of all the variables in the study known at the start of a drive, yards from the end zone has the strongest correlation with points (-0.22)

| Number | Source file | Cell | How |
|---|---|---|---|
| -0.22 | correlation_pairs.csv | row 13 (Points the offense scored on the drive / Yards to the opponent's end zone at the start of the drive / No) [Correlation] | same value, rounded |

### Exploratory analysis > Correlation matrix

> Among variables that are known at the start of the drive, yards to the end zone has the strongest relationship with points scored (-0.22).

| Number | Source file | Cell | How |
|---|---|---|---|
| -0.22 | correlation_pairs.csv | row 13 (Points the offense scored on the drive / Yards to the opponent's end zone at the start of the drive / No) [Correlation] | same value, rounded |

> Starting a drive after a takeaway is strongly tied to closer starting field position (-0.44), which shows why field position needs to be held fixed when making comparisons among starting groups.

| Number | Source file | Cell | How |
|---|---|---|---|
| -0.44 | correlation_pairs.csv | row 6 (Yards to the opponent's end zone at the start of the drive / Drive started after a takeaway / No) [Correlation] | same value, rounded |

### Predictive models

> Two linear regression models were fitted on all 28,403 drives.

| Number | Source file | Cell | How |
|---|---|---|---|
| 28,403 | model_points_fit.csv | row Drives used [Value] = 28403 | same value |

> The points model predicts the points scored on the drive (0 to 8), and the scoring model, a linear probability model, predicts whether the drive ends in a touchdown or field goal.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 27 (`points`) [Allowed values] | range of the allowed values (0, 3, 6, 7, 8) |
| 8 | codebook.md | line 27 (`points`) [Allowed values] | range of the allowed values (0, 3, 6, 7, 8) |

### Predictive models > Points model (regression)

> Each extra yard to the end zone goes with 0.0410 fewer points, holding the other predictors fixed (Table).

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.0410 | model_points_estimates.csv | row yards_to_end_zone [Estimate] = -0.0409829 | rounded to 4 decimals; sign written as 'fewer' |

> Each extra point in the pregame spread goes with 0.0539 more points, holding the other predictors fixed.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.0539 | model_points_estimates.csv | row spread_offense [Estimate] = 0.053894 | rounded to 4 decimals |

> Each extra second left in the half goes with 0.000409 more points, holding the other predictors fixed.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.000409 | model_points_estimates.csv | row half_seconds_left [Estimate] = 0.000409442 | rounded to 6 decimals |

> Each extra point in the score margin goes with 0.0122 fewer points scored, holding the other predictors fixed.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.0122 | model_points_estimates.csv | row score_margin [Estimate] = -0.0122357 | rounded to 4 decimals; sign written as 'fewer' |

> Among drives without a first-play deep pass, drives after a takeaway are predicted to score 0.1388 more points than Other drives, holding all other predictors fixed.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.1388 | model_points_estimates.csv | row start_typetakeaway [Estimate] = 0.138777 | rounded to 4 decimals |

> Drives after a turnover on downs are predicted to score 0.2458 fewer points than Other drives, holding all other predictors fixed.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.2458 | model_points_estimates.csv | row start_typeturnover_on_downs [Estimate] = -0.245768 | rounded to 4 decimals; sign written as 'less' |

> Drives for the home team are predicted to score 0.0281 more points than drives for the away team, holding all other predictors fixed.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.0281 | model_points_estimates.csv | row home_offense [Estimate] = 0.0280997 | rounded to 4 decimals |

> For home offense, the 95% range includes 0, so the direction is not settled.

| Number | Source file | Cell | How |
|---|---|---|---|
| 95 | model_points_estimates.csv | header [95% low] / [95% high] | same text |
| 0 | model_points_estimates.csv | row home_offense [95% low] = -0.03845 and [95% high] is above 0 | reading of two cells |

> Among drives that did not start after a takeaway, drives with a first-play deep pass are predicted to score 0.5514 more points than drives without a first-play deep pass, holding all other predictors fixed.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.5514 | model_points_estimates.csv | row first_play_deep [Estimate] = 0.551439 | rounded to 4 decimals |

> The predicted gap between drives with and without a first-play deep pass is 0.0583 points smaller after a takeaway (0.4931) than on drives that did not start after a takeaway (0.5514), holding all other predictors fixed.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.0583 | model_points_estimates.csv | row first_play_deep:after_takeaway [Estimate] = -0.0583105 | rounded to 4 decimals; sign written as 'smaller' |
| 0.4931 | model_points_estimates.csv | row first_play_deep [Estimate] 0.551439 minus row first_play_deep:after_takeaway 0.0583105 = 0.4931 | difference of two cells, rounded to 4 decimals |
| 0.5514 | model_points_estimates.csv | row first_play_deep [Estimate] = 0.551439 | rounded to 4 decimals |

> The 95% range includes 0, so the direction is not settled.

| Number | Source file | Cell | How |
|---|---|---|---|
| 95 | model_points_estimates.csv | header [95% low] / [95% high] | same text |
| 0 | model_points_estimates.csv | row first_play_deep:after_takeaway [95% low] = -0.5744 and [95% high] = 0.4578: the range crosses 0 | reading of two cells |

> With an R-squared of 0.071 and a typical error of 2.76 points, the model accounts for 7.1% of the variation in points between drives, leaving most of the variation unexplained.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.071 | model_points_fit.csv | row 2 (R-squared / 0.0710) [Value] | same value |
| 2.76 | model_points_fit.csv | row 3 (Root mean squared error (points) / 2.761) [Value] | same value, rounded |
| 7.1 | model_points_fit.csv | row 2 (R-squared / 0.0710) [Value] | proportion x 100 (percent) |

> The typical error of 2.76 is the usual size of a miss (Figures and).

| Number | Source file | Cell | How |
|---|---|---|---|
| 2.76 | model_points_fit.csv | row 3 (Root mean squared error (points) / 2.761) [Value] | same value, rounded |

### Predictive models > Points model (regression) > figure caption

> The points model never predicts more than 5.8 points, so it falls short on every touchdown drive

| Number | Source file | Cell | How |
|---|---|---|---|
| 5.8 | model_points_fit.csv | row Largest prediction (points) [Value] = 5.793 | rounded to 1 decimal |

> The points model's typical miss is 2.76 points, more than the 2.06 points an average drive scores

| Number | Source file | Cell | How |
|---|---|---|---|
| 2.76 | model_points_fit.csv | row 3 (Root mean squared error (points) / 2.761) [Value] | same value, rounded |
| 2.06 | model_points_fit.csv | row 8 (Mean actual points / 2.062) [Value] | same value, rounded |

### Predictive models > Scoring model (linear probability model)

> Each extra yard to the end zone goes with 0.782 fewer percentage points in the probability of scoring, holding all other predictors fixed (Table).

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.782 | model_score_estimates.csv | row 2 (yards_to_end_zone / Yards to the opponent's end zone at the start of the drive / ) [Estimate (percentage points)] | same value without its sign (the sentence says 'fewer' or 'lower') |

> Each extra point on the pregame spread goes with 0.776 more percentage points in the probability of scoring, holding the other predictors fixed.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.776 | model_score_estimates.csv | row 3 (spread_offense / Pregame point spread from the offense's side / ) [Estimate (percentage points)] | same value, rounded |

> Each extra second left in the half goes with 0.00586 more percentage points in the probability of scoring, holding the other predictors fixed.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.00586 | model_score_estimates.csv | row 4 (half_seconds_left / Seconds left in the half at the start of the drive / ) [Estimate (percentage points)] | same value, rounded |

> Each extra point in the score margin goes with 0.059 fewer percentage points in the probability of scoring, holding the other predictors fixed.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.059 | model_score_estimates.csv | row 5 (score_margin / Offense's score minus defense's score at the start of the drive / ) [Estimate (percentage points)] | same value without its sign (the sentence says 'fewer' or 'lower') |

> Drives after a takeaway are predicted to have a scoring probability 2.40 percentage points higher than Other drives, holding all other predictors fixed.

| Number | Source file | Cell | How |
|---|---|---|---|
| 2.40 | model_score_estimates.csv | row 6 (start_typetakeaway / Started after a takeaway / Other starts) [Estimate (percentage points)] | same value, rounded |

> Drives after a turnover on downs are predicted to have a scoring probability 4.59 percentage points lower than Other drives, holding all other predictors fixed.

| Number | Source file | Cell | How |
|---|---|---|---|
| 4.59 | model_score_estimates.csv | row 7 (start_typeturnover_on_downs / Started after a turnover on downs / Other starts) [Estimate (percentage points)] | same value without its sign (the sentence says 'fewer' or 'lower') |

> Drives for the home team are predicted to have a scoring probability 0.36 percentage points higher than drives for the away team, holding all other predictors fixed.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.36 | model_score_estimates.csv | row 8 (home_offense / Offense is the home team / Away offense) [Estimate (percentage points)] | same value, rounded |

> The 95% range includes 0, so the direction is not settled.

| Number | Source file | Cell | How |
|---|---|---|---|
| 95 | model_points_estimates.csv | header [95% low] / [95% high] | same text |
| 0 | model_score_estimates.csv | row home_offense [95% low] = -0.007658 and [95% high] = 0.01488: the range crosses 0 | reading of two cells |

> The scoring model has an R-squared of 0.0791 and is right 4.2 percentage points more often than always guessing "no score" (Figure).

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.0791 | model_score_fit.csv | row 2 (R-squared / 0.0791) [Value] | same value |
| 4.2 | model_score_fit.csv | row Classified correctly 65.36% minus row Correct by always guessing 61.21% = 4.15 | difference of two cells, rounded to 1 decimal |

> With a cutoff of 0.5, the scoring model classified 18,565 of 28,403 drives correctly (65.36%), compared with 17,385 (61.21%) by always guessing "no score" (see the classification table, Table).

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.5 | model_score_fit.csv | row 10 (Classified correctly (cutoff 0.5) / 18565 of 28403 (65.36%)) [Measure] | same value |
| 18,565 | model_score_fit.csv | row 10 (Classified correctly (cutoff 0.5) / 18565 of 28403 (65.36%)) [Value] | same value |
| 28,403 | model_score_fit.csv | row 10 (Classified correctly (cutoff 0.5) / 18565 of 28403 (65.36%)) [Value] | same value |
| 65.36 | model_score_fit.csv | row 10 (Classified correctly (cutoff 0.5) / 18565 of 28403 (65.36%)) [Value] | same value |
| 17,385 | model_score_fit.csv | row 11 (Correct by always guessing the more common category (no score) / 17385 of 28403 (61.21%)) [Value] | same value |
| 61.21 | model_score_fit.csv | row 11 (Correct by always guessing the more common category (no score) / 17385 of 28403 (61.21%)) [Value] | same value |

> Of the 28,403 predicted probabilities, only 20 fell outside the range of 0 to 1 (0.07%), so this weakness of the linear probability model does not have much of a practical effect.

| Number | Source file | Cell | How |
|---|---|---|---|
| 28,403 | model_score_fit.csv | row Drives used [Value] = 28403 | same value |
| 20 | model_score_fit.csv | row Predictions below 0 or above 1 [Value] = 20 (0.07%) | same value |
| 0 | model_score_fit.csv | row 'Predictions below 0 or above 1' [Measure] | same text |
| 1 | model_score_fit.csv | row 'Predictions below 0 or above 1' [Measure] | same text |
| 0.07 | model_score_fit.csv | row 9 (Predictions below 0 or above 1 / 20 (0.07%)) [Value] | same value |

### Predictive models > Scoring model (linear probability model) > figure caption

> The scoring model predicted a score for 24.9% of the drives that scored, compared with 9.0% of the drives that did not

| Number | Source file | Cell | How |
|---|---|---|---|
| 24.9 | model_score_classification.csv | row Yes (0.5 or more) [Actual yes] 2743 divided by row Total [Actual yes] 11018 = 24.90% | ratio of two cells x 100, rounded to 1 decimal |
| 9.0 | model_score_classification.csv | row Yes (0.5 or more) [Actual no] 1563 divided by row Total [Actual no] 17385 = 8.99% | ratio of two cells x 100, rounded to 1 decimal |

### Predictive models > Predictions for three cases

> In the same game situation (an away team that was a 3-point underdog, trailing by 4 with 480 seconds left in the half), a drive after a takeaway that starts at midfield is predicted to score 2.71 points, compared with 1.54 points predicted for a drive starting at the offense's own 25, which is a difference of 1.16 points (Table).

| Number | Source file | Cell | How |
|---|---|---|---|
| 3 | model_scenarios.csv | rows 1-3 [Pregame spread] = -3 (an underdog by 3) | same value, sign written as 'underdog' |
| 4 | model_scenarios.csv | rows 1-3 [Score margin] = -4 (trailing by 4) | same value, sign written as 'trailing' |
| 480 | model_scenarios.csv | rows 1-3 [Seconds left in the half] = 480 | same value |
| 2.71 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Predicted points] | same value, rounded |
| 1.54 | model_scenarios.csv | row 3 (3. Ordinary drive (after a kickoff) / Other / No) [Predicted points] | same value, rounded |
| 25 | model_scenarios.csv | row 3 [Yards to the end zone] = 75; own 25 = 100 - 75 | conversion of one cell (100 minus 75) |
| 1.16 | model_scenarios.csv | row 1 [Predicted points] 2.706 minus row 3 1.543 = 1.163 | difference of two cells, rounded to 2 decimals |

> Most of this gap comes from the difference in starting field position, not the takeaway term (0.14).

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.14 | model_points_estimates.csv | row start_typetakeaway [Estimate] = 0.138777 | rounded to 2 decimals |

> With a first-play deep pass, the prediction rises to 3.20 points, but with only 126 takeaway drives to pull from, the estimate is uncertain.

| Number | Source file | Cell | How |
|---|---|---|---|
| 3.20 | model_scenarios.csv | row 2 (2. Takeaway, deep shot / Takeaway / Yes) [Predicted points] | same value, rounded |
| 126 | model_plan_deep_pass.csv | row 3 (After a takeaway / points / Deep pass) [Drives] | same value |

> The scoring model predicts a 0.5258 probability of a score for both takeaway drives, which are the same because the deep pass is not in the scoring model, compared with 0.3063 for the drive starting at the offense's own 25.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.5258 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Predicted probability of a score] | same value |
| 0.3063 | model_scenarios.csv | row 3 (3. Ordinary drive (after a kickoff) / Other / No) [Predicted probability of a score] | same value |
| 25 | model_scenarios.csv | row 3 [Yards to the end zone] = 75; own 25 = 100 - 75 | conversion of one cell (100 minus 75) |

### Predictive models > Signs that surprised me

> Based on simple averages, these drives score slightly more than Other drives (2.01 vs 1.96 points), while also typically starting closer at 62 yards from the end zone compared with 75.

| Number | Source file | Cell | How |
|---|---|---|---|
| 2.01 | 03a_points_by_start.csv | row Turnover on downs [Mean] = 2.006 | rounded to 2 decimals |
| 1.96 | 03a_points_by_start.csv | row 3 (Other / No) [Mean] | same value, rounded |
| 62 | 05a_start_position_by_start.csv | row 2 (Turnover on downs / Yards to the opponent's end zone at the start of the drive / No) [Median] | same value |
| 75 | 05a_start_position_by_start.csv | row Other [Median] = 75 | same value |

> First-play deep pass: I expected that this would be negative because deep passes are harder to complete, but the slope was positive (0.5514 points).

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.5514 | model_points_fit.csv | row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) [Value] | same value |

> Deep pass x takeaway: Only 126 takeaway drives opened with a deep pass, and the range runs from -0.574 to 0.458 points.

| Number | Source file | Cell | How |
|---|---|---|---|
| 126 | model_plan_deep_pass.csv | row 3 (After a takeaway / points / Deep pass) [Drives] | same value |
| -0.574 | model_points_estimates.csv | row 10 (first_play_deep:after_takeaway / Deep first pass x started after a takeaway / ) [95% low] | same value, rounded |
| 0.458 | model_points_estimates.csv | row 10 (first_play_deep:after_takeaway / Deep first pass x started after a takeaway / ) [95% high] | same value, rounded |

### Findings and recommendations

> Compared with turnover-on-downs drives, there is still a small gap within the same bands (0.47 points), and it is larger in the 4th quarter than in the rest of the game.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.47 | 09_overall_and_same_band_gap.csv | row Points / Turnover on downs [Same-band gap] = 0.466 | rounded to 2 decimals |
| 4 | 09_check_a_score_and_clock.csv | row label 'Fourth quarter' [Drives included] | same value, written as a word in the source |

> In the points model, takeaway drives score slightly more than Other drives (0.14 points), while in the same-band comparison they score slightly less (-0.10 points).

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.14 | model_points_estimates.csv | row start_typetakeaway [Estimate] = 0.138777 | rounded to 2 decimals |
| -0.10 | 09_overall_and_same_band_gap.csv | row Points / Other [Same-band gap] = -0.102 | rounded to 2 decimals |

> The two differ in what they hold fixed: the models also hold the score margin, pregame spread and time left fixed, and use exact yards instead of 10-yard bands.

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | codebook.md | line 21 (`field_band`) [Label] | same text |

> Either way, the takeaway effect is small relative to the typical miss (2.76 points).

| Number | Source file | Cell | How |
|---|---|---|---|
| 2.76 | model_points_fit.csv | row 3 (Root mean squared error (points) / 2.761) [Value] | same value, rounded |

> The play caller should call post-takeaway drives based on field position and game situation rather than an assumed boost in momentum, and could further inspect 4th-quarter drives after a turnover on downs.

| Number | Source file | Cell | How |
|---|---|---|---|
| 4 | 09_check_a_score_and_clock.csv | row label 'Fourth quarter' [Drives included] | same value, written as a word in the source |

### Limitations

> Multiple bands close to the end zone hold fewer than 30 drives in some groups.

| Number | Source file | Cell | How |
|---|---|---|---|
| 30 | 07a_points_by_start_and_band.csv | header [Fewer than 30 drives] | same text |

> Neither model predicts turnovers, so the 10% turnover limit in the prescriptive statement can only be checked against observed rates.

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | proposal.md | line 22 (Constraint: ... stays below 10%) and line 24 (Statement: ... under 10%) | same value |

> After a takeaway, drives that opened with a deep pass ended in a turnover 16.67% of the time (21 of 126 drives), compared with 7.87% for drives without one (220 of 2,796).

| Number | Source file | Cell | How |
|---|---|---|---|
| 16.67 | model_turnover_rates.csv | row 1 (After a takeaway / Deep pass / No) [Turnover rate (percent)] | same value |
| 21 | model_turnover_rates.csv | row 1 (After a takeaway / Deep pass / No) [Turnovers] | same value |
| 126 | model_turnover_rates.csv | row 1 (After a takeaway / Deep pass / No) [Drives] | same value |
| 7.87 | model_turnover_rates.csv | row 2 (After a takeaway / Not a deep pass / No) [Turnover rate (percent)] | same value |
| 220 | model_turnover_rates.csv | row After a takeaway / Not a deep pass [Turnovers] = 220 | same value |
| 2,796 | model_turnover_rates.csv | row 2 (After a takeaway / Not a deep pass / No) [Drives] | same value |

> Limit on sub-question 11.

| Number | Source file | Cell | How |
|---|---|---|---|
| 11 | (label, not a data value) | sub-question number | label |

> Only part of the special-teams takeaways can be identified: muffed punts, kickoffs and field goals (82 drives).

| Number | Source file | Cell | How |
|---|---|---|---|
| 82 | codebook.md | start-label table: MUFFED_PUNT 79 + MUFFED_KICKOFF 2 + MUFFED_FG 1 = 82 (also 11_without_muffed_kicks.csv: 2,922 minus 2,840) | sum of three cells |

> Fumbles lost on kick and punt returns are recorded the same way as fumbles on offensive plays, so about 73 of them cannot be separated.

| Number | Source file | Cell | How |
|---|---|---|---|
| 73 | cleaning_plan.md | line 30, step 9 (What counts as a takeaway): also leaves out 73 fumbles lost on kick and punt returns | same value |

### Next steps

> In BUAN 381, these models could be tested on drives they were not fitted to: fit them on 2021-2024, predict 2025, and compare them with simple baselines.

| Number | Source file | Cell | How |
|---|---|---|---|
| 381 | (label, not a data value) | course number | label |
| 2021 | (label, not a data value) | a proposed way to test the models in BUAN 381, not a result | label |
| 2024 | (label, not a data value) | a proposed way to test the models in BUAN 381, not a result | label |
| 2025 | (label, not a data value) | a proposed way to test the models in BUAN 381, not a result | label |

> The prescriptive question (how often to throw a deep pass on the first play after a takeaway, to maximize expected points while keeping turnover risk under 10%) would need a model of turnover risk; data on called deep passes rather than only thrown ones, so that sacks and pass-rush pressures are included; and plays assigned by chance in practice or simulation.

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | proposal.md | line 22 (Constraint: ... stays below 10%) and line 24 (Statement: ... under 10%) | same value |

> Decision: How often to call a deep pass (20+ air yards) on the first play after a takeaway

| Number | Source file | Cell | How |
|---|---|---|---|
| 20 | codebook.md | line 31 (`first_play_deep`) [Label] | same text |

> Constraint: Chance of the drive ending in a turnover (lost fumble or interception) stays below 10%

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | proposal.md | line 22 (Constraint: ... stays below 10%) and line 24 (Statement: ... under 10%) | same value |

> Prescriptive statement: With these predictions based on drives from the 2021-2025 NFL regular seasons, the play caller must decide how often he should call a deep pass of 20+ air yards on the first play of post-takeaway drives to maximize his offense's expected points per drive, while keeping the chance of the drive ending in a turnover under 10%.

| Number | Source file | Cell | How |
|---|---|---|---|
| 2021 | codebook.md | line 13 (`season`) [Allowed values] | same range |
| 2025 | codebook.md | line 13 (`season`) [Allowed values] | same range |
| 20 | codebook.md | line 31 (`first_play_deep`) [Label] | same text |
| 10 | proposal.md | line 22 (Constraint: ... stays below 10%) and line 24 (Statement: ... under 10%) | same value |

> This would allow him to determine a 20+ air yard pass rate in his game plan before the game starts.

| Number | Source file | Cell | How |
|---|---|---|---|
| 20 | codebook.md | line 31 (`first_play_deep`) [Label] | same text |

### AI-use statement

> I used Claude Code (Anthropic's Claude, model Claude Opus 5.5) as an AI assistant on this project.

| Number | Source file | Cell | How |
|---|---|---|---|
| 5.5 | (label, not a data value) | model name (AI-use statement) | label |

> I checked its work by approving each cleaning step and model before it ran, comparing reported numbers with the saved tables, relying on scripts that stop when a number does not match the plan and on 29 automatic data tests, and re-running everything from the raw data with one master script.

| Number | Source file | Cell | How |
|---|---|---|---|
| 29 | README.md | line 88, script table row 5: Runs 29 tests on the processed data | same value |

### Title page

> BUAN 314 - Dr. Levkoff

| Number | Source file | Cell | How |
|---|---|---|---|
| 314 | (label, not a data value) | course number | label |

> December 17, 2026

| Number | Source file | Cell | How |
|---|---|---|---|
| 17 | (label, not a data value) | date of the report | label |
| 2026 | (label, not a data value) | date of the report | label |

> Interactive report: [GitHub Pages address, to be added after Part 11]

| Number | Source file | Cell | How |
|---|---|---|---|
| 11 | (label, not a data value) | part of the assignment | label |

### References

> year = 2026 ,

| Number | Source file | Cell | How |
|---|---|---|---|
| 2026 | data_provenance.md | Citation record: Carl S, Baldwin B (2026) | same text |
| 2026 | data_provenance.md | Citation record: Carl S, Baldwin B (2026) | same text |

> note = (built with nflfastR 6.0.0.9002). nflverse, . Licensed CC-BY-4.0. Accessed 7 December 2026.

| Number | Source file | Cell | How |
|---|---|---|---|
| 6.0.0.9002 | data_provenance.md | Citation record (text) | same text |
| 4.0 | data_provenance.md | Citation record: license CC-BY-4.0 | same text |
| 7 | data_provenance.md | Citation record: 'Accessed 7 December 2026' | same text |
| 2026 | data_provenance.md | Citation record: 'Accessed 7 December 2026' | same text |

> note = R package version 6.0.0.9003, .

| Number | Source file | Cell | How |
|---|---|---|---|
| 6.0.0.9003 | data_provenance.md | Citation record (text) | same text |

### Table: key_variables

> start_type | How the drive started, in three groups | none | takeaway; turnover_on_downs; other (Cleaning plan, steps 9 and 10)

| Number | Source file | Cell | How |
|---|---|---|---|
| 9 | codebook.md | line 19 (`after_takeaway`) [Allowed values] | same value |
| 10 | codebook.md | line 42 (BLOCKED_PUNT,_DOWNS) [Drives] | same value |

> yards_to_end_zone | Yards to the opponent's end zone at the start of the drive | Yards | 1 to 99 (Rules: the ball is between the goal lines)

| Number | Source file | Cell | How |
|---|---|---|---|
| 1 | codebook.md | line 20 (`yards_to_end_zone`) [Allowed values] | same value |
| 99 | codebook.md | line 20 (`yards_to_end_zone`) [Allowed values] | same value |

> field_band | 10-yard band of the starting position | Yards to the end zone | 1 to 10; 11 to 20; 21 to 30; 31 to 40; 41 to 50; 51 to 60; 61 to 70; 71 to 80; 81 to 90; 91 to 99 (Cleaning plan, step 11 (written "1 to 10" so Excel does not read it as a date))

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | codebook.md | line 21 (`field_band`) [Label] | same text |
| 1 | codebook.md | line 20 (`yards_to_end_zone`) [Allowed values] | same value |
| 10 | codebook.md | line 21 (`field_band`) [Label] | same value |
| 11 | codebook.md | line 20 (`yards_to_end_zone`) [Transformation] | same value |
| 20 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 21 | codebook.md | line 3 [text] | same value |
| 30 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 31 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 40 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 41 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 50 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 51 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 60 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 61 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 70 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 71 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 80 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 81 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 90 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 91 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 99 | codebook.md | line 20 (`yards_to_end_zone`) [Allowed values] | same value |
| 11 | codebook.md | line 20 (`yards_to_end_zone`) [Transformation] | same value |
| 1 | codebook.md | line 11 (`game_id`) [Allowed values] | same value |
| 10 | codebook.md | line 17 (`start_type`) [Allowed values] | same value |

> points | Points the offense scored on the drive | Points | 0, 3, 6, 7, 8 (Rules: field goal 3; touchdown 6 plus 0, 1 or 2 on the try)

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 3 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 6 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 7 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 8 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 3 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 6 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 0 | codebook.md | line 12 (`drive_number`) [Missing] | same value |
| 1 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 2 | codebook.md | line 27 (`points`) [Allowed values] | same value |

> touchdown | Drive ended in the offense's touchdown | none | 0 = no, 1 = yes; 1 only with 6 to 8 points (Cleaning plan, step 13)

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 1 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 1 | codebook.md | line 12 (`drive_number`) [Allowed values] | same value |
| 6 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 8 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 13 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |

> any_score | Drive ended in a touchdown or field goal by the offense | none | 0 = no, 1 = yes; 1 exactly when points are above 0 (Cleaning plan, step 13)

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 12 (`drive_number`) [Missing] | same value |
| 1 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 1 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 0 | codebook.md | line 15 (`offense`) [Missing] | same value |
| 13 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |

> half_seconds_left | Seconds left in the half at the start of the drive | Seconds | 0 to 1,800; in overtime 0 to 600 (Rules: two 15-minute quarters per half, 10-minute regular season overtime)

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 23 (`half_seconds_left`) [Allowed values] | same value |
| 1,800 | codebook.md | line 23 (`half_seconds_left`) [Allowed values] | same value |
| 0 | codebook.md | line 23 (`half_seconds_left`) [Allowed values] | same value |
| 600 | codebook.md | line 23 (`half_seconds_left`) [Allowed values] | same value |
| 15 | codebook.md | line 23 (`half_seconds_left`) [Allowed values] | same value |
| 10 | codebook.md | line 23 (`half_seconds_left`) [Allowed values] | same value |

> home_offense | Offense is the home team | none | 0 = no, 1 = yes (Cleaning plan, step 18)

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |
| 1 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |
| 18 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |

> spread_offense | Pregame point spread from the offense's side | Points | Multiples of 0.5; positive means the offense was favored (Point spreads are quoted in half points)

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.5 | codebook.md | line 26 (`spread_offense`) [Allowed values] | same value |

> first_play_deep | First counted play was a pass thrown 20 or more air yards | none | 0 = no, 1 = yes (Cleaning plan, steps 15 and 16)

| Number | Source file | Cell | How |
|---|---|---|---|
| 20 | codebook.md | line 31 (`first_play_deep`) [Label] | same text |
| 0 | codebook.md | line 31 (`first_play_deep`) [Allowed values] | same value |
| 1 | codebook.md | line 20 (`yards_to_end_zone`) [Allowed values] | same value |
| 15 | codebook.md | line 18 (`start_detail`) [Notes] | same value |
| 16 | codebook.md | line 31 (`first_play_deep`) [Allowed values] | same value |

> turnover | Drive ended with the offense losing the ball on an interception or fumble | none | 0 = no, 1 = yes; never 1 together with touchdown (Cleaning plan, step 14)

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 15 (`offense`) [Missing] | same value |
| 1 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |
| 1 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 14 | codebook.md | line 30 (`turnover`) [Allowed values] | same value |

### Table: points_model

> Term | Compared with | Estimate | Standard error | 95% low | 95% high | p-value

| Number | Source file | Cell | How |
|---|---|---|---|
| 95 | model_points_estimates.csv | header [95% low] | same value |
| 95 | model_points_estimates.csv | header [95% low] | same value |

> Constant | | 4.532 | 0.09499 | 4.346 | 4.719 | <0.001

| Number | Source file | Cell | How |
|---|---|---|---|
| 4.532 | model_points_estimates.csv | row 1 ((Intercept) / Constant / ) [Estimate] | same value, rounded |
| 0.09499 | model_points_estimates.csv | row 1 ((Intercept) / Constant / ) [Standard error] | same value |
| 4.346 | model_points_estimates.csv | row 1 ((Intercept) / Constant / ) [95% low] | same value |
| 4.719 | model_points_estimates.csv | row 1 ((Intercept) / Constant / ) [95% high] | same value |
| 0.001 | model_points_estimates.csv | row 2 (yards_to_end_zone / Yards to the opponent's end zone at the start of the drive / ) [p-value] is below 0.001 for this row | printed as <0.001 |

> Yards to the opponent's end zone at the start of the drive | | -0.04098 | 0.001186 | -0.04331 | -0.03866 | <0.001

| Number | Source file | Cell | How |
|---|---|---|---|
| -0.04098 | model_points_estimates.csv | row 2 (yards_to_end_zone / Yards to the opponent's end zone at the start of the drive / ) [Estimate] | same value, rounded |
| 0.001186 | model_points_estimates.csv | row 2 (yards_to_end_zone / Yards to the opponent's end zone at the start of the drive / ) [Standard error] | same value |
| -0.04331 | model_points_estimates.csv | row 2 (yards_to_end_zone / Yards to the opponent's end zone at the start of the drive / ) [95% low] | same value |
| -0.03866 | model_points_estimates.csv | row 2 (yards_to_end_zone / Yards to the opponent's end zone at the start of the drive / ) [95% high] | same value |
| 0.001 | model_points_estimates.csv | row 2 (yards_to_end_zone / Yards to the opponent's end zone at the start of the drive / ) [p-value] is below 0.001 for this row | printed as <0.001 |

> Pregame point spread from the offense's side | | 0.05389 | 0.002865 | 0.04828 | 0.05951 | <0.001

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.05389 | model_points_estimates.csv | row 3 (spread_offense / Pregame point spread from the offense's side / ) [Estimate] | same value, rounded |
| 0.002865 | model_points_estimates.csv | row 3 (spread_offense / Pregame point spread from the offense's side / ) [Standard error] | same value |
| 0.04828 | model_points_estimates.csv | row 3 (spread_offense / Pregame point spread from the offense's side / ) [95% low] | same value |
| 0.05951 | model_points_estimates.csv | row 3 (spread_offense / Pregame point spread from the offense's side / ) [95% high] | same value |
| 0.001 | model_points_estimates.csv | row 2 (yards_to_end_zone / Yards to the opponent's end zone at the start of the drive / ) [p-value] is below 0.001 for this row | printed as <0.001 |

> Seconds left in the half at the start of the drive | | 0.0004094 | 0.00002924 | 0.0003521 | 0.0004668 | <0.001

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.0004094 | model_points_estimates.csv | row 4 (half_seconds_left / Seconds left in the half at the start of the drive / ) [Estimate] | same value, rounded |
| 0.00002924 | model_points_estimates.csv | row 4 (half_seconds_left / Seconds left in the half at the start of the drive / ) [Standard error] | same value |
| 0.0003521 | model_points_estimates.csv | row 4 (half_seconds_left / Seconds left in the half at the start of the drive / ) [95% low] | same value |
| 0.0004668 | model_points_estimates.csv | row 4 (half_seconds_left / Seconds left in the half at the start of the drive / ) [95% high] | same value |
| 0.001 | model_points_estimates.csv | row 2 (yards_to_end_zone / Yards to the opponent's end zone at the start of the drive / ) [p-value] is below 0.001 for this row | printed as <0.001 |

> Offense's score minus defense's score at the start of the drive | | -0.01224 | 0.001727 | -0.01562 | -0.008850 | <0.001

| Number | Source file | Cell | How |
|---|---|---|---|
| -0.01224 | model_points_estimates.csv | row 5 (score_margin / Offense's score minus defense's score at the start of the drive / ) [Estimate] | same value, rounded |
| 0.001727 | model_points_estimates.csv | row 5 (score_margin / Offense's score minus defense's score at the start of the drive / ) [Standard error] | same value |
| -0.01562 | model_points_estimates.csv | row 5 (score_margin / Offense's score minus defense's score at the start of the drive / ) [95% low] | same value |
| -0.008850 | model_points_estimates.csv | row 5 (score_margin / Offense's score minus defense's score at the start of the drive / ) [95% high] | same value |
| 0.001 | model_points_estimates.csv | row 2 (yards_to_end_zone / Yards to the opponent's end zone at the start of the drive / ) [p-value] is below 0.001 for this row | printed as <0.001 |

> Started after a takeaway | Other starts | 0.1388 | 0.06260 | 0.01607 | 0.2615 | 0.027

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.1388 | model_points_estimates.csv | row 6 (start_typetakeaway / Started after a takeaway / Other starts) [Estimate] | same value, rounded |
| 0.06260 | model_points_estimates.csv | row 6 (start_typetakeaway / Started after a takeaway / Other starts) [Standard error] | same value |
| 0.01607 | model_points_estimates.csv | row 6 (start_typetakeaway / Started after a takeaway / Other starts) [95% low] | same value |
| 0.2615 | model_points_estimates.csv | row 6 (start_typetakeaway / Started after a takeaway / Other starts) [95% high] | same value |
| 0.027 | model_points_estimates.csv | row 6 (start_typetakeaway / Started after a takeaway / Other starts) [p-value] | same value, rounded |

> Started after a turnover on downs | Other starts | -0.2458 | 0.07808 | -0.3988 | -0.09273 | 0.002

| Number | Source file | Cell | How |
|---|---|---|---|
| -0.2458 | model_points_estimates.csv | row 7 (start_typeturnover_on_downs / Started after a turnover on downs / Other starts) [Estimate] | same value, rounded |
| 0.07808 | model_points_estimates.csv | row 7 (start_typeturnover_on_downs / Started after a turnover on downs / Other starts) [Standard error] | same value |
| -0.3988 | model_points_estimates.csv | row 7 (start_typeturnover_on_downs / Started after a turnover on downs / Other starts) [95% low] | same value |
| -0.09273 | model_points_estimates.csv | row 7 (start_typeturnover_on_downs / Started after a turnover on downs / Other starts) [95% high] | same value |
| 0.002 | model_points_estimates.csv | row 7 (start_typeturnover_on_downs / Started after a turnover on downs / Other starts) [p-value] | same value, rounded |

> Offense is the home team | Away offense | 0.02810 | 0.03395 | -0.03845 | 0.09465 | 0.408

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.02810 | model_points_fit.csv | row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) [Value] | same value |
| 0.03395 | model_points_estimates.csv | row 8 (home_offense / Offense is the home team / Away offense) [Standard error] | same value |
| -0.03845 | model_points_estimates.csv | row 8 (home_offense / Offense is the home team / Away offense) [95% low] | same value |
| 0.09465 | model_points_estimates.csv | row 8 (home_offense / Offense is the home team / Away offense) [95% high] | same value |
| 0.408 | model_points_estimates.csv | row 8 (home_offense / Offense is the home team / Away offense) [p-value] | same value |

> First counted play was a pass thrown 20 or more air yards | First play not a deep pass | 0.5514 | 0.07778 | 0.3990 | 0.7039 | <0.001

| Number | Source file | Cell | How |
|---|---|---|---|
| 20 | codebook.md | line 31 (`first_play_deep`) [Label] | same text |
| 0.5514 | model_points_fit.csv | row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) [Value] | same value |
| 0.07778 | model_points_estimates.csv | row 9 (first_play_deep / First counted play was a pass thrown 20 or more air yards / First play not a deep pass) [Standard error] | same value |
| 0.3990 | model_points_estimates.csv | row 9 (first_play_deep / First counted play was a pass thrown 20 or more air yards / First play not a deep pass) [95% low] | same value |
| 0.7039 | model_points_estimates.csv | row 9 (first_play_deep / First counted play was a pass thrown 20 or more air yards / First play not a deep pass) [95% high] | same value |
| 0.001 | model_points_estimates.csv | row 2 (yards_to_end_zone / Yards to the opponent's end zone at the start of the drive / ) [p-value] is below 0.001 for this row | printed as <0.001 |

> Deep first pass x started after a takeaway | | -0.05831 | 0.2633 | -0.5744 | 0.4578 | 0.825

| Number | Source file | Cell | How |
|---|---|---|---|
| -0.05831 | model_points_estimates.csv | row 10 (first_play_deep:after_takeaway / Deep first pass x started after a takeaway / ) [Estimate] | same value, rounded |
| 0.2633 | model_points_estimates.csv | row 10 (first_play_deep:after_takeaway / Deep first pass x started after a takeaway / ) [Standard error] | same value |
| -0.5744 | model_points_estimates.csv | row 10 (first_play_deep:after_takeaway / Deep first pass x started after a takeaway / ) [95% low] | same value |
| 0.4578 | model_points_estimates.csv | row 10 (first_play_deep:after_takeaway / Deep first pass x started after a takeaway / ) [95% high] | same value |
| 0.825 | model_points_estimates.csv | row 10 (first_play_deep:after_takeaway / Deep first pass x started after a takeaway / ) [p-value] | same value |

> 7 L 15.6cm Fit. R-squared: 0.0710; Root mean squared error (points): 2.761; Drives used: 28,403; Drives left out for missing values: 0; Smallest prediction (points): -0.435; Largest prediction (points): 5.793; Mean actual points: 2.062; Standard deviation of actual points: 2.865

| Number | Source file | Cell | How |
|---|---|---|---|
| 7 | model_points_fit.csv | row 2 (R-squared / 0.0710) [Value] | proportion x 100 (percent) |
| 15 | model_points_fit.csv | row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) minus row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) [Value] | difference of two cells |
| 0.0710 | model_points_fit.csv | row 2 (R-squared / 0.0710) [Value] | same value |
| 2.761 | model_points_fit.csv | row 3 (Root mean squared error (points) / 2.761) [Value] | same value |
| 28,403 | model_points_estimates.csv | row 4 (half_seconds_left / Seconds left in the half at the start of the drive / ) [Drives] | same value |
| 0 | model_points_fit.csv | row 5 (Drives left out for missing values / 0) [Value] | same value |
| -0.435 | model_points_fit.csv | row 6 (Smallest prediction (points) / -0.435) [Value] | same value |
| 5.793 | model_points_fit.csv | row 7 (Largest prediction (points) / 5.793) [Value] | same value |
| 2.062 | model_points_fit.csv | row 8 (Mean actual points / 2.062) [Value] | same value |
| 2.865 | model_points_fit.csv | row 9 (Standard deviation of actual points / 2.865) [Value] | same value |

> 7 L 15.6cm Fitted equation. Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]

| Number | Source file | Cell | How |
|---|---|---|---|
| 7 | model_points_fit.csv | row 2 (R-squared / 0.0710) [Value] | proportion x 100 (percent) |
| 15 | model_points_fit.csv | row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) minus row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) [Value] | difference of two cells |
| 4.5325 | model_points_fit.csv | row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) [Value] | same value |
| 0.0410 | model_points_fit.csv | row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) [Value] | same value |
| 0.0539 | model_points_fit.csv | row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) [Value] | same value |
| 0.000409 | model_points_fit.csv | row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) [Value] | same value |
| 0.0122 | model_points_fit.csv | row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) [Value] | same value |
| 0.1388 | model_points_fit.csv | row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) [Value] | same value |
| 0.2458 | model_points_fit.csv | row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) [Value] | same value |
| 0.0281 | model_points_fit.csv | row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) [Value] | same value |
| 0.5514 | model_points_fit.csv | row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) [Value] | same value |
| 20 | codebook.md | line 31 (`first_play_deep`) [Label] | same text |
| 0.0583 | model_points_fit.csv | row 1 (Fitted equation / Predicted points = 4.5325 - 0.0410 x [Yards to the opponent's end zone at the start of the drive] + 0.0539 x [Pregame point spread from the offense's side] + 0.000409 x [Seconds left in the half at the start of the drive] - 0.0122 x [Offense's score minus defense's score at the start of the drive] + 0.1388 x [Started after a takeaway] - 0.2458 x [Started after a turnover on downs] + 0.0281 x [Offense is the home team] + 0.5514 x [First counted play was a pass thrown 20 or more air yards] - 0.0583 x [Deep first pass x started after a takeaway]) [Value] | same value |

### Table: score_model

> Term | Compared with | Estimate | Standard error | 95% low | 95% high | p-value

| Number | Source file | Cell | How |
|---|---|---|---|
| 95 | model_score_estimates.csv | header [95% low] | same value |
| 95 | model_score_estimates.csv | header [95% low] | same value |

> Constant | | 88.55 | 1.605 | 85.41 | 91.70 | <0.001

| Number | Source file | Cell | How |
|---|---|---|---|
| 88.55 | model_score_estimates.csv | row 1 ((Intercept) / Constant / ) [Estimate (percentage points)] | same value, rounded |
| 1.605 | model_score_estimates.csv | row 1 ((Intercept) / Constant / ) [Standard error] | source cell x 100 (the table shows percentage points), rounded |
| 85.41 | model_score_estimates.csv | row 1 ((Intercept) / Constant / ) [95% low] | source cell x 100 (the table shows percentage points), rounded |
| 91.70 | model_score_estimates.csv | row 1 ((Intercept) / Constant / ) [95% high] | source cell x 100 (the table shows percentage points), rounded |
| 0.001 | model_score_estimates.csv | row 7 (start_typeturnover_on_downs / Started after a turnover on downs / Other starts) [p-value] is below 0.001 for this row | printed as <0.001 |

> Yards to the opponent's end zone at the start of the drive | | -0.7819 | 0.02009 | -0.8213 | -0.7426 | <0.001

| Number | Source file | Cell | How |
|---|---|---|---|
| -0.7819 | model_score_estimates.csv | row 2 (yards_to_end_zone / Yards to the opponent's end zone at the start of the drive / ) [Estimate (percentage points)] | same value, rounded |
| 0.02009 | model_score_estimates.csv | row 2 (yards_to_end_zone / Yards to the opponent's end zone at the start of the drive / ) [Standard error] | source cell x 100 (the table shows percentage points), rounded |
| -0.8213 | model_score_estimates.csv | row 2 (yards_to_end_zone / Yards to the opponent's end zone at the start of the drive / ) [95% low] | source cell x 100 (the table shows percentage points), rounded |
| -0.7426 | model_score_estimates.csv | row 2 (yards_to_end_zone / Yards to the opponent's end zone at the start of the drive / ) [95% high] | source cell x 100 (the table shows percentage points), rounded |
| 0.001 | model_score_fit.csv | row 1 (Fitted equation / Predicted probability of a score = 0.88551 - 0.00782 x [p-value] is below 0.001 for this row | printed as <0.001 |

> Pregame point spread from the offense's side | | 0.7758 | 0.04850 | 0.6807 | 0.8709 | <0.001

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.7758 | model_score_estimates.csv | row 3 (spread_offense / Pregame point spread from the offense's side / ) [Estimate (percentage points)] | same value, rounded |
| 0.04850 | model_score_estimates.csv | row 3 (spread_offense / Pregame point spread from the offense's side / ) [Standard error] | source cell x 100 (the table shows percentage points), rounded |
| 0.6807 | model_score_estimates.csv | row 3 (spread_offense / Pregame point spread from the offense's side / ) [95% low] | source cell x 100 (the table shows percentage points), rounded |
| 0.8709 | model_score_estimates.csv | row 3 (spread_offense / Pregame point spread from the offense's side / ) [95% high] | source cell x 100 (the table shows percentage points), rounded |
| 0.001 | model_score_fit.csv | row 1 (Fitted equation / Predicted probability of a score = 0.88551 - 0.00782 x [p-value] is below 0.001 for this row | printed as <0.001 |

> Seconds left in the half at the start of the drive | | 0.005863 | 0.0004945 | 0.004893 | 0.006832 | <0.001

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.005863 | model_score_estimates.csv | row 4 (half_seconds_left / Seconds left in the half at the start of the drive / ) [Estimate (percentage points)] | same value, rounded |
| 0.0004945 | model_score_estimates.csv | row 4 (half_seconds_left / Seconds left in the half at the start of the drive / ) [Standard error] | source cell x 100 (the table shows percentage points), rounded |
| 0.004893 | model_score_estimates.csv | row 4 (half_seconds_left / Seconds left in the half at the start of the drive / ) [95% low] | source cell x 100 (the table shows percentage points), rounded |
| 0.006832 | model_score_estimates.csv | row 4 (half_seconds_left / Seconds left in the half at the start of the drive / ) [95% high] | source cell x 100 (the table shows percentage points), rounded |
| 0.001 | model_score_fit.csv | row 1 (Fitted equation / Predicted probability of a score = 0.88551 - 0.00782 x [p-value] is below 0.001 for this row | printed as <0.001 |

> Offense's score minus defense's score at the start of the drive | | -0.05859 | 0.02924 | -0.1159 | -0.001268 | 0.045

| Number | Source file | Cell | How |
|---|---|---|---|
| -0.05859 | model_score_estimates.csv | row 5 (score_margin / Offense's score minus defense's score at the start of the drive / ) [Estimate (percentage points)] | same value, rounded |
| 0.02924 | model_score_estimates.csv | row 5 (score_margin / Offense's score minus defense's score at the start of the drive / ) [Standard error] | source cell x 100 (the table shows percentage points), rounded |
| -0.1159 | model_score_estimates.csv | row 5 (score_margin / Offense's score minus defense's score at the start of the drive / ) [95% low] | source cell x 100 (the table shows percentage points), rounded |
| -0.001268 | model_score_estimates.csv | row 5 (score_margin / Offense's score minus defense's score at the start of the drive / ) [95% high] | source cell x 100 (the table shows percentage points), rounded |
| 0.045 | model_score_estimates.csv | row 5 (score_margin / Offense's score minus defense's score at the start of the drive / ) [p-value] | same value, rounded |

> Started after a takeaway | Other starts | 2.403 | 1.039 | 0.3656 | 4.440 | 0.021

| Number | Source file | Cell | How |
|---|---|---|---|
| 2.403 | model_score_estimates.csv | row 6 (start_typetakeaway / Started after a takeaway / Other starts) [Estimate (percentage points)] | same value, rounded |
| 1.039 | model_score_estimates.csv | row 6 (start_typetakeaway / Started after a takeaway / Other starts) [Standard error] | source cell x 100 (the table shows percentage points), rounded |
| 0.3656 | model_score_estimates.csv | row 6 (start_typetakeaway / Started after a takeaway / Other starts) [95% low] | source cell x 100 (the table shows percentage points), rounded |
| 4.440 | model_score_estimates.csv | row 6 (start_typetakeaway / Started after a takeaway / Other starts) [95% high] | source cell x 100 (the table shows percentage points), rounded |
| 0.021 | model_score_estimates.csv | row 6 (start_typetakeaway / Started after a takeaway / Other starts) [p-value] | same value, rounded |

> Started after a turnover on downs | Other starts | -4.588 | 1.322 | -7.179 | -1.996 | <0.001

| Number | Source file | Cell | How |
|---|---|---|---|
| -4.588 | model_score_estimates.csv | row 7 (start_typeturnover_on_downs / Started after a turnover on downs / Other starts) [Estimate (percentage points)] | same value, rounded |
| 1.322 | model_score_estimates.csv | row 7 (start_typeturnover_on_downs / Started after a turnover on downs / Other starts) [Standard error] | source cell x 100 (the table shows percentage points), rounded |
| -7.179 | model_score_estimates.csv | row 7 (start_typeturnover_on_downs / Started after a turnover on downs / Other starts) [95% low] | source cell x 100 (the table shows percentage points), rounded |
| -1.996 | model_score_estimates.csv | row 7 (start_typeturnover_on_downs / Started after a turnover on downs / Other starts) [95% high] | source cell x 100 (the table shows percentage points), rounded |
| 0.001 | model_score_estimates.csv | row 7 (start_typeturnover_on_downs / Started after a turnover on downs / Other starts) [p-value] is below 0.001 for this row | printed as <0.001 |

> Offense is the home team | Away offense | 0.3611 | 0.5750 | -0.7658 | 1.488 | 0.530

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.3611 | model_score_estimates.csv | row 8 (home_offense / Offense is the home team / Away offense) [Estimate (percentage points)] | same value, rounded |
| 0.5750 | model_score_estimates.csv | row 8 (home_offense / Offense is the home team / Away offense) [Standard error] | source cell x 100 (the table shows percentage points), rounded |
| -0.7658 | model_score_estimates.csv | row 8 (home_offense / Offense is the home team / Away offense) [95% low] | source cell x 100 (the table shows percentage points), rounded |
| 1.488 | model_score_estimates.csv | row 8 (home_offense / Offense is the home team / Away offense) [95% high] | source cell x 100 (the table shows percentage points), rounded |
| 0.530 | model_score_estimates.csv | row 8 (home_offense / Offense is the home team / Away offense) [p-value] | same value |

> 7 L 15.6cm Fit. R-squared: 0.0791; Drives used: 28,403; Drives left out for missing values: 0; Smallest predicted probability: -0.0150; Largest predicted probability: 1.0854; Predictions below 0: 3 (0.01%); Predictions above 1: 17 (0.06%); Predictions below 0 or above 1: 20 (0.07%); Classified correctly (cutoff 0.5): 18565 of 28403 (65.36%); Correct by always guessing the more common category (no score): 17385 of 28403 (61.21%); Share of yes drives in the data: 0.387917; Average predicted probability: 0.387917

| Number | Source file | Cell | How |
|---|---|---|---|
| 7 | model_score_fit.csv | row 9 (Predictions below 0 or above 1 / 20 (0.07%)) [Value] | source cell x 100 (the table shows percentage points), rounded |
| 15 | model_score_fit.csv | row 1 (Fitted equation / Predicted probability of a score = 0.88551 - 0.00782 x [Yards to the opponent's end zone at the start of the drive] + 0.00776 x [Pregame point spread from the offense's side] + 0.0000586 x [Seconds left in the half at the start of the drive] - 0.00059 x [Offense's score minus defense's score at the start of the drive] + 0.02403 x [Started after a takeaway] - 0.04588 x [Started after a turnover on downs] + 0.00361 x [Offense is the home team]) divided by row 1 (Fitted equation / Predicted probability of a score = 0.88551 - 0.00782 x [Yards to the opponent's end zone at the start of the drive] + 0.00776 x [Pregame point spread from the offense's side] + 0.0000586 x [Seconds left in the half at the start of the drive] - 0.00059 x [Offense's score minus defense's score at the start of the drive] + 0.02403 x [Started after a takeaway] - 0.04588 x [Started after a turnover on downs] + 0.00361 x [Offense is the home team]) [Value] | ratio of two cells x 100 |
| 0.0791 | model_score_fit.csv | row 2 (R-squared / 0.0791) [Value] | same value |
| 28,403 | model_score_estimates.csv | row 4 (half_seconds_left / Seconds left in the half at the start of the drive / ) [Drives] | same value |
| 0 | model_score_fit.csv | row 4 (Drives left out for missing values / 0) [Value] | same value |
| -0.0150 | model_score_fit.csv | row 5 (Smallest predicted probability / -0.0150) [Value] | same value |
| 1.0854 | model_score_fit.csv | row 6 (Largest predicted probability / 1.0854) [Value] | same value |
| 0 | model_score_fit.csv | row 9 (Predictions below 0 or above 1 / 20 (0.07%)) [Measure] | same value |
| 3 | model_score_fit.csv | row 7 (Predictions below 0 / 3 (0.01%)) [Value] | same value |
| 0.01 | model_score_fit.csv | row 7 (Predictions below 0 / 3 (0.01%)) [Value] | same value |
| 1 | model_score_fit.csv | row 9 (Predictions below 0 or above 1 / 20 (0.07%)) [Measure] | same value |
| 17 | model_score_fit.csv | row 8 (Predictions above 1 / 17 (0.06%)) [Value] | same value |
| 0.06 | model_score_fit.csv | row 8 (Predictions above 1 / 17 (0.06%)) [Value] | same value |
| 0 | model_score_fit.csv | row 9 (Predictions below 0 or above 1 / 20 (0.07%)) [Measure] | same value |
| 1 | model_score_fit.csv | row 9 (Predictions below 0 or above 1 / 20 (0.07%)) [Measure] | same value |
| 20 | model_score_fit.csv | row 9 (Predictions below 0 or above 1 / 20 (0.07%)) [Value] | same value |
| 0.07 | model_score_fit.csv | row 9 (Predictions below 0 or above 1 / 20 (0.07%)) [Value] | same value |
| 0.5 | model_score_fit.csv | row 10 (Classified correctly (cutoff 0.5) / 18565 of 28403 (65.36%)) [Measure] | same value |
| 18565 | model_score_fit.csv | row 10 (Classified correctly (cutoff 0.5) / 18565 of 28403 (65.36%)) [Value] | same value |
| 28403 | model_score_fit.csv | row 11 (Correct by always guessing the more common category (no score) / 17385 of 28403 (61.21%)) [Value] | same value |
| 65.36 | model_score_fit.csv | row 10 (Classified correctly (cutoff 0.5) / 18565 of 28403 (65.36%)) [Value] | same value |
| 17385 | model_score_fit.csv | row 11 (Correct by always guessing the more common category (no score) / 17385 of 28403 (61.21%)) [Value] | same value |
| 28403 | model_score_fit.csv | row 11 (Correct by always guessing the more common category (no score) / 17385 of 28403 (61.21%)) [Value] | same value |
| 61.21 | model_score_fit.csv | row 11 (Correct by always guessing the more common category (no score) / 17385 of 28403 (61.21%)) [Value] | same value |
| 0.387917 | model_score_fit.csv | row 12 (Share of yes drives in the data / 0.387917) [Value] | same value |
| 0.387917 | model_score_fit.csv | row 12 (Share of yes drives in the data / 0.387917) [Value] | same value |

> 7 L 15.6cm Fitted equation. Predicted probability of a score = 0.88551 - 0.00782 x [Yards to the opponent's end zone at the start of the drive] + 0.00776 x [Pregame point spread from the offense's side] + 0.0000586 x [Seconds left in the half at the start of the drive] - 0.00059 x [Offense's score minus defense's score at the start of the drive] + 0.02403 x [Started after a takeaway] - 0.04588 x [Started after a turnover on downs] + 0.00361 x [Offense is the home team]

| Number | Source file | Cell | How |
|---|---|---|---|
| 7 | model_score_fit.csv | row 9 (Predictions below 0 or above 1 / 20 (0.07%)) [Value] | source cell x 100 (the table shows percentage points), rounded |
| 15 | model_score_fit.csv | row 1 (Fitted equation / Predicted probability of a score = 0.88551 - 0.00782 x [Yards to the opponent's end zone at the start of the drive] + 0.00776 x [Pregame point spread from the offense's side] + 0.0000586 x [Seconds left in the half at the start of the drive] - 0.00059 x [Offense's score minus defense's score at the start of the drive] + 0.02403 x [Started after a takeaway] - 0.04588 x [Started after a turnover on downs] + 0.00361 x [Offense is the home team]) divided by row 1 (Fitted equation / Predicted probability of a score = 0.88551 - 0.00782 x [Yards to the opponent's end zone at the start of the drive] + 0.00776 x [Pregame point spread from the offense's side] + 0.0000586 x [Seconds left in the half at the start of the drive] - 0.00059 x [Offense's score minus defense's score at the start of the drive] + 0.02403 x [Started after a takeaway] - 0.04588 x [Started after a turnover on downs] + 0.00361 x [Offense is the home team]) [Value] | ratio of two cells x 100 |
| 0.88551 | model_score_fit.csv | row 1 (Fitted equation / Predicted probability of a score = 0.88551 - 0.00782 x [Yards to the opponent's end zone at the start of the drive] + 0.00776 x [Pregame point spread from the offense's side] + 0.0000586 x [Seconds left in the half at the start of the drive] - 0.00059 x [Offense's score minus defense's score at the start of the drive] + 0.02403 x [Started after a takeaway] - 0.04588 x [Started after a turnover on downs] + 0.00361 x [Offense is the home team]) [Value] | same value |
| 0.00782 | model_score_fit.csv | row 1 (Fitted equation / Predicted probability of a score = 0.88551 - 0.00782 x [Yards to the opponent's end zone at the start of the drive] + 0.00776 x [Pregame point spread from the offense's side] + 0.0000586 x [Seconds left in the half at the start of the drive] - 0.00059 x [Offense's score minus defense's score at the start of the drive] + 0.02403 x [Started after a takeaway] - 0.04588 x [Started after a turnover on downs] + 0.00361 x [Offense is the home team]) [Value] | same value |
| 0.00776 | model_score_fit.csv | row 1 (Fitted equation / Predicted probability of a score = 0.88551 - 0.00782 x [Yards to the opponent's end zone at the start of the drive] + 0.00776 x [Pregame point spread from the offense's side] + 0.0000586 x [Seconds left in the half at the start of the drive] - 0.00059 x [Offense's score minus defense's score at the start of the drive] + 0.02403 x [Started after a takeaway] - 0.04588 x [Started after a turnover on downs] + 0.00361 x [Offense is the home team]) [Value] | same value |
| 0.0000586 | model_score_fit.csv | row 1 (Fitted equation / Predicted probability of a score = 0.88551 - 0.00782 x [Yards to the opponent's end zone at the start of the drive] + 0.00776 x [Pregame point spread from the offense's side] + 0.0000586 x [Seconds left in the half at the start of the drive] - 0.00059 x [Offense's score minus defense's score at the start of the drive] + 0.02403 x [Started after a takeaway] - 0.04588 x [Started after a turnover on downs] + 0.00361 x [Offense is the home team]) [Value] | same value |
| 0.00059 | model_score_fit.csv | row 1 (Fitted equation / Predicted probability of a score = 0.88551 - 0.00782 x [Yards to the opponent's end zone at the start of the drive] + 0.00776 x [Pregame point spread from the offense's side] + 0.0000586 x [Seconds left in the half at the start of the drive] - 0.00059 x [Offense's score minus defense's score at the start of the drive] + 0.02403 x [Started after a takeaway] - 0.04588 x [Started after a turnover on downs] + 0.00361 x [Offense is the home team]) [Value] | same value |
| 0.02403 | model_score_fit.csv | row 1 (Fitted equation / Predicted probability of a score = 0.88551 - 0.00782 x [Yards to the opponent's end zone at the start of the drive] + 0.00776 x [Pregame point spread from the offense's side] + 0.0000586 x [Seconds left in the half at the start of the drive] - 0.00059 x [Offense's score minus defense's score at the start of the drive] + 0.02403 x [Started after a takeaway] - 0.04588 x [Started after a turnover on downs] + 0.00361 x [Offense is the home team]) [Value] | same value |
| 0.04588 | model_score_fit.csv | row 1 (Fitted equation / Predicted probability of a score = 0.88551 - 0.00782 x [Yards to the opponent's end zone at the start of the drive] + 0.00776 x [Pregame point spread from the offense's side] + 0.0000586 x [Seconds left in the half at the start of the drive] - 0.00059 x [Offense's score minus defense's score at the start of the drive] + 0.02403 x [Started after a takeaway] - 0.04588 x [Started after a turnover on downs] + 0.00361 x [Offense is the home team]) [Value] | same value |
| 0.00361 | model_score_fit.csv | row 1 (Fitted equation / Predicted probability of a score = 0.88551 - 0.00782 x [Yards to the opponent's end zone at the start of the drive] + 0.00776 x [Pregame point spread from the offense's side] + 0.0000586 x [Seconds left in the half at the start of the drive] - 0.00059 x [Offense's score minus defense's score at the start of the drive] + 0.02403 x [Started after a takeaway] - 0.04588 x [Started after a turnover on downs] + 0.00361 x [Offense is the home team]) [Value] | same value |

### Table: classification

> Yes (0.5 or more) | 2,743 | 1,563 | 4,306

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.5 | model_score_classification.csv | row 1 (Yes (0.5 or more)) [Predicted] | same value |
| 2,743 | model_score_classification.csv | row 1 (Yes (0.5 or more)) [Actual yes] | same value |
| 1,563 | model_score_classification.csv | row 1 (Yes (0.5 or more)) [Actual no] | same value |
| 4,306 | model_score_classification.csv | row 1 (Yes (0.5 or more)) [Total] | same value |

> No (below 0.5) | 8,275 | 15,822 | 24,097

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.5 | model_score_classification.csv | row 2 (No (below 0.5)) [Predicted] | same value |
| 8,275 | model_score_classification.csv | row 2 (No (below 0.5)) [Actual yes] | same value |
| 15,822 | model_score_classification.csv | row 2 (No (below 0.5)) [Actual no] | same value |
| 24,097 | model_score_classification.csv | row 2 (No (below 0.5)) [Total] | same value |

> Total | 11,018 | 17,385 | 28,403

| Number | Source file | Cell | How |
|---|---|---|---|
| 11,018 | model_score_classification.csv | row 3 (Total) [Actual yes] | same value |
| 17,385 | model_score_classification.csv | row 3 (Total) [Actual no] | same value |
| 28,403 | model_score_classification.csv | row 3 (Total) [Total] | same value |

### Table: cases

> | 1. Takeaway, standard call | 2. Takeaway, deep shot | 3. Ordinary drive (after a kickoff)

| Number | Source file | Cell | How |
|---|---|---|---|
| 1 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Case] | same value |
| 2 | model_scenarios.csv | row 2 (2. Takeaway, deep shot / Takeaway / Yes) [Case] | same value |
| 3 | model_scenarios.csv | row 3 (3. Ordinary drive (after a kickoff) / Other / No) [Case] | same value |

> Yards to the end zone | 50 | 50 | 75

| Number | Source file | Cell | How |
|---|---|---|---|
| 50 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Yards to the end zone] | same value |
| 50 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Yards to the end zone] | same value |
| 75 | model_scenarios.csv | row 3 (3. Ordinary drive (after a kickoff) / Other / No) [Yards to the end zone] | same value |

> Score margin | -4 | -4 | -4

| Number | Source file | Cell | How |
|---|---|---|---|
| -4 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Score margin] | same value |
| -4 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Score margin] | same value |
| -4 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Score margin] | same value |

> Seconds left in the half | 480 | 480 | 480

| Number | Source file | Cell | How |
|---|---|---|---|
| 480 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Seconds left in the half] | same value |
| 480 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Seconds left in the half] | same value |
| 480 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Seconds left in the half] | same value |

> Pregame spread | -3 | -3 | -3

| Number | Source file | Cell | How |
|---|---|---|---|
| -3 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Pregame spread] | same value |
| -3 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Pregame spread] | same value |
| -3 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Pregame spread] | same value |

> Predicted points | 2.706 | 3.199 | 1.543

| Number | Source file | Cell | How |
|---|---|---|---|
| 2.706 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Predicted points] | same value |
| 3.199 | model_scenarios.csv | row 2 (2. Takeaway, deep shot / Takeaway / Yes) [Predicted points] | same value |
| 1.543 | model_scenarios.csv | row 3 (3. Ordinary drive (after a kickoff) / Other / No) [Predicted points] | same value |

> Predicted probability of a score | 0.5258 | 0.5258 | 0.3063

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.5258 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Predicted probability of a score] | same value |
| 0.5258 | model_scenarios.csv | row 1 (1. Takeaway, standard call / Takeaway / No) [Predicted probability of a score] | same value |
| 0.3063 | model_scenarios.csv | row 3 (3. Ordinary drive (after a kickoff) / Other / No) [Predicted probability of a score] | same value |

### Table: bands

> Mean points per drive and touchdown rate by 10-yard band and start group (TA = takeaway, TOD = turnover on downs, O = Other). * Fewer than 30 drives.

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | codebook.md | line 21 (`field_band`) [Label] | same text |
| 30 | 07a_points_by_start_and_band.csv | header [Fewer than 30 drives] | same value |

> 1 to 10 | 141 | 4* | 16* | 5.624 | 4.250 | 5.750 | 71.6 | 50.0 | 75.0

| Number | Source file | Cell | How |
|---|---|---|---|
| 1 | 07a_points_by_start_and_band.csv | row 1 (1 to 10 / Takeaway / No) [10-yard band of the starting position] | same value |
| 10 | 07a_points_by_start_and_band.csv | header [10-yard band of the starting position] | same value |
| 141 | 07a_points_by_start_and_band.csv | row 1 (1 to 10 / Takeaway / No) [Drives] | same value |
| 4 | 07a_points_by_start_and_band.csv | row 2 (1 to 10 / Turnover on downs / Yes) [Drives] | same value |
| 16 | 07a_points_by_start_and_band.csv | row 3 (1 to 10 / Other / Yes) [Drives] | same value |
| 5.624 | 07a_points_by_start_and_band.csv | row 1 (1 to 10 / Takeaway / No) [Mean points] | same value |
| 4.250 | 07a_points_by_start_and_band.csv | row 2 (1 to 10 / Turnover on downs / Yes) [Mean points] | same value |
| 5.750 | 07a_points_by_start_and_band.csv | row 3 (1 to 10 / Other / Yes) [Mean points] | same value |
| 71.6 | 08a_touchdown_by_start_and_band.csv | row 1 (1 to 10 / Takeaway / No) [Touchdown rate (percent)] | same value, rounded |
| 50.0 | 07a_points_by_start_and_band.csv | row 13 (41 to 50 / Takeaway / No) [10-yard band of the starting position] | same value |
| 75.0 | 08a_touchdown_by_start_and_band.csv | row 3 (1 to 10 / Other / Yes) [Touchdown rate (percent)] | same value |

> 11 to 20 | 243 | 23* | 30 | 4.519 | 4.696 | 5.300 | 48.6 | 43.5 | 66.7

| Number | Source file | Cell | How |
|---|---|---|---|
| 11 | 07a_points_by_start_and_band.csv | row 4 (11 to 20 / Takeaway / No) [10-yard band of the starting position] | same value |
| 20 | 07a_points_by_start_and_band.csv | row 4 (11 to 20 / Takeaway / No) [10-yard band of the starting position] | same value |
| 243 | 07a_points_by_start_and_band.csv | row 4 (11 to 20 / Takeaway / No) [Drives] | same value |
| 23 | 07a_points_by_start_and_band.csv | row 5 (11 to 20 / Turnover on downs / Yes) [Drives] | same value |
| 30 | 07a_points_by_start_and_band.csv | header [Fewer than 30 drives] | same value |
| 4.519 | 07a_points_by_start_and_band.csv | row 4 (11 to 20 / Takeaway / No) [Mean points] | same value |
| 4.696 | 07a_points_by_start_and_band.csv | row 5 (11 to 20 / Turnover on downs / Yes) [Mean points] | same value |
| 5.300 | 07a_points_by_start_and_band.csv | row 6 (11 to 20 / Other / No) [Mean points] | same value |
| 48.6 | 08a_touchdown_by_start_and_band.csv | row 4 (11 to 20 / Takeaway / No) [Touchdown rate (percent)] | same value, rounded |
| 43.5 | 08a_touchdown_by_start_and_band.csv | row 5 (11 to 20 / Turnover on downs / Yes) [Touchdown rate (percent)] | same value, rounded |
| 66.7 | 08a_touchdown_by_start_and_band.csv | row 6 (11 to 20 / Other / No) [Touchdown rate (percent)] | same value, rounded |

> 21 to 30 | 354 | 59 | 58 | 4.497 | 3.305 | 4.207 | 48.0 | 30.5 | 43.1

| Number | Source file | Cell | How |
|---|---|---|---|
| 21 | 07a_points_by_start_and_band.csv | row 7 (21 to 30 / Takeaway / No) [10-yard band of the starting position] | same value |
| 30 | 07a_points_by_start_and_band.csv | header [Fewer than 30 drives] | same value |
| 354 | 07a_points_by_start_and_band.csv | row 7 (21 to 30 / Takeaway / No) [Drives] | same value |
| 59 | 07a_points_by_start_and_band.csv | row 8 (21 to 30 / Turnover on downs / No) [Drives] | same value |
| 58 | 07a_points_by_start_and_band.csv | row 9 (21 to 30 / Other / No) [Drives] | same value |
| 4.497 | 07a_points_by_start_and_band.csv | row 7 (21 to 30 / Takeaway / No) [Mean points] | same value |
| 3.305 | 07a_points_by_start_and_band.csv | row 8 (21 to 30 / Turnover on downs / No) [Mean points] | same value |
| 4.207 | 07a_points_by_start_and_band.csv | row 9 (21 to 30 / Other / No) [Mean points] | same value |
| 48.0 | 08a_touchdown_by_start_and_band.csv | row 7 (21 to 30 / Takeaway / No) [Touchdown rate (percent)] | same value, rounded |
| 30.5 | 08a_touchdown_by_start_and_band.csv | row 8 (21 to 30 / Turnover on downs / No) [Touchdown rate (percent)] | same value, rounded |
| 43.1 | 08a_touchdown_by_start_and_band.csv | row 9 (21 to 30 / Other / No) [Touchdown rate (percent)] | same value, rounded |

> 31 to 40 | 391 | 140 | 167 | 3.547 | 2.543 | 3.725 | 36.6 | 21.4 | 37.1

| Number | Source file | Cell | How |
|---|---|---|---|
| 31 | 07a_points_by_start_and_band.csv | row 10 (31 to 40 / Takeaway / No) [10-yard band of the starting position] | same value |
| 40 | 07a_points_by_start_and_band.csv | row 10 (31 to 40 / Takeaway / No) [10-yard band of the starting position] | same value |
| 391 | 07a_points_by_start_and_band.csv | row 10 (31 to 40 / Takeaway / No) [Drives] | same value |
| 140 | 07a_points_by_start_and_band.csv | row 11 (31 to 40 / Turnover on downs / No) [Drives] | same value |
| 167 | 07a_points_by_start_and_band.csv | row 12 (31 to 40 / Other / No) [Drives] | same value |
| 3.547 | 07a_points_by_start_and_band.csv | row 10 (31 to 40 / Takeaway / No) [Mean points] | same value |
| 2.543 | 07a_points_by_start_and_band.csv | row 11 (31 to 40 / Turnover on downs / No) [Mean points] | same value |
| 3.725 | 07a_points_by_start_and_band.csv | row 12 (31 to 40 / Other / No) [Mean points] | same value |
| 36.6 | 08a_touchdown_by_start_and_band.csv | row 10 (31 to 40 / Takeaway / No) [Touchdown rate (percent)] | same value, rounded |
| 21.4 | 08a_touchdown_by_start_and_band.csv | row 11 (31 to 40 / Turnover on downs / No) [Touchdown rate (percent)] | same value, rounded |
| 37.1 | 08a_touchdown_by_start_and_band.csv | row 12 (31 to 40 / Other / No) [Touchdown rate (percent)] | same value, rounded |

> 41 to 50 | 352 | 178 | 585 | 3.082 | 2.652 | 2.762 | 32.4 | 27.5 | 29.7

| Number | Source file | Cell | How |
|---|---|---|---|
| 41 | 07a_points_by_start_and_band.csv | row 13 (41 to 50 / Takeaway / No) [10-yard band of the starting position] | same value |
| 50 | 07a_points_by_start_and_band.csv | row 13 (41 to 50 / Takeaway / No) [10-yard band of the starting position] | same value |
| 352 | 07a_points_by_start_and_band.csv | row 13 (41 to 50 / Takeaway / No) [Drives] | same value |
| 178 | 07a_points_by_start_and_band.csv | row 14 (41 to 50 / Turnover on downs / No) [Drives] | same value |
| 585 | 07a_points_by_start_and_band.csv | row 15 (41 to 50 / Other / No) [Drives] | same value |
| 3.082 | 07a_points_by_start_and_band.csv | row 13 (41 to 50 / Takeaway / No) [Mean points] | same value |
| 2.652 | 07a_points_by_start_and_band.csv | row 14 (41 to 50 / Turnover on downs / No) [Mean points] | same value |
| 2.762 | 07a_points_by_start_and_band.csv | row 15 (41 to 50 / Other / No) [Mean points] | same value |
| 32.4 | 08a_touchdown_by_start_and_band.csv | row 13 (41 to 50 / Takeaway / No) [Touchdown rate (percent)] | same value, rounded |
| 27.5 | 08a_touchdown_by_start_and_band.csv | row 14 (41 to 50 / Turnover on downs / No) [Touchdown rate (percent)] | same value, rounded |
| 29.7 | 08a_touchdown_by_start_and_band.csv | row 15 (41 to 50 / Other / No) [Touchdown rate (percent)] | same value, rounded |

> 51 to 60 | 355 | 263 | 1,572 | 2.532 | 2.300 | 2.590 | 25.9 | 25.5 | 28.6

| Number | Source file | Cell | How |
|---|---|---|---|
| 51 | 07a_points_by_start_and_band.csv | row 16 (51 to 60 / Takeaway / No) [10-yard band of the starting position] | same value |
| 60 | 07a_points_by_start_and_band.csv | row 16 (51 to 60 / Takeaway / No) [10-yard band of the starting position] | same value |
| 355 | 07a_points_by_start_and_band.csv | row 16 (51 to 60 / Takeaway / No) [Drives] | same value |
| 263 | 07a_points_by_start_and_band.csv | row 17 (51 to 60 / Turnover on downs / No) [Drives] | same value |
| 1,572 | 07a_points_by_start_and_band.csv | row 18 (51 to 60 / Other / No) [Drives] | same value |
| 2.532 | 07a_points_by_start_and_band.csv | row 16 (51 to 60 / Takeaway / No) [Mean points] | same value |
| 2.300 | 07a_points_by_start_and_band.csv | row 17 (51 to 60 / Turnover on downs / No) [Mean points] | same value |
| 2.590 | 07a_points_by_start_and_band.csv | row 18 (51 to 60 / Other / No) [Mean points] | same value |
| 25.9 | 08a_touchdown_by_start_and_band.csv | row 16 (51 to 60 / Takeaway / No) [Touchdown rate (percent)] | same value, rounded |
| 25.5 | 08a_touchdown_by_start_and_band.csv | row 17 (51 to 60 / Turnover on downs / No) [Touchdown rate (percent)] | same value, rounded |
| 28.6 | 08a_touchdown_by_start_and_band.csv | row 18 (51 to 60 / Other / No) [Touchdown rate (percent)] | same value, rounded |

> 61 to 70 | 317 | 260 | 5,721 | 1.864 | 1.758 | 2.198 | 18.3 | 19.2 | 24.6

| Number | Source file | Cell | How |
|---|---|---|---|
| 61 | 07a_points_by_start_and_band.csv | row 19 (61 to 70 / Takeaway / No) [10-yard band of the starting position] | same value |
| 70 | 07a_points_by_start_and_band.csv | row 19 (61 to 70 / Takeaway / No) [10-yard band of the starting position] | same value |
| 317 | 07a_points_by_start_and_band.csv | row 19 (61 to 70 / Takeaway / No) [Drives] | same value |
| 260 | 07a_points_by_start_and_band.csv | row 20 (61 to 70 / Turnover on downs / No) [Drives] | same value |
| 5,721 | 07a_points_by_start_and_band.csv | row 21 (61 to 70 / Other / No) [Drives] | same value |
| 1.864 | 07a_points_by_start_and_band.csv | row 19 (61 to 70 / Takeaway / No) [Mean points] | same value |
| 1.758 | 07a_points_by_start_and_band.csv | row 20 (61 to 70 / Turnover on downs / No) [Mean points] | same value |
| 2.198 | 07a_points_by_start_and_band.csv | row 21 (61 to 70 / Other / No) [Mean points] | same value |
| 18.3 | 08a_touchdown_by_start_and_band.csv | row 19 (61 to 70 / Takeaway / No) [Touchdown rate (percent)] | same value, rounded |
| 19.2 | 08a_touchdown_by_start_and_band.csv | row 20 (61 to 70 / Turnover on downs / No) [Touchdown rate (percent)] | same value, rounded |
| 24.6 | 08a_touchdown_by_start_and_band.csv | row 21 (61 to 70 / Other / No) [Touchdown rate (percent)] | same value, rounded |

> 71 to 80 | 404 | 155 | 10,992 | 1.569 | 1.600 | 1.869 | 17.3 | 17.4 | 20.6

| Number | Source file | Cell | How |
|---|---|---|---|
| 71 | 07a_points_by_start_and_band.csv | row 22 (71 to 80 / Takeaway / No) [10-yard band of the starting position] | same value |
| 80 | 07a_points_by_start_and_band.csv | row 22 (71 to 80 / Takeaway / No) [10-yard band of the starting position] | same value |
| 404 | 07a_points_by_start_and_band.csv | row 22 (71 to 80 / Takeaway / No) [Drives] | same value |
| 155 | 07a_points_by_start_and_band.csv | row 23 (71 to 80 / Turnover on downs / No) [Drives] | same value |
| 10,992 | 07a_points_by_start_and_band.csv | row 24 (71 to 80 / Other / No) [Drives] | same value |
| 1.569 | 07a_points_by_start_and_band.csv | row 22 (71 to 80 / Takeaway / No) [Mean points] | same value |
| 1.600 | 07a_points_by_start_and_band.csv | row 23 (71 to 80 / Turnover on downs / No) [Mean points] | same value |
| 1.869 | 07a_points_by_start_and_band.csv | row 24 (71 to 80 / Other / No) [Mean points] | same value |
| 17.3 | 08a_touchdown_by_start_and_band.csv | row 22 (71 to 80 / Takeaway / No) [Touchdown rate (percent)] | same value, rounded |
| 17.4 | 08a_touchdown_by_start_and_band.csv | row 23 (71 to 80 / Turnover on downs / No) [Touchdown rate (percent)] | same value, rounded |
| 20.6 | 08a_touchdown_by_start_and_band.csv | row 24 (71 to 80 / Other / No) [Touchdown rate (percent)] | same value, rounded |

> 81 to 90 | 200 | 124 | 3,440 | 1.580 | 0.863 | 1.507 | 18.5 | 9.7 | 17.1

| Number | Source file | Cell | How |
|---|---|---|---|
| 81 | 07a_points_by_start_and_band.csv | row 25 (81 to 90 / Takeaway / No) [10-yard band of the starting position] | same value |
| 90 | 07a_points_by_start_and_band.csv | row 25 (81 to 90 / Takeaway / No) [10-yard band of the starting position] | same value |
| 200 | 07a_points_by_start_and_band.csv | row 25 (81 to 90 / Takeaway / No) [Drives] | same value |
| 124 | 07a_points_by_start_and_band.csv | row 26 (81 to 90 / Turnover on downs / No) [Drives] | same value |
| 3,440 | 07a_points_by_start_and_band.csv | row 27 (81 to 90 / Other / No) [Drives] | same value |
| 1.580 | 07a_points_by_start_and_band.csv | row 25 (81 to 90 / Takeaway / No) [Mean points] | same value |
| 0.863 | 07a_points_by_start_and_band.csv | row 26 (81 to 90 / Turnover on downs / No) [Mean points] | same value |
| 1.507 | 07a_points_by_start_and_band.csv | row 27 (81 to 90 / Other / No) [Mean points] | same value |
| 18.5 | 08a_touchdown_by_start_and_band.csv | row 25 (81 to 90 / Takeaway / No) [Touchdown rate (percent)] | same value |
| 9.7 | 08a_touchdown_by_start_and_band.csv | row 26 (81 to 90 / Turnover on downs / No) [Touchdown rate (percent)] | same value, rounded |
| 17.1 | 08a_touchdown_by_start_and_band.csv | row 27 (81 to 90 / Other / No) [Touchdown rate (percent)] | same value, rounded |

> 91 to 99 | 165 | 220 | 1,474 | 1.327 | 1.341 | 1.347 | 14.5 | 14.5 | 16.0

| Number | Source file | Cell | How |
|---|---|---|---|
| 91 | 07a_points_by_start_and_band.csv | row 28 (91 to 99 / Takeaway / No) [10-yard band of the starting position] | same value |
| 99 | 07a_points_by_start_and_band.csv | row 28 (91 to 99 / Takeaway / No) [10-yard band of the starting position] | same value |
| 165 | 07a_points_by_start_and_band.csv | row 28 (91 to 99 / Takeaway / No) [Drives] | same value |
| 220 | 07a_points_by_start_and_band.csv | row 29 (91 to 99 / Turnover on downs / No) [Drives] | same value |
| 1,474 | 07a_points_by_start_and_band.csv | row 30 (91 to 99 / Other / No) [Drives] | same value |
| 1.327 | 07a_points_by_start_and_band.csv | row 28 (91 to 99 / Takeaway / No) [Mean points] | same value |
| 1.341 | 07a_points_by_start_and_band.csv | row 29 (91 to 99 / Turnover on downs / No) [Mean points] | same value |
| 1.347 | 07a_points_by_start_and_band.csv | row 30 (91 to 99 / Other / No) [Mean points] | same value |
| 14.5 | 08a_touchdown_by_start_and_band.csv | row 28 (91 to 99 / Takeaway / No) [Touchdown rate (percent)] | same value, rounded |
| 14.5 | 08a_touchdown_by_start_and_band.csv | row 28 (91 to 99 / Takeaway / No) [Touchdown rate (percent)] | same value, rounded |
| 16.0 | 07a_points_by_start_and_band.csv | row 3 (1 to 10 / Other / Yes) [Drives] | same value |

### Table: seasons

> Same-band gaps by season: takeaway drives minus turnover-on-downs (TOD) or Other drives in the same 10-yard band.

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | codebook.md | line 21 (`field_band`) [Label] | same text |

> 2021 | 598 | 0.073 | 0.001 | -0.43 | -2.48

| Number | Source file | Cell | How |
|---|---|---|---|
| 2021 | 10_same_band_gap_by_season.csv | row 1 (Points the offense scored on the drive / Turnover on downs / points) [NFL season] | same value |
| 598 | 10_same_band_gap_by_season.csv | row 1 (Points the offense scored on the drive / Turnover on downs / points) [Takeaway drives] | same value |
| 0.073 | 10_same_band_gap_by_season.csv | row 1 (Points the offense scored on the drive / Turnover on downs / points) [Same-band gap] | same value |
| 0.001 | 10_same_band_gap_by_season.csv | row 6 (Points the offense scored on the drive / Other / points) [Same-band gap] | same value |
| -0.43 | 10_same_band_gap_by_season.csv | row 11 (Drive ended in the offense's touchdown / Turnover on downs / percentage points) [Same-band gap] | same value, rounded |
| -2.48 | 10_same_band_gap_by_season.csv | row 16 (Drive ended in the offense's touchdown / Other / percentage points) [Same-band gap] | same value |

> 2022 | 596 | 0.740 | -0.041 | 9.06 | -0.68

| Number | Source file | Cell | How |
|---|---|---|---|
| 2022 | 10_same_band_gap_by_season.csv | row 2 (Points the offense scored on the drive / Turnover on downs / points) [NFL season] | same value |
| 596 | 10_same_band_gap_by_season.csv | row 2 (Points the offense scored on the drive / Turnover on downs / points) [Takeaway drives] | same value |
| 0.740 | 10_same_band_gap_by_season.csv | row 2 (Points the offense scored on the drive / Turnover on downs / points) [Same-band gap] | same value |
| -0.041 | 10_same_band_gap_by_season.csv | row 7 (Points the offense scored on the drive / Other / points) [Same-band gap] | same value |
| 9.06 | 10_same_band_gap_by_season.csv | row 12 (Drive ended in the offense's touchdown / Turnover on downs / percentage points) [Same-band gap] | same value, rounded |
| -0.68 | 10_same_band_gap_by_season.csv | row 17 (Drive ended in the offense's touchdown / Other / percentage points) [Same-band gap] | same value, rounded |

> 2023 | 620 | 0.601 | -0.616 | 8.70 | -9.13

| Number | Source file | Cell | How |
|---|---|---|---|
| 2023 | 10_same_band_gap_by_season.csv | row 3 (Points the offense scored on the drive / Turnover on downs / points) [NFL season] | same value |
| 620 | 10_same_band_gap_by_season.csv | row 3 (Points the offense scored on the drive / Turnover on downs / points) [Takeaway drives] | same value |
| 0.601 | 10_same_band_gap_by_season.csv | row 3 (Points the offense scored on the drive / Turnover on downs / points) [Same-band gap] | same value |
| -0.616 | 10_same_band_gap_by_season.csv | row 8 (Points the offense scored on the drive / Other / points) [Same-band gap] | same value |
| 8.70 | 10_same_band_gap_by_season.csv | row 13 (Drive ended in the offense's touchdown / Turnover on downs / percentage points) [Same-band gap] | same value, rounded |
| -9.13 | 10_same_band_gap_by_season.csv | row 18 (Drive ended in the offense's touchdown / Other / percentage points) [Same-band gap] | same value, rounded |

> 2024 | 570 | 0.295 | 0.101 | 4.77 | -0.19

| Number | Source file | Cell | How |
|---|---|---|---|
| 2024 | 10_same_band_gap_by_season.csv | row 4 (Points the offense scored on the drive / Turnover on downs / points) [NFL season] | same value |
| 570 | 10_same_band_gap_by_season.csv | row 4 (Points the offense scored on the drive / Turnover on downs / points) [Takeaway drives] | same value |
| 0.295 | 10_same_band_gap_by_season.csv | row 4 (Points the offense scored on the drive / Turnover on downs / points) [Same-band gap] | same value |
| 0.101 | 10_same_band_gap_by_season.csv | row 9 (Points the offense scored on the drive / Other / points) [Same-band gap] | same value |
| 4.77 | 10_same_band_gap_by_season.csv | row 14 (Drive ended in the offense's touchdown / Turnover on downs / percentage points) [Same-band gap] | same value, rounded |
| -0.19 | 10_same_band_gap_by_season.csv | row 19 (Drive ended in the offense's touchdown / Other / percentage points) [Same-band gap] | same value, rounded |

> 2025 | 538 | 0.837 | 0.008 | 13.58 | -0.30

| Number | Source file | Cell | How |
|---|---|---|---|
| 2025 | 10_same_band_gap_by_season.csv | row 5 (Points the offense scored on the drive / Turnover on downs / points) [NFL season] | same value |
| 538 | 10_same_band_gap_by_season.csv | row 5 (Points the offense scored on the drive / Turnover on downs / points) [Takeaway drives] | same value |
| 0.837 | 10_same_band_gap_by_season.csv | row 5 (Points the offense scored on the drive / Turnover on downs / points) [Same-band gap] | same value |
| 0.008 | 10_same_band_gap_by_season.csv | row 10 (Points the offense scored on the drive / Other / points) [Same-band gap] | same value |
| 13.58 | 10_same_band_gap_by_season.csv | row 15 (Drive ended in the offense's touchdown / Turnover on downs / percentage points) [Same-band gap] | same value |
| -0.30 | 10_same_band_gap_by_season.csv | row 20 (Drive ended in the offense's touchdown / Other / percentage points) [Same-band gap] | same value, rounded |

### Table: checks

> All drives | 2,922 | 0.466 | -0.102 | 6.74 | -2.27

| Number | Source file | Cell | How |
|---|---|---|---|
| 2,922 | 12b_without_unusual_situations.csv | row 1 (All drives / Points the offense scored on the drive / Turnover on downs) [Takeaway drives] | same value |
| 0.466 | 12b_without_unusual_situations.csv | row 1 (All drives / Points the offense scored on the drive / Turnover on downs) [Same-band gap] | same value |
| -0.102 | 12b_without_unusual_situations.csv | row 5 (All drives / Points the offense scored on the drive / Other) [Same-band gap] | same value |
| 6.74 | 12b_without_unusual_situations.csv | row 9 (All drives / Drive ended in the offense's touchdown / Turnover on downs) [Same-band gap] | same value, rounded |
| -2.27 | 12b_without_unusual_situations.csv | row 13 (All drives / Drive ended in the offense's touchdown / Other) [Same-band gap] | same value, rounded |

> Without muffed kicks (sub-question 11) | 2,840 | 0.480 | -0.079 | 6.91 | -1.85

| Number | Source file | Cell | How |
|---|---|---|---|
| 11 | (label, not a data value) | sub-question number | label |
| 2,840 | 11_without_muffed_kicks.csv | row 2 (Without muffed kicks / Points the offense scored on the drive / Turnover on downs) [Takeaway drives] | same value |
| 0.480 | 11_without_muffed_kicks.csv | row 2 (Without muffed kicks / Points the offense scored on the drive / Turnover on downs) [Same-band gap] | same value |
| -0.079 | 11_without_muffed_kicks.csv | row 4 (Without muffed kicks / Points the offense scored on the drive / Other) [Same-band gap] | same value |
| 6.91 | 11_without_muffed_kicks.csv | row 6 (Without muffed kicks / Drive ended in the offense's touchdown / Turnover on downs) [Same-band gap] | same value, rounded |
| -1.85 | 11_without_muffed_kicks.csv | row 8 (Without muffed kicks / Drive ended in the offense's touchdown / Other) [Same-band gap] | same value, rounded |

> Without: Margin above 21 points either way (sub-question 12) | 2,749 | 0.427 | -0.100 | 6.04 | -2.38

| Number | Source file | Cell | How |
|---|---|---|---|
| 21 | 12b_without_unusual_situations.csv | row 2 (Without: Margin above 21 points either way / Points the offense scored on the drive / Turnover on downs) [Drives included] | same value |
| 12 | (label, not a data value) | sub-question number | label |
| 2,749 | 12b_without_unusual_situations.csv | row 2 (Without: Margin above 21 points either way / Points the offense scored on the drive / Turnover on downs) [Takeaway drives] | same value |
| 0.427 | 12b_without_unusual_situations.csv | row 2 (Without: Margin above 21 points either way / Points the offense scored on the drive / Turnover on downs) [Same-band gap] | same value |
| -0.100 | 12b_without_unusual_situations.csv | row 6 (Without: Margin above 21 points either way / Points the offense scored on the drive / Other) [Same-band gap] | same value |
| 6.04 | 12b_without_unusual_situations.csv | row 10 (Without: Margin above 21 points either way / Drive ended in the offense's touchdown / Turnover on downs) [Same-band gap] | same value, rounded |
| -2.38 | 12b_without_unusual_situations.csv | row 14 (Without: Margin above 21 points either way / Drive ended in the offense's touchdown / Other) [Same-band gap] | same value, rounded |

> Without: Under 120 seconds left in the half or overtime (sub-question 12) | 2,609 | 0.382 | -0.132 | 5.13 | -2.77

| Number | Source file | Cell | How |
|---|---|---|---|
| 120 | 12b_without_unusual_situations.csv | row 3 (Without: Under 120 seconds left in the half or overtime / Points the offense scored on the drive / Turnover on downs) [Drives included] | same value |
| 12 | (label, not a data value) | sub-question number | label |
| 2,609 | 12b_without_unusual_situations.csv | row 3 (Without: Under 120 seconds left in the half or overtime / Points the offense scored on the drive / Turnover on downs) [Takeaway drives] | same value |
| 0.382 | 12b_without_unusual_situations.csv | row 3 (Without: Under 120 seconds left in the half or overtime / Points the offense scored on the drive / Turnover on downs) [Same-band gap] | same value |
| -0.132 | 12b_without_unusual_situations.csv | row 7 (Without: Under 120 seconds left in the half or overtime / Points the offense scored on the drive / Other) [Same-band gap] | same value |
| 5.13 | 12b_without_unusual_situations.csv | row 11 (Without: Under 120 seconds left in the half or overtime / Drive ended in the offense's touchdown / Turnover on downs) [Same-band gap] | same value, rounded |
| -2.77 | 12b_without_unusual_situations.csv | row 15 (Without: Under 120 seconds left in the half or overtime / Drive ended in the offense's touchdown / Other) [Same-band gap] | same value, rounded |

> Without: Either one (sub-question 12) | 2,450 | 0.333 | -0.131 | 4.18 | -2.85

| Number | Source file | Cell | How |
|---|---|---|---|
| 12 | (label, not a data value) | sub-question number | label |
| 2,450 | 12b_without_unusual_situations.csv | row 4 (Without: Either one / Points the offense scored on the drive / Turnover on downs) [Takeaway drives] | same value |
| 0.333 | 12b_without_unusual_situations.csv | row 4 (Without: Either one / Points the offense scored on the drive / Turnover on downs) [Same-band gap] | same value |
| -0.131 | 12b_without_unusual_situations.csv | row 8 (Without: Either one / Points the offense scored on the drive / Other) [Same-band gap] | same value |
| 4.18 | 12b_without_unusual_situations.csv | row 12 (Without: Either one / Drive ended in the offense's touchdown / Turnover on downs) [Same-band gap] | same value, rounded |
| -2.85 | 12b_without_unusual_situations.csv | row 16 (Without: Either one / Drive ended in the offense's touchdown / Other) [Same-band gap] | same value, rounded |

### Appendix: codebook

> game_id | Game | Text | none | Season_week_away team_home team, e.g. 2021_01_ARI_TEN (Format of the values in the raw files) | 0% | game_id | None | Dictionary, game_id: "Ten digit identifier for NFL game." The values are not ten digits; they follow the format in Allowed values. With drive_number, identifies the row. Observed: 1,359 distinct values.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 11 (`game_id`) [Missing] | same value |
| 1,359 | codebook.md | line 11 (`game_id`) [Notes] | same value |

> drive_number | Drive number within the game | Whole number | none | 1 or more (Cleaning plan, step 4) | 0% | fixed_drive, posteam | Drives numbered in order within each game after one drive was split (step 4) | Dictionary, fixed_drive: "Manually created drive number in a game." Numbers skip drives dropped in steps 5 and 7. Observed: 1 to 35.

| Number | Source file | Cell | How |
|---|---|---|---|
| 1 | codebook.md | line 12 (`drive_number`) [Allowed values] | same value |
| 4 | codebook.md | line 12 (`drive_number`) [Allowed values] | same value |
| 0 | codebook.md | line 11 (`game_id`) [Missing] | same value |
| 4 | codebook.md | line 12 (`drive_number`) [Allowed values] | same value |
| 5 | codebook.md | line 12 (`drive_number`) [Notes] | same value |
| 7 | codebook.md | line 12 (`drive_number`) [Notes] | same value |
| 1 | codebook.md | line 11 (`game_id`) [Allowed values] | same value |
| 35 | codebook.md | line 12 (`drive_number`) [Notes] | same value |

> season | NFL season | Whole number | Year the season began | 2021 to 2025 (Project scope (proposal)) | 0% | season | None | Dictionary, season: "4 digit number indicating to which season the game belongs to." Observed: 2021 to 2025.

| Number | Source file | Cell | How |
|---|---|---|---|
| 2021 | codebook.md | line 13 (`season`) [Allowed values] | same range |
| 2025 | codebook.md | line 13 (`season`) [Allowed values] | same range |
| 0 | codebook.md | line 13 (`season`) [Missing] | same value |
| 4 | codebook.md | line 13 (`season`) [Notes] | same value |
| 2021 | codebook.md | line 13 (`season`) [Allowed values] | same range |
| 2025 | codebook.md | line 13 (`season`) [Allowed values] | same range |

> week | Week of the regular season | Whole number | Weeks | 1 to 18 (NFL regular season has 18 weeks since 2021) | 0% | week | None | Dictionary, week: "Season week." Observed: 1 to 18.

| Number | Source file | Cell | How |
|---|---|---|---|
| 1 | codebook.md | line 14 (`week`) [Allowed values] | same value |
| 18 | codebook.md | line 14 (`week`) [Allowed values] | same value |
| 18 | codebook.md | line 14 (`week`) [Allowed values] | same value |
| 2021 | codebook.md | line 14 (`week`) [Allowed values] | same value |
| 0 | codebook.md | line 14 (`week`) [Missing] | same value |
| 1 | codebook.md | line 14 (`week`) [Allowed values] | same value |
| 18 | codebook.md | line 14 (`week`) [Allowed values] | same value |

> offense | Team with the ball | Category | none | The 32 team abbreviations used in the raw files (Raw files (home_team, away_team)) | 0% | posteam | Renamed | Dictionary, posteam: "String abbreviation for the team with possession." Observed: 32 distinct values.

| Number | Source file | Cell | How |
|---|---|---|---|
| 32 | codebook.md | line 15 (`offense`) [Allowed values] | same value |
| 0 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |
| 32 | codebook.md | line 15 (`offense`) [Allowed values] | same value |

> defense | Team on defense | Category | none | The 32 team abbreviations; never the same as offense (Raw files (home_team, away_team)) | 0% | defteam | Renamed | Dictionary, defteam: "String abbreviation for the team on defense." Observed: 32 distinct values.

| Number | Source file | Cell | How |
|---|---|---|---|
| 32 | codebook.md | line 16 (`defense`) [Allowed values] | same value |
| 0 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |
| 32 | codebook.md | line 16 (`defense`) [Allowed values] | same value |

> start_type | How the drive started, in three groups | Category | none | takeaway; turnover_on_downs; other (Cleaning plan, steps 9 and 10) | 0% | drive_start_transition | Labels grouped (steps 9 and 10): takeaway = INTERCEPTION, FUMBLE, MUFFED_PUNT, MUFFED_KICKOFF, MUFFED_FG; turnover_on_downs = DOWNS; other = all other labels | Defined in the cleaning plan, steps 9 and 10. Takeaways include special teams. Observed: 3 distinct values.

| Number | Source file | Cell | How |
|---|---|---|---|
| 9 | codebook.md | line 17 (`start_type`) [Allowed values] | same value |
| 10 | codebook.md | line 17 (`start_type`) [Allowed values] | same value |
| 0 | codebook.md | line 19 (`after_takeaway`) [Allowed values] | same value |
| 9 | codebook.md | line 17 (`start_type`) [Allowed values] | same value |
| 10 | codebook.md | line 17 (`start_type`) [Allowed values] | same value |
| 9 | codebook.md | line 17 (`start_type`) [Allowed values] | same value |
| 10 | codebook.md | line 17 (`start_type`) [Allowed values] | same value |
| 3 | codebook.md | line 27 (`points`) [Allowed values] | same value |

> start_detail | How the offense got the ball (publisher's label) | Category | none | BLOCKED_FG; BLOCKED_FG,_DOWNS; BLOCKED_PUNT; BLOCKED_PUNT,_DOWNS; DOWNS; FUMBLE; INTERCEPTION; KICKOFF; MISSED_FG; MUFFED_FG; MUFFED_KICKOFF; MUFFED_PUNT; ONSIDE_KICK; OWN_KICKOFF; PUNT (Labels in the raw files; meanings written by Cole, see the table below) | 0% | drive_start_transition | 2 labels corrected (step 8) | Dictionary, drive_start_transition: "String indicating how the offense got the ball." The dictionary does not define the individual labels; their meanings are in the table below the codebook. Observed: 15 distinct values.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 12 (`drive_number`) [Missing] | same value |
| 2 | codebook.md | line 18 (`start_detail`) [Transformation] | same value |
| 8 | codebook.md | line 18 (`start_detail`) [Transformation] | same value |
| 15 | codebook.md | line 23 (`half_seconds_left`) [Allowed values] | same value |

> after_takeaway | Drive started after a takeaway | Yes/no | none | 0 = no, 1 = yes (Cleaning plan, step 9) | 0% | drive_start_transition | 1 when start_type is takeaway (step 9) | Coding: 1 = the drive started after a takeaway, 0 = it started any other way, including after a turnover on downs. Defined in the cleaning plan, step 9. Observed: 0 to 1.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 19 (`after_takeaway`) [Allowed values] | same value |
| 1 | codebook.md | line 19 (`after_takeaway`) [Allowed values] | same value |
| 9 | codebook.md | line 17 (`start_type`) [Allowed values] | same value |
| 0 | codebook.md | line 17 (`start_type`) [Missing] | same value |
| 1 | codebook.md | line 12 (`drive_number`) [Allowed values] | same value |
| 9 | codebook.md | line 17 (`start_type`) [Allowed values] | same value |
| 1 | codebook.md | line 19 (`after_takeaway`) [Allowed values] | same value |
| 0 | codebook.md | line 19 (`after_takeaway`) [Allowed values] | same value |
| 9 | codebook.md | line 19 (`after_takeaway`) [Allowed values] | same value |
| 0 | codebook.md | line 30 (`turnover`) [Allowed values] | same value |
| 1 | codebook.md | line 11 (`game_id`) [Allowed values] | same value |

> yards_to_end_zone | Yards to the opponent's end zone at the start of the drive | Whole number | Yards | 1 to 99 (Rules: the ball is between the goal lines) | 0% | yardline_100 | Value on the first offensive row, before any penalty (step 11) | Dictionary, yardline_100: "Numeric distance in the number of yards from the opponent's endzone for the posteam." Observed: 1 to 99.

| Number | Source file | Cell | How |
|---|---|---|---|
| 1 | codebook.md | line 20 (`yards_to_end_zone`) [Allowed values] | same value |
| 99 | codebook.md | line 20 (`yards_to_end_zone`) [Allowed values] | same value |
| 0 | codebook.md | line 20 (`yards_to_end_zone`) [Missing] | same value |
| 11 | codebook.md | line 20 (`yards_to_end_zone`) [Transformation] | same value |
| 1 | codebook.md | line 20 (`yards_to_end_zone`) [Allowed values] | same value |
| 99 | codebook.md | line 20 (`yards_to_end_zone`) [Allowed values] | same value |

> field_band | 10-yard band of the starting position | Ordered category | Yards to the end zone | 1 to 10; 11 to 20; 21 to 30; 31 to 40; 41 to 50; 51 to 60; 61 to 70; 71 to 80; 81 to 90; 91 to 99 (Cleaning plan, step 11 (written "1 to 10" so Excel does not read it as a date)) | 0% | yardline_100 | yards_to_end_zone grouped in tens (step 11) | Defined in the cleaning plan, step 11. The CSV stores it as text, so set the order when reading it. Observed: 10 distinct values.

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | codebook.md | line 21 (`field_band`) [Label] | same text |
| 1 | codebook.md | line 20 (`yards_to_end_zone`) [Allowed values] | same value |
| 10 | codebook.md | line 17 (`start_type`) [Allowed values] | same value |
| 11 | codebook.md | line 20 (`yards_to_end_zone`) [Transformation] | same value |
| 20 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 21 | codebook.md | line 3 [text] | same value |
| 30 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 31 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 40 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 41 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 50 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 51 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 60 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 61 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 70 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 71 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 80 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 81 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 90 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 91 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 99 | codebook.md | line 20 (`yards_to_end_zone`) [Allowed values] | same value |
| 11 | codebook.md | line 20 (`yards_to_end_zone`) [Transformation] | same value |
| 1 | codebook.md | line 11 (`game_id`) [Allowed values] | same value |
| 10 | codebook.md | line 17 (`start_type`) [Allowed values] | same value |
| 0 | codebook.md | line 20 (`yards_to_end_zone`) [Missing] | same value |
| 11 | codebook.md | line 20 (`yards_to_end_zone`) [Transformation] | same value |
| 11 | codebook.md | line 20 (`yards_to_end_zone`) [Transformation] | same value |
| 10 | codebook.md | line 17 (`start_type`) [Allowed values] | same value |

> score_margin | Offense's score minus defense's score at the start of the drive | Whole number | Points | Any whole number (Rules: no limit on scores) | 0% | score_differential | Value on the first offensive row | Dictionary, score_differential: "Score differential between the posteam and defteam at the start of the play." Observed: -56 to 50.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 12 (`drive_number`) [Missing] | same value |
| -56 | codebook.md | line 22 (`score_margin`) [Notes] | same value |
| 50 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |

> half_seconds_left | Seconds left in the half at the start of the drive | Whole number | Seconds | 0 to 1,800; in overtime 0 to 600 (Rules: two 15-minute quarters per half, 10-minute regular season overtime) | 0% | half_seconds_remaining | Value on the first offensive row | Dictionary, half_seconds_remaining: "Numeric seconds remaining in the half." In overtime it counts down the overtime period. Observed: 0 to 1800.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 23 (`half_seconds_left`) [Allowed values] | same value |
| 1,800 | codebook.md | line 23 (`half_seconds_left`) [Allowed values] | same value |
| 0 | codebook.md | line 12 (`drive_number`) [Missing] | same value |
| 600 | codebook.md | line 23 (`half_seconds_left`) [Allowed values] | same value |
| 15 | codebook.md | line 23 (`half_seconds_left`) [Allowed values] | same value |
| 10 | codebook.md | line 23 (`half_seconds_left`) [Allowed values] | same value |
| 0 | codebook.md | line 23 (`half_seconds_left`) [Allowed values] | same value |
| 0 | codebook.md | line 23 (`half_seconds_left`) [Allowed values] | same value |
| 1800 | codebook.md | line 23 (`half_seconds_left`) [Allowed values] | same value |

> quarter | Quarter at the start of the drive | Whole number | none | 1 to 4; 5 = overtime (Dictionary, qtr) | 0% | qtr | Value on the first offensive row | Dictionary, qtr: "Quarter of the game (5 is overtime)." Observed: 1 to 5.

| Number | Source file | Cell | How |
|---|---|---|---|
| 1 | codebook.md | line 12 (`drive_number`) [Allowed values] | same value |
| 4 | codebook.md | line 12 (`drive_number`) [Allowed values] | same value |
| 5 | codebook.md | line 12 (`drive_number`) [Notes] | same value |
| 0 | codebook.md | line 12 (`drive_number`) [Missing] | same value |
| 5 | codebook.md | line 24 (`quarter`) [Allowed values] | same value |
| 1 | codebook.md | line 11 (`game_id`) [Allowed values] | same value |
| 5 | codebook.md | line 24 (`quarter`) [Allowed values] | same value |

> home_offense | Offense is the home team | Yes/no | none | 0 = no, 1 = yes (Cleaning plan, step 18) | 0% | posteam_type | 1 when home (step 18); listed home team kept at neutral sites | Coding: 1 = the offense is the home team, 0 = the offense is the away team. Dictionary, posteam_type: "String indicating whether the posteam team is home or away." At 26 neutral-site games (529 drives) the listed home team is kept. Observed: 0 to 1.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |
| 1 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |
| 18 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |
| 0 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |
| 1 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |
| 18 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |
| 1 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |
| 0 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |
| 26 | codebook.md | line 25 (`home_offense`) [Notes] | same value |
| 529 | codebook.md | line 25 (`home_offense`) [Notes] | same value |
| 0 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |
| 1 | codebook.md | line 25 (`home_offense`) [Allowed values] | same value |

> spread_offense | Pregame point spread from the offense's side | Number | Points | Multiples of 0.5; positive means the offense was favored (Point spreads are quoted in half points) | 0% | spread_line, posteam_type | Sign flipped when the offense is the away team (step 17) | Dictionary, spread_line: "The closing spread line for the game. A positive number means the home team was favored by that many points, a negative number means the away team was favored by that many points. (Source: Pro-Football-Reference)" Observed: -20.5 to 20.5.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0.5 | codebook.md | line 26 (`spread_offense`) [Allowed values] | same value |
| 0 | codebook.md | line 26 (`spread_offense`) [Missing] | same value |
| 17 | codebook.md | line 26 (`spread_offense`) [Transformation] | same value |
| -20.5 | codebook.md | line 26 (`spread_offense`) [Notes] | same value |
| 20.5 | codebook.md | line 26 (`spread_offense`) [Notes] | same value |

> points | Points the offense scored on the drive | Whole number | Points | 0, 3, 6, 7, 8 (Rules: field goal 3; touchdown 6 plus 0, 1 or 2 on the try) | 0% | total_home_score, total_away_score, posteam_score, touchdown, td_team, field_goal_result | Offense's touchdown (with its try) or field goal, built from the plays (step 12) | Defined in the cleaning plan, step 12. Opponent points are not subtracted. The dictionary says total_home_score and total_away_score are the score "at the start of the play", but in the files they already include the play's points (true on all 4,556 made field goals). Observed: 0 to 8.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 12 (`drive_number`) [Missing] | same value |
| 3 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 6 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 7 | codebook.md | line 12 (`drive_number`) [Notes] | same value |
| 8 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 3 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 6 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 0 | codebook.md | line 22 (`score_margin`) [Missing] | same value |
| 1 | codebook.md | line 29 (`any_score`) [Allowed values] | same value |
| 2 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 0 | codebook.md | line 22 (`score_margin`) [Missing] | same value |
| 12 | codebook.md | line 27 (`points`) [Transformation] | same value |
| 12 | codebook.md | line 27 (`points`) [Transformation] | same value |
| 4,556 | codebook.md | line 27 (`points`) [Notes] | same value |
| 0 | codebook.md | line 21 (`field_band`) [Missing] | same value |
| 8 | codebook.md | line 27 (`points`) [Allowed values] | same value |

> touchdown | Drive ended in the offense's touchdown | Yes/no | none | 0 = no, 1 = yes; 1 only with 6 to 8 points (Cleaning plan, step 13) | 0% | touchdown, td_team | Built from the plays (step 13) | Coding: 1 = the drive ended in a touchdown by the offense, 0 = it did not. Defined in the cleaning plan, step 13. Observed: 0 to 1.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 1 | codebook.md | line 12 (`drive_number`) [Allowed values] | same value |
| 1 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 6 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 8 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 13 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 0 | codebook.md | line 27 (`points`) [Allowed values] | same value |
| 13 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 1 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 0 | codebook.md | line 12 (`drive_number`) [Missing] | same value |
| 13 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 0 | codebook.md | line 11 (`game_id`) [Missing] | same value |
| 1 | codebook.md | line 11 (`game_id`) [Allowed values] | same value |

> any_score | Drive ended in a touchdown or field goal by the offense | Yes/no | none | 0 = no, 1 = yes; 1 exactly when points are above 0 (Cleaning plan, step 13) | 0% | touchdown, td_team, field_goal_result | Built from the plays (step 13) | Coding: 1 = the drive ended in a touchdown or field goal by the offense, 0 = it did not. Defined in the cleaning plan, step 13. Yes-or-no target of the classification problem. Observed: 0 to 1.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 15 (`offense`) [Missing] | same value |
| 1 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 1 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 0 | codebook.md | line 21 (`field_band`) [Missing] | same value |
| 13 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 0 | codebook.md | line 21 (`field_band`) [Missing] | same value |
| 13 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 1 | codebook.md | line 21 (`field_band`) [Allowed values] | same value |
| 0 | codebook.md | line 12 (`drive_number`) [Missing] | same value |
| 13 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 0 | codebook.md | line 11 (`game_id`) [Missing] | same value |
| 1 | codebook.md | line 11 (`game_id`) [Allowed values] | same value |

> turnover | Drive ended with the offense losing the ball on an interception or fumble | Yes/no | none | 0 = no, 1 = yes; never 1 together with touchdown (Cleaning plan, step 14) | 0% | interception, fumble_lost, touchdown, td_team | Built from the plays (step 14) | Coding: 1 = the drive ended with an interception or lost fumble by the offense, 0 = it did not. Defined in the cleaning plan, step 14. Includes turnovers returned for a touchdown; turnovers on downs are not included. Observed: 0 to 1.

| Number | Source file | Cell | How |
|---|---|---|---|
| 0 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 1 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 1 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 14 | codebook.md | line 30 (`turnover`) [Allowed values] | same value |
| 0 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 14 | codebook.md | line 30 (`turnover`) [Allowed values] | same value |
| 1 | codebook.md | line 12 (`drive_number`) [Allowed values] | same value |
| 0 | codebook.md | line 12 (`drive_number`) [Missing] | same value |
| 14 | codebook.md | line 30 (`turnover`) [Allowed values] | same value |
| 0 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |
| 1 | codebook.md | line 28 (`touchdown`) [Allowed values] | same value |

> first_play_deep | First counted play was a pass thrown 20 or more air yards | Yes/no | none | 0 = no, 1 = yes (Cleaning plan, steps 15 and 16) | 0% | play_type, air_yards | Built from the first play that counted (steps 15 and 16) | Coding: 1 = the first counted play was a pass thrown 20 or more air yards, 0 = it was not. Defined in the cleaning plan, steps 15 and 16. Means thrown, not called: first-play sacks have no air yards and are 0. Dictionary, air_yards: "Numeric value for distance in yards perpendicular to the line of scrimmage at where the targeted receiver either caught or didn't catch the ball." Observed: 0 to 1.

| Number | Source file | Cell | How |
|---|---|---|---|
| 20 | codebook.md | line 31 (`first_play_deep`) [Label] | same text |
| 0 | codebook.md | line 31 (`first_play_deep`) [Allowed values] | same value |
| 1 | codebook.md | line 20 (`yards_to_end_zone`) [Allowed values] | same value |
| 15 | codebook.md | line 31 (`first_play_deep`) [Allowed values] | same value |
| 16 | codebook.md | line 31 (`first_play_deep`) [Allowed values] | same value |
| 0 | codebook.md | line 31 (`first_play_deep`) [Allowed values] | same value |
| 15 | codebook.md | line 31 (`first_play_deep`) [Allowed values] | same value |
| 16 | codebook.md | line 31 (`first_play_deep`) [Allowed values] | same value |
| 1 | codebook.md | line 31 (`first_play_deep`) [Allowed values] | same value |
| 20 | codebook.md | line 31 (`first_play_deep`) [Label] | same text |
| 0 | codebook.md | line 31 (`first_play_deep`) [Allowed values] | same value |
| 15 | codebook.md | line 31 (`first_play_deep`) [Allowed values] | same value |
| 16 | codebook.md | line 31 (`first_play_deep`) [Allowed values] | same value |
| 0 | codebook.md | line 20 (`yards_to_end_zone`) [Missing] | same value |
| 0 | codebook.md | line 11 (`game_id`) [Missing] | same value |
| 1 | codebook.md | line 11 (`game_id`) [Allowed values] | same value |

> BLOCKED_FG | 25 | other | The other team's field goal try was blocked and this team recovered it

| Number | Source file | Cell | How |
|---|---|---|---|
| 25 | codebook.md | line 39 (BLOCKED_FG) [Drives] | same value |

> BLOCKED_FG,_DOWNS | 13 | other | The other team's field goal try was blocked; they recovered it short of a first down, so this team got the ball on downs

| Number | Source file | Cell | How |
|---|---|---|---|
| 13 | codebook.md | line 40 (BLOCKED_FG,_DOWNS) [Drives] | same value |

> BLOCKED_PUNT | 20 | other | The other team's punt was blocked and this team recovered it

| Number | Source file | Cell | How |
|---|---|---|---|
| 20 | codebook.md | line 41 (BLOCKED_PUNT) [Drives] | same value |

> BLOCKED_PUNT,_DOWNS | 10 | other | The other team's punt was blocked; they recovered it short of a first down, so this team got the ball on downs

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | codebook.md | line 42 (BLOCKED_PUNT,_DOWNS) [Drives] | same value |

> DOWNS | 1,426 | turnover_on_downs | The other team ran a fourth-down play that did not gain a first down or score, so this team got the ball where the play ended

| Number | Source file | Cell | How |
|---|---|---|---|
| 1,426 | codebook.md | line 43 (DOWNS) [Drives] | same value |

> FUMBLE | 1,141 | takeaway | A player on the other team lost a fumble and this team recovered it, including fumbles on kick, punt and interception returns

| Number | Source file | Cell | How |
|---|---|---|---|
| 1,141 | codebook.md | line 44 (FUMBLE) [Drives] | same value |

> INTERCEPTION | 1,699 | takeaway | A pass by the other team was caught by a player on this team

| Number | Source file | Cell | How |
|---|---|---|---|
| 1,699 | codebook.md | line 45 (INTERCEPTION) [Drives] | same value |

> KICKOFF | 13,195 | other | The other team kicked off to this team at the start of a half or overtime, or after a touchdown, field goal or safety

| Number | Source file | Cell | How |
|---|---|---|---|
| 13,195 | codebook.md | line 46 (KICKOFF) [Drives] | same value |

> MISSED_FG | 602 | other | The other team's field goal try missed and this team took over

| Number | Source file | Cell | How |
|---|---|---|---|
| 602 | codebook.md | line 47 (MISSED_FG) [Drives] | same value |

> MUFFED_FG | 1 | takeaway | This team tried a field goal; the other team touched or fumbled the loose ball and this team recovered it

| Number | Source file | Cell | How |
|---|---|---|---|
| 1 | codebook.md | line 19 (`after_takeaway`) [Allowed values] | same value |

> MUFFED_KICKOFF | 2 | takeaway | This team kicked off; the other team muffed the kick and this team recovered it

| Number | Source file | Cell | How |
|---|---|---|---|
| 2 | codebook.md | line 49 (MUFFED_KICKOFF) [Drives] | same value |

> MUFFED_PUNT | 79 | takeaway | This team punted; the other team muffed the punt and this team recovered it

| Number | Source file | Cell | How |
|---|---|---|---|
| 79 | codebook.md | line 50 (MUFFED_PUNT) [Drives] | same value |

> ONSIDE_KICK | 22 | other | This team kicked an onside kick and recovered it

| Number | Source file | Cell | How |
|---|---|---|---|
| 22 | codebook.md | line 51 (ONSIDE_KICK) [Drives] | same value |

> OWN_KICKOFF | 1 | other | This team kicked off normally and recovered the ball after the other team failed to take possession

| Number | Source file | Cell | How |
|---|---|---|---|
| 1 | codebook.md | line 52 (OWN_KICKOFF) [Drives] | same value |

> PUNT | 10,167 | other | The other team punted and this team received the ball

| Number | Source file | Cell | How |
|---|---|---|---|
| 10,167 | codebook.md | line 53 (PUNT) [Drives] | same value |

### Appendix: wrangling_log

> 1 | Stacked the five season files (49,922 + 49,434 + 49,665 + 49,492 + 48,771 rows) | One set of rules applied once to all seasons | 247,284 | 247,284 plays | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 1 | wrangling_log.md | line 5 (1) [Step] | same value |
| 49,922 | wrangling_log.md | line 5 (1) [What changed] | same value |
| 49,434 | wrangling_log.md | line 5 (1) [What changed] | same value |
| 49,665 | wrangling_log.md | line 5 (1) [What changed] | same value |
| 49,492 | wrangling_log.md | line 5 (1) [What changed] | same value |
| 48,771 | wrangling_log.md | line 5 (1) [What changed] | same value |
| 247,284 | wrangling_log.md | line 5 (1) [Rows before] | same value |
| 247,284 | wrangling_log.md | line 5 (1) [Rows before] | same value |

> 2 | Dropped 11,351 postseason rows | The problem statements cover regular seasons only | 247,284 | 235,933 plays | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 2 | wrangling_log.md | line 6 (2) [Step] | same value |
| 11,351 | wrangling_log.md | line 6 (2) [What changed] | same value |
| 247,284 | wrangling_log.md | line 5 (1) [Rows before] | same value |
| 235,933 | wrangling_log.md | line 6 (2) [Rows after] | same value |

> 3 | Used fixed_drive to identify drives (29,569 drives) | Never missing, and mixes two teams' plays less often than drive | 235,933 | 235,933 plays | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 3 | wrangling_log.md | line 5 (1) [Script] | same value |
| 29,569 | wrangling_log.md | line 7 (3) [What changed] | same value |
| 235,933 | wrangling_log.md | line 6 (2) [Rows after] | same value |
| 235,933 | wrangling_log.md | line 6 (2) [Rows after] | same value |

> 4 | Split drive 8 of 2023_12_PIT_CIN where the team changes (29,569 drives become 29,570) and numbered the drives in order | One drive number held a Cincinnati drive and a Pittsburgh drive | 235,933 | 235,933 plays | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 4 | wrangling_log.md | line 8 (4) [Step] | same value |
| 8 | wrangling_log.md | line 8 (4) [What changed] | same value |
| 29,569 | wrangling_log.md | line 7 (3) [What changed] | same value |
| 29,570 | wrangling_log.md | line 8 (4) [What changed] | same value |
| 235,933 | wrangling_log.md | line 6 (2) [Rows after] | same value |
| 235,933 | wrangling_log.md | line 6 (2) [Rows after] | same value |

> 5 | Dropped 341 rows in 228 drives with no offensive play | The offense never ran a play, so there is no first snap, starting position or play call | 235,933 | 235,592 plays | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 5 | wrangling_log.md | line 9 (5) [Step] | same value |
| 341 | wrangling_log.md | line 9 (5) [What changed] | same value |
| 228 | wrangling_log.md | line 9 (5) [What changed] | same value |
| 235,933 | wrangling_log.md | line 6 (2) [Rows after] | same value |
| 235,592 | wrangling_log.md | line 9 (5) [Rows after] | same value |

> 6 | Combined the plays into one row per drive (235,592 plays in 29,342 drives; no drive removed) | The unit of analysis is a drive | 235,592 | 29,342 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 6 | wrangling_log.md | line 10 (6) [Step] | same value |
| 235,592 | wrangling_log.md | line 9 (5) [Rows after] | same value |
| 29,342 | wrangling_log.md | line 10 (6) [What changed] | same value |
| 235,592 | wrangling_log.md | line 9 (5) [Rows after] | same value |
| 29,342 | wrangling_log.md | line 10 (6) [What changed] | same value |

> 7 | Dropped 939 drives where the offense only kneels | The team is running out the clock, not trying to score | 29,342 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 7 | wrangling_log.md | line 11 (7) [Step] | same value |
| 939 | wrangling_log.md | line 11 (7) [What changed] | same value |
| 29,342 | wrangling_log.md | line 10 (6) [What changed] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

> 8 | Corrected the start label of 2 drives: 2021_02_DEN_JAX drive 3 (PUNT to KICKOFF) and 2025_10_NO_CAR drive 16 (FUMBLE to DOWNS) | The play before each drive contradicts the label | 28,403 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 8 | wrangling_log.md | line 8 (4) [What changed] | same value |
| 2 | wrangling_log.md | line 6 (2) [Step] | same value |
| 3 | wrangling_log.md | line 5 (1) [Script] | same value |
| 16 | wrangling_log.md | line 12 (8) [What changed] | same value |
| 28,403 | wrangling_log.md | line 12 (8) [Rows before] | same value |
| 28,403 | wrangling_log.md | line 12 (8) [Rows before] | same value |

> 9 | Created after_takeaway and the takeaway group of start_type: labels INTERCEPTION, FUMBLE, MUFFED_PUNT, MUFFED_KICKOFF and MUFFED_FG (2,922 drives) | A takeaway is an interception or lost fumble, including on special teams | 28,403 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 9 | wrangling_log.md | line 13 (9) [Step] | same value |
| 2,922 | wrangling_log.md | line 13 (9) [What changed] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

> 10 | Created the other two groups of start_type: label DOWNS is turnover_on_downs (1,426 drives); all other labels are other (24,055 drives) | A blocked kick is a different event from a failed fourth-down try | 28,403 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 10 | wrangling_log.md | line 12 (8) [What changed] | same value |
| 1,426 | wrangling_log.md | line 14 (10) [What changed] | same value |
| 24,055 | wrangling_log.md | line 14 (10) [What changed] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

> 11 | Took start-of-drive values from the first offensive row, before any penalty, and created field_band | This is where the drive really started | 28,403 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 11 | wrangling_log.md | line 15 (11) [Step] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

> 12 | Created points: the offense's own touchdown (with its extra point or two-point try) or field goal; 2 drives where the defense or kicking team scored get 0 | Points must be scored by the offense | 28,403 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 12 | wrangling_log.md | line 8 (4) [What changed] | same value |
| 2 | wrangling_log.md | line 6 (2) [Step] | same value |
| 0 | wrangling_log.md | line 16 (12) [What changed] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

> 13 | Created touchdown (yes on 6,462 drives) and any_score (yes on 11,018 drives) from the plays | Avoids fixed_drive_result, which is undocumented and missing on 2 drives | 28,403 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 13 | wrangling_log.md | line 17 (13) [Step] | same value |
| 6,462 | wrangling_log.md | line 17 (13) [What changed] | same value |
| 11,018 | wrangling_log.md | line 17 (13) [What changed] | same value |
| 2 | wrangling_log.md | line 6 (2) [Step] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

> 14 | Created turnover: any interception or lost fumble by the offense, including those returned for a touchdown, except 1 drive the offense still scored on (yes on 3,260 drives) | The offense lost the ball, whatever the defense did with it | 28,403 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 14 | wrangling_log.md | line 18 (14) [Step] | same value |
| 1 | wrangling_log.md | line 5 (1) [Step] | same value |
| 3,260 | wrangling_log.md | line 18 (14) [What changed] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

> 15 | Created first_play_deep from the first play that counted (yes on 1,461 drives); 3 drives with only penalties get no | Records the play actually run | 28,403 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 15 | wrangling_log.md | line 19 (15) [Step] | same value |
| 1,461 | wrangling_log.md | line 19 (15) [What changed] | same value |
| 3 | wrangling_log.md | line 5 (1) [Script] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

> 16 | Counted 698 first plays that were sacks, which have no air yards, as no deep pass thrown | Keeps every drive; the variable means deep passes thrown, not called | 28,403 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 16 | wrangling_log.md | line 12 (8) [What changed] | same value |
| 698 | wrangling_log.md | line 20 (16) [What changed] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

> 17 | Created spread_offense: flipped the sign of spread_line when the offense is the away team (14,218 drives) | Positive always means the offense is favored | 28,403 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 17 | wrangling_log.md | line 21 (17) [Step] | same value |
| 14,218 | wrangling_log.md | line 21 (17) [What changed] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

> 18 | Created home_offense; kept the listed home team at neutral sites (529 drives) | Few drives, and no drive is lost | 28,403 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 18 | wrangling_log.md | line 22 (18) [Step] | same value |
| 529 | wrangling_log.md | line 22 (18) [What changed] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

> 19 | Kept the 207 overtime drives; quarter is 5 for them | They are real regular season drives; seconds left refers to the overtime period | 28,403 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 19 | wrangling_log.md | line 23 (19) [Step] | same value |
| 207 | wrangling_log.md | line 23 (19) [What changed] | same value |
| 5 | wrangling_log.md | line 9 (5) [Step] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

> 20 | Dropped 103 raw columns with names, player IDs, jersey numbers, coaches or play descriptions | Project rule: none of these go on GitHub | 28,403 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 20 | wrangling_log.md | line 24 (20) [Step] | same value |
| 103 | wrangling_log.md | line 24 (20) [What changed] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

> 21 | Kept the 21 variables in the plan and left out the other raw columns (269 raw columns were left after step 20) | The analysis does not use the others; the raw files keep them | 28,403 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 21 | wrangling_log.md | line 25 (21) [Step] | same value |
| 21 | wrangling_log.md | line 25 (21) [Step] | same value |
| 269 | wrangling_log.md | line 25 (21) [What changed] | same value |
| 20 | wrangling_log.md | line 24 (20) [Step] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

> 22 | Renamed the columns in plain English; stored yes/no variables as 0 and 1 and groups as categories | Readable names; the linear probability model needs 0 and 1 | 28,403 | 28,403 drives | scripts/03_clean_data.R

| Number | Source file | Cell | How |
|---|---|---|---|
| 22 | wrangling_log.md | line 26 (22) [Step] | same value |
| 0 | wrangling_log.md | line 16 (12) [What changed] | same value |
| 1 | wrangling_log.md | line 5 (1) [Step] | same value |
| 0 | wrangling_log.md | line 16 (12) [What changed] | same value |
| 1 | wrangling_log.md | line 5 (1) [Step] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |
| 28,403 | wrangling_log.md | line 11 (7) [Rows after] | same value |

