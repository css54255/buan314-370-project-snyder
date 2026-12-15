# Exploration plan

Written 2026-12-15 for Prompt 6.1. No analysis was run to write it. Data: `data/processed/drives.csv`; variables are defined in `documentation/codebook.md`.

**Status:** Cole's expectations were entered on 2026-12-15, before any results were computed. Ready for Prompt 6.2.

**How to fill this in:** delete sub-questions you do not want and add any that are missing. Then write one sentence in "What I expect" for every row, before Prompt 6.2 is run. Leave "What I found" blank until the tables exist.

**Terms used below**

- **Start groups:** the three values of `start_type`: takeaway, turnover on downs, other.
- **Band:** the 10-yard band of starting field position, `field_band`.
- **Gap:** the takeaway group's average minus another group's average, worked out separately against the turnover on downs group and the other group.
- **Same-band gap:** the gap inside each band, averaged across bands with each band weighted by its number of takeaway drives. It compares takeaway drives with drives that started in the same bands.

## Sub-questions

| No. | Sub-question | Variables involved | Summary or comparison that would answer it | Chart form | What I expect | What I found |
|---|---|---|---|---|---|---|
| 1 | How many points do drives produce? | `points` | Number and share of drives with 0, 3, 6, 7 and 8 points; mean, median and standard deviation | Column chart | I would expect that the average drive produces around 3 points | |
| 2 | Where do drives start? | `yards_to_end_zone`, `field_band` | Mean, median, quartiles, minimum and maximum; number and share of drives in each band | Histogram | I expect that the average drive starts between the further bands between team's own 20 and 40 yard line | |
| 3 | How many points per drive does each start group produce? | `points`, `start_type` | Mean, median and standard deviation of points for each group; gaps in the means | Stacked bars showing each group's share of 0, 3, 6, 7 and 8 points, labeled with the mean | I expect that the drives starting after a takeaway score more points on average than drives starting any other way| |
| 4 | What share of each start group's drives end in a touchdown? | `touchdown`, `start_type` | Table of touchdown yes/no by group, with the touchdown rate for each group; gaps in the rates | Bar chart | I expect that the touchdown rate for drives starting after a takeaway are higher than other drives | |
| 5 | How different is starting field position between the start groups? | `yards_to_end_zone`, `field_band`, `start_type` | Mean, median and quartiles for each group; share of each group's drives in each band | Box plots side by side | I think drives starting after a takeaway will have a higher amount of observations with better field position than other drives| |
| 6 | How do points change with yards to the end zone? | `points`, `yards_to_end_zone` | Correlation; mean points at each starting yard line, and in each band | Scatter plot of mean points by yard line, dot size showing the number of drives, with a smoother | I expect that drives starting with field position closer to the opponent's endzone will produce more points | |
| 7 | Within the same band, how do points per drive compare across the start groups? | `points`, `start_type`, `field_band` | Mean points for each group in each band; number of bands where takeaway drives are higher and where they are lower | Line chart across bands, one line per group | I expect that in a comparison between each group at the same 10 yard bands for starting field position, drives starting after a takeaway will produce more points relative to each 10 yard band | |
| 8 | Within the same band, how do touchdown rates compare across the start groups? | `touchdown`, `start_type`, `field_band` | Touchdown rate for each group in each band; number of bands where takeaway drives are higher and where they are lower | Heat map, groups by bands | I expect that the touchdown rate for drives that start after a takeaway will produce a higher touchdown rate compared to other drives within the same 10 yard band | |
| 9 | How much of the takeaway group's gap is left once drives are compared within the same band? | `points`, `touchdown`, `start_type`, `field_band` | Overall gap beside the same-band gap, for points and for touchdown rate | Dumbbell chart (overall gap and same-band gap joined by a line) | I expect the gap to narrow once the drives are matched to 10 yard bands | |
| 10 | Is the same-band gap similar in every season? | `points`, `touchdown`, `start_type`, `field_band`, `season` | Same-band gap for points and for touchdown rate in each season, 2021 to 2025 | Line chart by season | I expect that the gap will be similar between seasons | |
| 11 | Does the answer change when special teams takeaways are left out? | `points`, `touchdown`, `start_detail`, `start_type`, `field_band` | Mean points, touchdown rate and same-band gap with all takeaways, and again without the muffed kicks (see the limit below) | Dot plot, with and without | I expect that the results will be similar with and without including special teams takeaways | |
| 12 | Do drives with unusual starting situations change the answer? | `points`, `touchdown`, `score_margin`, `half_seconds_left`, `start_type`, `field_band` | Number and share of each group's drives that start with a margin above 21 points either way, or with under 120 seconds left in the half or overtime; same-band gap with and without them | Dot plot, with and without | I expect the gap to become smaller if unusual situations are left out i.e. large blowouts, drives with under 2 minutes left on the clock | |

**Limit on sub-question 11.** The processed data can identify only part of the special teams takeaways: the labels MUFFED_PUNT, MUFFED_KICKOFF and MUFFED_FG (82 drives in the codebook). Fumbles lost on kick and punt returns carry the label FUMBLE, the same as fumbles on offensive plays. The cleaning plan (step 9, option C) counted 73 of them before the kneel-only drives were dropped. Leaving those out as well would need a new variable from the raw files.

**Cutoffs in sub-question 12.** 21 points is three touchdowns with extra points, and 120 seconds is the two-minute warning. They were set before looking at any results and can be changed now.

## Which words of the problem statement each sub-question serves

| No. | Words in the statement | Coverage requirement it meets |
|---|---|---|
| 1 | "how many points per drive" | One variable: the outcome |
| 2 | "starting field position" | One variable: a main driver |
| 3 | "points per drive", "for drives that start after a takeaway, turnover on downs, or any other way" | Two variables: numeric by category |
| 4 | "the touchdown rate for drives that start after a takeaway, turnover on downs, or any other way" | Two variables: category by category |
| 5 | "what field position explains on its own" | Two variables: numeric by category |
| 6 | "what field position explains on its own" | Two variables: numeric by numeric |
| 7 | "for drives within the same 10-yard band of starting field position" | Three variables: within groups |
| 8 | "the touchdown rate", "within the same 10-yard band of starting field position" | Three variables: within groups |
| 9 | "whether drives that start with a takeaway produce more points than what field position explains on its own" | Three variables: within groups |
| 10 | "compared over the 2021-2025 regular seasons" | Time |
| 11 | "after the team's defense or special teams produces a takeaway" | Three variables: within groups |
| 12 | "what field position explains on its own" | Unusual values (the processed data have no missing values) |
