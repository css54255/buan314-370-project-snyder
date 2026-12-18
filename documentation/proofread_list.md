# Proofread of the report draft (Part 10)

Date: 2026-12-17. Source checked: documentation/report_draft.md, every line (the LaTeX in report/static is built from it, so fixes go in the draft). Nothing has been changed. Each item gives the place, the text as it is, the problem and a suggested fix. The suggested fixes keep the meaning; the wording is yours to choose. Items marked **(meaning)** change how a claim reads slightly, so check them closely.

Numbers in the suggested fixes are the same as in the draft, so the number audit should not change.

**Status (2026-12-17):** All fixes were applied to report_draft.md at my request, except item 66, which offered no single fix (the repeated prescriptive statement was left in Section 8). For item 67, "Other" is capitalized wherever it names the group, and "takeaway" and "turnover on downs" are lower case. Item 71 was applied: "compared to" became "compared with" (or "than") throughout. The LaTeX was rebuilt with scripts/10_report.R and the number audit was rerun: no data value changed.

## Part A: Problems in single sentences

### Executive summary

1. **"if drives after a takeaway produce more due to factors beyond field position"**. Missing what they produce. Fix: "produce more points because of factors beyond field position".
2. **"Using data from 28,403 regular-season drives from 2021 to 2025, drives following a takeaway averaged..."**. Dangling modifier: the drives are not the ones using the data. Fix: "Across 28,403 regular-season drives from 2021 to 2025, drives following a takeaway averaged...".
3. **"the 75 yard median"**. Compound adjective needs a hyphen. Fix: "the 75-yard median".
4. **"As drives start farther from the end zone, points scored falls."** Subject is plural ("points"), verb is singular. Fix: "the points scored fall" or "scoring falls".
5. **"the advantage that takeaway drives had falls to -0.10 points compared with other drives"** **(meaning)**. An advantage of -0.10 reads oddly, because it is now a small disadvantage. Fix: "the gap between takeaway drives and other drives falls to -0.10 points".
6. **"drives after a turnover-on-downs"**. Hyphens are only used when the phrase comes before a noun ("turnover-on-downs drives"). Fix: "drives after a turnover on downs".
7. **"variation from drive-to-drive"**. No hyphens when it is not before a noun. Fix: "variation from drive to drive".
8. **"I recommend that the play caller should call"**. "Recommend that" already carries "should". Fix: "I recommend that the play caller call".

### 1. Business problem

9. **"the offense often starts their drive"**. "Offense" is singular. Fix: "the offense often starts its drive".
10. Descriptive statement: **"needs to know how many points per drive as well as the touchdown rate for drives that start..."**. "How many points per drive" has no verb. Fix: "needs to know the points per drive and the touchdown rate for drives that start...". (These three statements come from your proposal; change them only if you want the report wording to differ from it.)
11. Descriptive statement: **"drives that start with a takeaway"**. Elsewhere the report says "after a takeaway". Fix: "drives that start after a takeaway".
12. Predictive statement: the statement is one 80-word sentence, and it needs a comma before "so he can determine". Fix: add the comma, or split after "the pregame point spread." and start "This lets him determine how aggressively...".

### 2. Data

13. **"After data cleaning, rows became one offensive drive, which came out to 28,403 drives from the regular seasons."** Unclear: rows did not "become one drive", each row became one drive. Fix: "After cleaning, each row is one offensive drive, for a total of 28,403 regular-season drives."

### 3. Preparing the data

14. **"There were 4 decisions that had the biggest impact in shaping the data."** Numbers below ten that start a sentence are usually spelled out, and "impact in shaping" is wordy. Fix: "Four decisions had the biggest impact on the data." (This "4" is one of the 5 numbers in List 2 of the number audit; spelling it out does not change that.)
15. **"...knelt to run out the clock (228 and 939 drives, respectively) were removed"**. Needs a comma after the parenthesis to close the long subject. Fix: "(228 and 939 drives, respectively), were removed".

### 4. Exploratory analysis

