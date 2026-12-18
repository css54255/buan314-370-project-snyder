# Report draft (Part 10)

## Title page

Beyond Field Position: Testing for Momentum After NFL Turnovers, Cole Snyder, BUAN 314 - Dr. Levkoff, December 17, 2026, https://github.com/css54255/buan314-370-project-snyder

Interactive report: [GitHub Pages address, to be added after Part 11]

## Executive summary

An NFL play caller wants to know if drives after a takeaway produce more due to factors beyond field position. Using data from 28,403 regular-season drives from 2021 to 2025, drives following a takeaway averaged 2.95 points scored per drive compared to 1.96 points per drive for other drives. Drives following a takeaway started at a median of 50 yards from the end zone, which is 25 yards shorter than the 75 yard median for other drives. As drives start farther from the end zone, points scored falls. After comparing drives within the same 10-yard band, the advantage that takeaway drives had falls to -0.10 points compared with other drives, and the remaining advantage over drives after a turnover-on-downs largely comes from the 4th quarter. Two linear models built on information known at the first snap explain only 7-8% of the variation from drive-to-drive. I recommend that the play caller should call post-takeaway drives in accordance with field position and game situation rather than taking more risks because of an assumed gain in momentum.

## 1. Business problem

Following a takeaway, the offense often starts their drive with better field position than other drives, and many would think that this comes with a boost in momentum. A play caller then must decide if drives after a takeaway should be called more aggressively. This report addresses the descriptive and predictive statements found below, and it comes back to the prescriptive statement in Section 8.

**Descriptive statement.**
An NFL play caller, whether it be the head coach or offensive coordinator, needs to know how many points per drive as well as the touchdown rate for drives that start after a takeaway, turnover on downs, or any other way, compared over the 2021-2025 regular seasons for drives within the same 10-yard band of starting field position. The goal is to determine whether drives that start with a takeaway produce more points than what field position explains on its own, so the play caller can decide how aggressively he should call plays after the team's defense or special teams produces a takeaway.

**Predictive statement.**
At the first snap of the drive, the NFL play caller wants to predict the points his offense will score on a drive (0-8) and whether it results in a score (touchdown or field goal) using drives from the 2021-2025 NFL regular seasons based on how the drive started, his offense's starting field position, the score margin, how much time is left in the half, whether his team is at home or away, and the pregame point spread so he can determine how aggressively he should call plays after the team's defense or special teams produces a takeaway.

**Prescriptive statement.**
With these predictions based on drives from the 2021-2025 NFL regular seasons, the play caller must decide how often he should call a deep pass of 20+ air yards on the first play of post-takeaway drives to maximize his offense's expected points per drive, while keeping the chance of the drive ending in a turnover under 10%. This would allow him to determine a 20+ air yard pass rate in his game plan before the game starts.

## 2. Data

The data are nflverse's public play-by-play files from the 2021 to 2025 NFL regular seasons. They were downloaded by script and validated against nflverse's checksums. In the raw files, there are 247,284 plays. After data cleaning, rows became one offensive drive, which came out to 28,403 drives from the regular seasons. Table 1 lists the variables that were used. The full codebook is in Appendix A.

[TABLE 1: key variables, built from documentation/codebook.md: start_type, yards_to_end_zone, field_band, points, touchdown, any_score, score_margin, half_seconds_left, home_offense, spread_offense, first_play_deep, turnover]

## 3. Preparing the data


There were 4 decisions that had the biggest impact in shaping the data. Postseason data (11,351 plays) were removed because the questions are based on the regular season, and with higher stakes in the postseason, situational nuance is factored in more heavily with the season on the line. Drives in which the offense did not run a play, along with drives where the offense only knelt to run out the clock (228 and 939 drives, respectively) were removed because there was not an attempt to score on these drives. Takeaways included turnovers caused by special teams, because these takeaways give the offense the ball unexpectedly just as takeaways by the defense do. These cleaning decisions took the data from 247,284 plays to 28,403 drives. Every cleaning step, with the rows before and after it, is listed in Appendix B.

## 4. Exploratory analysis

### Sub-question 1: How many points do drives produce?

