# Final_STAT107
## Can quarterback statistics predict the NFL MVP?

## Function files:
- 00_requirements.R: installs and loads all packages used in the project.
- 01_funct_DataCleaning.R: functions for loading and checking the data, creating per-game variables, within-season ranks and z-scores, and the validation/odds-ratio helpers used by the models.
## Analysis files:
- 11_DataCleaning.Rmd: loads the winners and candidates, checks for missing values, duplicates, and MVP counts per season (dropping seasons with no other vote-getter), creates new variables, and saves the result to 12_DataSaving.RData.
- 21_Modeling.Rmd: logistic regression (glm) with odds ratios, and a train (2001-2015) / test (2016-2025) check against random-guess and best-record baselines; saves 22_ModelResults.RData.
- 31_DataVisualization.Rmd: faceted summaries, standardized comparison, model-result plots, and historical context.
- 12_DataSaving.RData: cleaned data created by 11_DataCleaning.Rmd.
- 22_ModelResults.RData: model output created by 21_Modeling.Rmd.
- data from https://www.pro-football-reference.com: MVP-winners_01-25.csv, candidates_01-25.csv
- MVP-winners_01-25.csv: every quarterback AP MVP winner 2001-2025 with team, record, passing/rushing stats, sacks, and AP votes (running-back winners are excluded).
- candidates_01-25.csv: the other quarterbacks who received MVP votes in those seasons (finish, record, passing/rushing stats, sacks).
## Report file:
- FinalReport.Rmd & PDF: question, methods, results, and conclusions.

## Reproduce
1. Download or clone the repository and open the project folder in RStudio.
2. Run 00_requirements.R.
3. Knit 11_DataCleaning.Rmd, then 21_Modeling.Rmd, then 31_DataVisualization.Rmd, then FinalReport.Rmd.