16. Sub-question 1: **"The mean points per drive is 2.062"**. Subject and verb disagree. Fix: "The mean is 2.062 points per drive, with a median of 0 and a standard deviation of 2.865 (28,403 drives)."
17. Sub-question 1: **"the largest amount of drives end in 0 points scored"**. Drives are counted, so "number", not "amount". Fix: "the largest number of drives end with 0 points".
18. Sub-question 2: **"Mean for start of drive field position is 70.8 yards (from the opponents endzone), median is 75 yards (28,403 drives)."** No subject, two clauses joined by a comma, "opponents" needs an apostrophe, and "endzone" is "end zone" everywhere else. Fix: "The mean starting field position is 70.8 yards from the opponent's end zone, and the median is 75 yards (28,403 drives)."
19. Sub-question 2: **"a team's own 20 and 40 yard line, which equates to 60 to 80 yards from the opponents end zone"**. Plural and hyphens, and the apostrophe again. Fix: "a team's own 20- and 40-yard lines, which is 60 to 80 yards from the opponent's end zone".
20. Sub-question 2: **"These cover the baseline for the project."** "These" is unclear. Fix: "Sub-questions 1 and 2 set the baseline for the project."
21. Sub-question 3: **"while drives starting from turnover on downs (TOD) and other ways (O) are 2.006 and 1.958"**. Drives are not numbers. Fix: "while drives after a turnover on downs (TOD) and other drives (O) average 2.006 and 1.958".
22. Sub-question 4: **"Touchdown rate for drives starting after a takeaway is 31.72%, ... and 21.78% for other"**. Needs "The", and "other" needs a noun. Fix: "The touchdown rate is 31.72% for drives after a takeaway, 20.83% for drives after a turnover on downs, and 21.78% for other drives".
23. Sub-question 4: **"Touchdown rate for Takeaway drives was higher than TOD and Other drives."** Compares a rate with drives. Fix: "The touchdown rate for takeaway drives was higher than for TOD and Other drives."
24. Sub-question 5: **"Mean yards to end zone after a takeaway is 50.6 yards, 63.2 for turnover on downs, 73.7 for other;"**. Missing articles and nouns. Fix: "The mean distance to the end zone is 50.6 yards after a takeaway, 63.2 after a turnover on downs and 73.7 for other drives;".
25. Line after the Figure 1 placeholder: **"Next, the report shows field position data."** Vague. Fix: "Next, the report looks at how points change with field position."
26. Sub-question 6: **"For each starting band, the mean points scored for each band (in parentheses, based on yards to opponent's end zone) are as follows:"**. "For each band" appears twice. Fix: "The mean points per drive for each starting band (in parentheses, yards to the opponent's end zone) are:".
27. Sub-question 6: **"Drives that start within the closest band to the end zone score more points than further bands"**. Compares drives with bands, and "farther" is the word for distance (the executive summary uses "farther"). Fix: "Drives that start in the band closest to the end zone score more points than drives in bands farther away".
28. Sub-question 7: **"For each of drives starting after Takeaway (TA), Turnover on downs (TOD), and Other (O) the mean points per drive for the following 10 yard bands:"**. Not a complete sentence (no verb). Fix: "The mean points per drive for takeaway (TA), turnover on downs (TOD) and other (O) drives in each 10-yard band are:".
29. Sub-question 7: **"Scoring is higher for 7 of the 10 bands vs TOD, and only 3 of 10 vs Other"**. Does not say whose scoring. Fix: "Takeaway drives score more in 7 of the 10 bands vs TOD, and in only 3 of 10 vs Other".
30. Sub-question 8: **"for drives starting after a Takeaway (TA), Turnover on Downs (TOD), Other (O) are as follows:"**. Missing "or" before the last item, and the capitals differ from sub-question 7. Fix: "for drives starting after a takeaway (TA), a turnover on downs (TOD) or another way (O) are:".
31. Sub-question 8: **"Takeaway is higher in 7 out of 10 bands vs TOD, and 3 of 10 vs other."** Does not say what is higher, and "7 out of 10" vs "7 of 10" elsewhere. Fix: "The takeaway touchdown rate is higher in 7 of 10 bands vs TOD, and in 3 of 10 vs Other."
32. Sub-question 9, first sentence: **"The gap between points scored on Drives after a takeaway compared with drives after a turnover on downs or other, and for touchdown rate: Overall gap TA vs TOD goes from 0.942 to 0.466 for points, 10.9 percentage points to 6.74 percentage points; ..."**. Not a complete sentence, "Drives" is capitalized mid-sentence, and it does not say what the gap goes *to* (the same-band gap) or that the second pair is touchdown rate. Fix: "From the overall gap to the same-band gap, TA vs TOD goes from 0.942 to 0.466 points, and from 10.9 to 6.74 percentage points in touchdown rate; TA vs O goes from 0.990 to -0.102 points, and from 9.95 to -2.27 percentage points (2,922 TA, 1,426 TOD and 24,055 O drives)."
33. Sub-question 9: **"I interpreted that once drives are placed within their respective 10 yard starting bands, takeaway drives averaged more points compared within the same band to TOD drives, but slightly fewer than Other drives in 7 of the 10 bands."** "Interpreted that" is not standard, "10 yard" needs a hyphen, and the comparison is tangled. Fix: "My reading is that within the same 10-yard band, takeaway drives averaged more points than TOD drives, but slightly fewer than Other drives in 7 of the 10 bands."
34. Sub-question 9: **"...should call plays differently after a takeaway for that field position."** Fix: "...differently after a takeaway at the same field position."
35. Transition before sub-question 10: **"With data comparisons regarding field position done, the next portion will show the robustness of the data between the gaps among start groups."** Hard to follow ("robustness of the data between the gaps"). Fix: "With the field position comparisons done, sub-questions 10 to 12 check whether the gaps between start groups hold up."
36. Sub-questions 10, 11 and 12 each open with a fragment ("Same-band gaps, with touchdown rate gaps in percentage points." / "Takeaway averages and same-band gaps, ..."). Fine as labels, but not sentences. Fix: end each with a colon and continue, e.g. "Same-band gaps by season (touchdown rate gaps in percentage points):".
37. Sub-question 10: **"2022 Points vs TOD gap"**. Missing the colon used after the other years. Fix: "2022: Points vs TOD gap".
38. Sub-question 10: **"The gap changes from 0.073 to 0.837 vs TOD, and -0.616 to 0.101 vs Other."** **(meaning)** "Changes from ... to" reads as a change over time, but -0.616 (2023) to 0.101 (2024) are the lowest and highest seasons, not first and last. Fix: "The points gap ranges from 0.073 to 0.837 vs TOD, and from -0.616 to 0.101 vs Other."
39. Sub-question 11: **"The difference was only 0.014 vs TOD, and 0.023 vs Other."** Does not say what differs. Fix: "The points gap changed by only 0.014 vs TOD and 0.023 vs Other."
40. Sub-question 12: **"under 120 seconds left in the half/overtime"**. Slash in running text. Fix: "under 120 seconds left in the half or in overtime".