The mean points per drive is 2.062, with a median of 0 and standard deviation of 2.865 (28,403 drives). These statistics reflect that the largest amount of drives end in 0 points scored.

### Sub-question 2: Where do drives start?

Mean for start of drive field position is 70.8 yards (from the opponents endzone), median is 75 yards (28,403 drives). The mean of 70.8 yards away falls between a team's own 20 and 40 yard line, which equates to 60 to 80 yards from the opponents end zone.

These cover the baseline for the project.

### Sub-question 3: How many points per drive does each start group produce?

Mean points scored on post-takeaway (TA) drives are 2.948, while drives starting from turnover on downs (TOD) and other ways (O) are 2.006 and 1.958, respectively (2,922 takeaway, 1,426 turnover on downs and 24,055 other drives). Takeaway drives scored more points than TOD drives and Other drives.

### Sub-question 4: What share of each start group's drives end in a touchdown?

Touchdown rate for drives starting after a takeaway is 31.72%, 20.83% for drives after turnover on downs, and 21.78% for other (2,922 takeaway, 1,426 turnover on downs and 24,055 other drives). Touchdown rate for Takeaway drives was higher than TOD and Other drives.

### Sub-question 5: How different is starting field position between the start groups?

Mean yards to end zone after a takeaway is 50.6 yards, 63.2 for turnover on downs, 73.7 for other; the medians are 50, 62 and 75 yards, respectively (2,922 takeaway, 1,426 turnover on downs and 24,055 other drives). Takeaway drives on average start closer to the opponent's end zone than drives starting from TOD or Other (Figure 1).

[FIGURE: output/figures/fig05_start_position.png | Title: "Drives after a takeaway typically start 50 yards from the end zone, compared with 62 after a turnover on downs and 75 for other drives"]

Sub-questions 3-5 take a look at the raw differences between the start groups. Next, the report shows field position data.

### Sub-question 6: How do points change with yards to the end zone?