### 5. Predictive models

41. Predictors list: some lines end with a period (seconds left in the half, deep pass x takeaway) and the rest do not. Fix: all with or all without.
42. Predictors, yards to the end zone: **"as you get further from the end zone, you have more distance"**. "Farther" for distance, and "you" is informal for a report. Fix: "the farther a drive starts from the end zone, the more distance the offense must cover to reach scoring position".
43. Predictors, home offense: **"as fans are quieter for the home offense, they have an easier time running their offense, as well as being more comfortable"**. "They" could mean the fans. Fix: "the crowd is quiet when the home team has the ball, so the home offense has an easier time running plays and is more comfortable".
44. 5.1 item 6: **"0.2458 points less"**. Points are counted, and the other items say "fewer". Fix: "0.2458 fewer points".
45. 5.1 items 8, 9 and 5.3: the same predictor is written "first play deep pass", "first-play deep pass", "deep first pass" and "first play deep-pass". Fix: use "first-play deep pass" throughout.
46. 5.1 item 10: **"With a 0.071 R^2 and 2.76 points typical error"**. Fix: "With an R^2 of 0.071 and a typical error of 2.76 points". Same item: "variation" and then "variance" for the same thing; use "variation" both times.
47. 5.2 item 11: **"for the probability of scoring"**; items 12-14 say "in the probability of scoring". Fix: "in the probability of scoring".
48. 5.2 item 17: **"Home teams are predicted to have a scoring probability 0.36 percentage points higher than the away team"**. Not parallel with item 7. Fix: "Drives for the home team are predicted to have a scoring probability 0.36 percentage points higher than drives for the away team".
49. **"only 20 fell outside the 0 to 1 (0.07%)"**. Missing a noun. Fix: "only 20 fell outside the range of 0 to 1 (0.07%)".
50. 5.3: **"After adding a first play deep-pass, the prediction rises to 3.20 points"**. Fix: "With a first-play deep pass, the prediction rises to 3.20 points".
51. 5.4 item 20: **"because of the harder difficulty of completing a deep pass"**. "Harder difficulty" repeats itself. Fix: "because deep passes are harder to complete".
52. 5.4 item 20: **"the high risk-high reward factor"**. Fix: "the high-risk, high-reward nature".

### 6. Findings and recommendations

53. **"The models stand to agree"**. "Stand to" means "are likely to gain". Fix: "The models agree".
54. **"The play caller should be calling post-takeaway drives"**. Fix: "The play caller should call post-takeaway drives".
55. **"4th quarter drives"**. Hyphen before a noun. Fix: "4th-quarter drives".
56. **"Compared to ordinary drives from the same bands"**. "Ordinary" is used here only; the report's group name is "Other". Fix: "Compared with Other drives from the same bands".

### 7. Limitations

57. **"sacks are counted as non-deep pass first plays"**. Fix: "sacks are counted as first plays that were not deep passes".
58. **"hold less than 30 drives"**. Drives are counted. Fix: "hold fewer than 30 drives".
59. **"As a descriptive study, it cannot show cause because coaches choose when the call is for a deep pass."** "It" has nothing to point to. Fix: "Because this is a descriptive study and coaches choose when to call a deep pass, it cannot show cause." (or "this study cannot show cause").
60. **"the aptitude of each teams' different units (offense, defense, special teams.)"**. Apostrophe and period placement. Fix: "the ability of each team's units (offense, defense, special teams)."
61. **"you would need comparisons broken down to tier rankings ... but the data would not be large enough for that granularity"**. Fix: "you would need comparisons within tiers of offensive and defensive success metrics, but there would not be enough drives in each tier".
62. **"The first play could randomly be assigned"**. Fix: "The first play could be randomly assigned".
63. "special teams takeaways" (no hyphen) and "special-teams fumbles" (hyphen) in the same section. Hyphenate before a noun in both: "special-teams takeaways".

### 8. Next steps

64. **"In BUAN 381 these models could also be tested on drives that they were not fitted to by fitting on 2021-2024 and predicting 2025 with a comparison against simple baselines."** Long and hard to follow. Fix: "In BUAN 381, these models could be tested on drives they were not fitted to: fit them on 2021-2024, predict 2025, and compare them with simple baselines."
65. **"would need a model of turnover risk, data on called deep passes rather than strictly thrown deep passes, to include sacks and pass-rush pressures, and plays assigned by chance"**. The list items are not parallel ("to include" is a different form). Fix: "would need a model of turnover risk; data on called deep passes rather than only thrown ones, so that sacks and pass-rush pressures are included; and plays assigned by chance in practice or simulation."
66. The prescriptive statement is repeated word for word from Section 1. That may be intended; if not, the Decision / Objective / Constraint lines could stand on their own.

## Part B: Consistency across the report

67. **Group names.** "Other"/"other", "Takeaway"/"takeaway" and "Turnover on downs"/"Turnover on Downs" are capitalized differently from sentence to sentence. Suggestion: lower case in running text ("takeaway drives", "other drives"), or capitalize "Other" every time it names the group, as the model sections do.
68. **"TD".** Used in sub-questions 10-12 but never defined. Suggestion: write "touchdown", or define "TD" the first time.
69. **Hyphens before nouns.** "10 yard band(s)" appears in sub-questions 7, 8 and 9; elsewhere it is "10-yard band". Same for "turnover-on-downs" (Sections 6 and the executive summary) vs "turnover on downs".
70. **Contractions.** "doesn't" (5.1, 5.2) and "can't" (Limitations) in an otherwise formal report. Suggestion: "does not", "cannot".
71. **"Compared to" / "compared with".** Both are used. Optional; "compared with" is the usual choice for side-by-side numbers.

## Not flagged

- Numbers, figure and table references, and the references list (covered by the number audit and the build checks).
- Football terms and abbreviations already defined (TA, TOD, O).
- Your interpretation and recommendations, apart from the grammar in them.