For each starting band, the mean points scored for each band (in parentheses, based on yards to opponent's end zone) are as follows: (1-10) 5.602 points, (11-20) 4.611 points, (21-30) 4.312 points, (31-40) 3.388 points, (41-50) 2.846 points, (51-60) 2.546 points, (61-70) 2.163 points, (71-80) 1.854 points, (81-90) 1.490 points, (91-99) 1.344 points, with a correlation coefficient of -0.223 (28,403 drives). Drives that start within the closest band to the end zone score more points than further bands (Figure 2).

[FIGURE: output/figures/fig06_points_by_position.png | Title: "Drives starting in the 10-yard band closest to the end zone average 5.60 points, compared with 1.34 points for drives starting 91 or more yards away"]

### Sub-question 7: Within the same band, how do points per drive compare across the start groups?

For each of drives starting after Takeaway (TA), Turnover on downs (TOD), and Other (O) the mean points per drive for the following 10 yard bands: (1-10) TA 5.624, TOD 4.250, O 5.750; (11-20) TA 4.519, TOD 4.696, O 5.300; (21-30) TA 4.497, TOD 3.305, O 4.207; (31-40) TA 3.547, TOD 2.543, O 3.725; (41-50) TA 3.082, TOD 2.652, O 2.762; (51-60) TA 2.532, TOD 2.300, O 2.590; (61-70) TA 1.864, TOD 1.758, O 2.198; (71-80) TA 1.569, TOD 1.600, O 1.869; (81-90) TA 1.580, TOD 0.863, O 1.507; (91-99) TA 1.327, TOD 1.341, O 1.347 (2,922 TA, 1,426 TOD and 24,055 O drives; fewer than 30 drives in 1-10 for TOD (4) and O (16), and in 11-20 for TOD (23)). Scoring is higher for 7 of the 10 bands vs TOD, and only 3 of 10 vs Other (Figure 3).

[FIGURE: output/figures/fig07_points_by_band_and_start.png | Title: "Within the same 10-yard band, drives after a takeaway average more points in 7 of 10 bands compared with turnover on downs drives, but in only 3 of 10 compared with other drives"]

### Sub-question 8: Within the same band, how do touchdown rates compare across the start groups?

Touchdown rates within each 10 yard band for drives starting after a Takeaway (TA), Turnover on Downs (TOD), Other (O) are as follows: (1-10) TA 71.6%, TOD 50%, O 75%; (11-20) TA 48.6%, TOD 43.5%, O 66.7%; (21-30) TA 48%, TOD 30.5%, O 43.1%; (31-40) TA 36.6%, TOD 21.4%, O 37.1%; (41-50) TA 32.4%, TOD 27.5%, O 29.7%; (51-60) TA 25.9%, TOD 25.5%, O 28.6%; (61-70) TA 18.3%, TOD 19.2%, O 24.6%; (71-80) TA 17.3%, TOD 17.4%, O 20.6%; (81-90) TA 18.5%, TOD 9.7%, O 17.1%; (91-99) TA 14.5%, TOD 14.5%, O 16% (2,922 TA, 1,426 TOD and 24,055 O drives; fewer than 30 drives in 1-10 for TOD (4) and O (16), and in 11-20 for TOD (23)). Takeaway is higher in 7 out of 10 bands vs TOD, and 3 of 10 vs other.

### Sub-question 9: How much of the takeaway group's gap is left once drives are compared within the same band?

The gap between points scored on Drives after a takeaway compared with drives after a turnover on downs or other, and for touchdown rate: Overall gap TA vs TOD goes from 0.942 to 0.466 for points, 10.9 percentage points to 6.74 percentage points; TA vs O goes from 0.990 to -0.102 for points, 9.95 percentage points to -2.27 percentage points for touchdown rate (2,922 TA, 1,426 TOD and 24,055 O drives). The gap narrows vs TOD, but essentially disappears vs Other (Figure 4). I interpreted that once drives are placed within their respective 10 yard starting bands, takeaway drives averaged more points compared within the same band to TOD drives, but slightly fewer than Other drives in 7 of the 10 bands. After running checks, I found that the gap vs TOD was 0.364 points in the 4th quarter, but only 0.048 in the rest of the game (Figure 5). This suggests that the extra points after a takeaway mostly come from field position, so there is no indication that the play caller should call plays differently after a takeaway for that field position.

[FIGURE: output/figures/fig09_gap_overall_vs_same_band.png | Title: "Compared within the same 10-yard bands, the gap in average points after a takeaway shrinks from 0.94 to 0.47 vs turnover on downs drives, and from 0.99 to -0.10 vs other drives"]

[FIGURE: output/figures/fig09a_gap_by_quarter.png | Title: "Within the same 10-yard bands, drives after a takeaway average 0.36 more points than drives after a turnover on downs in the 4th quarter, compared with 0.05 more in the rest of the game"]

With data comparisons regarding field position done, the next portion will show the robustness of the data between the gaps among start groups.

### Sub-question 10: Is the same-band gap similar in every season?

Same-band gaps, with touchdown rate gaps in percentage points: 2021: Points vs TOD gap is 0.073, points vs Other gap is 0.001, Touchdown rate vs TOD is -0.43, Touchdown rate vs other is -2.48; 2022 Points vs TOD gap is 0.740, points vs other gap is -0.041, TD rate vs TOD is 9.06, TD rate vs other is -0.68; 2023 (in the same order moving forward): 0.601, -0.616, 8.70, -9.13; 2024: 0.295, 0.101, 4.77, -0.19; 2025: 0.837, 0.008, 13.58, -0.30 (takeaway drives by season, 2021 to 2025: 598, 596, 620, 570, 538). The gap changes from 0.073 to 0.837 vs TOD, and -0.616 to 0.101 vs Other.

### Sub-question 11: Does the answer change when special teams takeaways are left out?

Takeaway averages and same-band gaps, with touchdown rate gaps in percentage points. Including muffed-kick drives (2,922 takeaway drives): Mean points 2.948, Touchdown rate 31.72%, Points vs TOD 0.466, Points vs Other -0.102, TD rate vs TOD 6.74, TD rate vs other -2.27; Excluding muffed-kick drives (2,840 takeaway drives): Mean points 2.926, TD rate 31.55%, Points vs TOD 0.480, Points vs Other -0.079, TD rate vs TOD 6.91, TD rate vs Other -1.85. The difference was only 0.014 vs TOD, and 0.023 vs Other. Overall, these are similar, with the bigger difference showing when compared to Other drives.

### Sub-question 12: Do drives with unusual starting situations change the answer?

Same-band gaps, with touchdown rate gaps in percentage points. All drives, including score margins above 21 points and under 120 seconds left in the half/overtime (2,922 takeaway drives): Points vs TOD 0.466, Points vs Other -0.102, TD rate vs TOD 6.74, TD rate vs other -2.27; Excluding unusual drives (2,450 takeaway drives): Points vs TOD 0.333, Points vs other -0.131, TD rate vs TOD 4.18, TD rate vs other -2.85. The gap goes from 0.466 to 0.333 vs TOD, and from -0.102 to -0.131 vs Other.

### Correlation matrix

[FIGURE: output/figures/fig_correlation_heatmap.png | Title: "Of all the variables in the study known at the start of a drive, yards from the end zone has the strongest correlation with points (-0.22)"]

Figure 6 is a summary of the correlations. Among variables that are known at the start of the drive, yards to the end zone has the strongest relationship with points scored (-0.22). Starting a drive after a takeaway is strongly tied to closer starting field position (-0.44), which shows why field position needs to be held fixed when making comparisons among starting groups.

## 5. Predictive models

Two linear regression models were fitted on all 28,403 drives. The points model predicts the points scored on the drive (0 to 8), and the scoring model, a linear probability model, predicts whether the drive ends in a touchdown or field goal. Both models use the first seven predictors below; the first-play deep pass and deep pass x takeaway are in the points model only.

### Predictors and why I chose them

- Yards to the end zone: negative, because as you get further from the end zone, you have more distance to get into scoring position
- Pregame spread: positive, because better teams with a higher point spread usually have more talent, which would give a better chance for scoring points
- Seconds left in the half: positive, because if there are more seconds left in the half, the teams have more time to make decisions and are less rushed, which leads to better drives.
- Score margin: negative, because a team that is down by more points is more likely to take risks to score more points
- After a takeaway (vs. other): positive, because the momentum of the game shifts for the offense when the defense or special teams gets a takeaway
- After a turnover on downs (vs. other): positive, because this also creates a momentum shift
- Home offense: positive, because as fans are quieter for the home offense, they have an easier time running their offense, as well as being more comfortable
- First-play deep pass: negative, because deep passes are less likely to be executed compared to a run or shorter pass due to the need for pass blocking to hold up, and differing quarterback ability across the league
- Deep pass x takeaway: positive, because the momentum from the takeaway gives play callers and offensive players more confidence to execute a deep pass.

### 5.1 Points model (regression)

1. Each extra yard to the end zone goes with 0.0410 fewer points, holding the other predictors fixed.
2. Each extra point in the pregame spread goes with 0.0539 more points, holding the other predictors fixed.
3. Each extra second left in the half goes with 0.000409 more points, holding the other predictors fixed.
4. Each extra point in the score margin goes with 0.0122 fewer points scored, holding the other predictors fixed.
5. Among drives without a deep first pass, drives after a takeaway are predicted to score 0.1388 more points than Other drives, holding all other predictors fixed.
6. Drives after a turnover on downs are predicted to score 0.2458 points less than Other drives, holding all other predictors fixed.
7. Drives for the home team are predicted to score 0.0281 more points than drives for the away team, holding all other predictors fixed. For home offense, the 95% range includes 0, so the direction is not settled.
8. Among drives that did not start after a takeaway, drives with a first play deep pass are predicted to score 0.5514 more points than drives without a first play deep pass, holding all other predictors fixed.
9. The predicted gap between drives with and without a first play deep pass is 0.0583 points smaller after a takeaway (0.4931) than on drives that did not start after a takeaway (0.5514), holding all other predictors fixed. The 95% range includes 0, so the direction is not settled.
10. With a 0.071 R^2 and 2.76 points typical error, the model accounts for 7.1% of the variation in points between drives, leaving most of the variance unexplained. The typical error of 2.76 is the usual size of a miss (Figures 7 and 8). This was measured on the same drives used to fit the model, so it doesn't show how well it would predict new ones.

[FIGURE: output/figures/fig_points_predicted_actual.png | Title: "The points model never predicts more than 5.8 points, so it falls short on every touchdown drive"]

[FIGURE: output/figures/fig_points_errors.png | Title: "The points model's typical miss is 2.76 points, more than the 2.06 points an average drive scores"]

### 5.2 Scoring model (linear probability model)

11. Each extra yard to the end zone goes with 0.782 fewer percentage points for the probability of scoring, holding all other predictors fixed.
12. Each extra point on the pregame spread goes with 0.776 more percentage points in the probability of scoring, holding the other predictors fixed.
13. Each extra second left in the half goes with 0.00586 more percentage points in the probability of scoring, holding the other predictors fixed.
14. Each extra point in the score margin goes with 0.059 fewer percentage points in the probability of scoring, holding the other predictors fixed.
15. Drives after a takeaway are predicted to have a scoring probability 2.40 percentage points higher than Other drives, holding all other predictors fixed.
16. Drives after a turnover on downs are predicted to have a scoring probability 4.59 percentage points lower than Other drives, holding all other predictors fixed.
17. Home teams are predicted to have a scoring probability 0.36 percentage points higher than the away team, holding all other predictors fixed. The 95% range includes 0, so the direction is not settled.
18. The scoring model is right 4.2 percentage points more often than always guessing "no score" (Figure 9). This was measured on the same drives used to fit the model, so it doesn't show how well it would predict new ones.

The scoring model has an R^2 of 0.0791. With a cutoff of 0.5, it classified 18,565 of 28,403 drives correctly (65.36%), compared with 17,385 (61.21%) by always guessing "no score" (see the classification table).

Of the 28,403 predicted probabilities, only 20 fell outside the 0 to 1 (0.07%), so this weakness of the linear probability model does not have much of a practical effect.

[FIGURE: output/figures/fig_score_probability.png | Title: "The scoring model predicted a score for 24.9% of the drives that scored, compared with 9.0% of the drives that did not"]

### 5.3 Predictions for three cases

In the same game situation (an away team that was a 3-point underdog, trailing by 4 with 480 seconds left in the half), a drive after a takeaway that starts at midfield is predicted to score 2.71 points, compared to 1.54 points predicted for a drive starting at the offense's own 25, which is a difference of 1.16 points. Most of this gap comes from the difference in starting field position, not the takeaway term (0.14). After adding a first play deep-pass, the prediction rises to 3.20 points, but with only 126 takeaway drives to pull from, the estimate is uncertain. The scoring model predicts a 0.5258 probability of a score for both takeaway drives, which are the same because the deep pass is not in the scoring model, compared with 0.3063 for the drive starting at the offense's own 25.

### 5.4 Signs that surprised me

19. Turnover on downs: I expected a positive slope because of momentum, but the slope was negative in both models. Based on simple averages, these drives score slightly more than other drives (2.01 vs 1.96 points), while also typically starting closer at 62 yards from the end zone compared to 75. This would suggest that their closer start may account for the higher average, since from the same yard line, with the other predictors held fixed, Other drives are predicted to score more points.
20. First-play deep pass: I expected that this would be negative because of the harder difficulty of completing a deep pass, but the slope was positive (0.5514 points). However, this may reflect the high risk-high reward factor of calling that deep pass, so the deep passes that are successful may make up for that difficulty. Also, the data only count passes that were thrown, so plays that ended in a sack are in the "not deep" group, which may make deep passes look better than they are.
21. Deep pass x takeaway: Only 126 takeaway drives opened with a deep pass, and the range runs from -0.574 to 0.458 points. This is not enough data to conclude that my expectation was wrong.

## 6. Findings and recommendations

The raw advantage for takeaway drives of about one point per drive is mostly attributed to field position. Compared to ordinary drives from the same bands, the advantage disappears. Compared to turnover-on-downs drives, there is still a small gap within the same bands, but this is mostly from the difference in the 4th quarter. The models stand to agree that starting field position is the dominant factor, and any takeaway effect is small (0.14 points) relative to the typical miss (2.76). The play caller should be calling post-takeaway drives based on field position and game situation rather than an assumed boost in momentum, and could further inspect 4th quarter drives after a turnover on downs.

## 7. Limitations


The results cover the five most recent completed NFL seasons and leave out playoff games, kneel-down drives, and drives without an offensive snap. Some special-teams fumbles cannot be separated from offensive fumbles, and sacks are counted as non-deep pass first plays, so "deep pass" only accounts for passes that were actually thrown. Multiple bands close to the end zone hold less than 30 drives in some groups. As a descriptive study, it cannot show cause because coaches choose when the call is for a deep pass. Both models were evaluated on the same drives that were used to fit them, so the accuracy they provide on new games is unknown.

Neither model predicts turnovers, so the 10% turnover limit in the prescriptive statement can only be checked against observed rates. After a takeaway, drives that opened with a deep pass ended in a turnover 16.67% of the time (21 of 126 drives), compared with 7.87% for drives without one (220 of 2,796).

**Limit on sub-question 11.** Only part of the special teams takeaways can be identified: muffed punts, kickoffs and field goals (82 drives). Fumbles lost on kick and punt returns are recorded the same way as fumbles on offensive plays, so about 73 of them cannot be separated. Leaving those out as well would need a new variable built from the raw files.

The play caller would want to conclude that calling a deep pass right after a takeaway will result in more points on the drive. My data can't support that because while the point spread takes into account the overall skill of each team, it does not directly measure the aptitude of each teams' different units (offense, defense, special teams.) To find out, you would need comparisons broken down to tier rankings of offensive and defensive success metrics, but the data would not be large enough for that granularity. Comparing similar tiers makes the comparison fairer, but the coach still chose when to throw deep. He may have seen something the tiers do not capture, such as a favorable matchup or an injured cornerback. To rule this out, the choice has to be made by chance instead of by the coach. The first play could randomly be assigned in practice or a simulation.

## 8. Next steps

In BUAN 381 these models could also be tested on drives that they were not fitted to by fitting on 2021-2024 and predicting 2025 with a comparison against simple baselines. Better predictors could include down and distance, ratings for offensive and defensive units, and quarterback quality. The prescriptive question (how often to throw a deep pass on the first play after a takeaway, to maximize expected points while keeping turnover risk under 10%) would need a model of turnover risk, data on called deep passes rather than strictly thrown deep passes, to include sacks and pass-rush pressures, and plays assigned by chance in practice or simulation.

- Decision: How often to call a deep pass (20+ air yards) on the first play after a takeaway
- Objective: Maximize expected points per post-takeaway drive
- Constraint: Chance of the drive ending in a turnover (lost fumble or interception) stays below 10%
- Prescriptive statement: With these predictions based on drives from the 2021-2025 NFL regular seasons, the play caller must decide how often he should call a deep pass of 20+ air yards on the first play of post-takeaway drives to maximize his offense's expected points per drive, while keeping the chance of the drive ending in a turnover under 10%. This would allow him to determine a 20+ air yard pass rate in his game plan before the game starts.

## References

Carl S, Baldwin B (2026). *nflfastR play-by-play data, 2021-2025 seasons* (built with nflfastR 6.0.0.9002). nflverse, https://github.com/nflverse/nflverse-data/releases/tag/pbp. Licensed CC-BY-4.0. Accessed 7 December 2026.

Carl S, Baldwin B (2026). *nflfastR: Functions to Efficiently Access NFL Play by Play Data.* R package version 6.0.0.9003, https://nflfastr.com/.

## Appendix A: Codebook

## Appendix B: Wrangling log

## Appendix C: AI-use statement

I used Claude Code (Anthropic's Claude, model Claude Opus 5.5) as an AI assistant on this project. I made the decisions: the research questions, the data source, every cleaning step, the variables in the models, and the figure titles. Claude wrote and ran all of the R code, drafted the documentation, and drafted prompts that I reviewed before sending. For this report, Claude also gave me short guide drafts for each section, which I used to write my own text, and made small wording fixes at my request. I checked its work by approving each cleaning step and model before it ran, comparing reported numbers with the saved tables, relying on scripts that stop when a number does not match the plan and on 29 automatic data tests, and re-running everything from the raw data with one master script. Every prompt and its result is recorded in documentation/prompt_log.md.
