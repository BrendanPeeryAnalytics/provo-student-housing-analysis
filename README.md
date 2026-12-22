# Student housing satisfaction in Provo

**68.9% of students who answered the overall question were satisfied or very satisfied with their housing.** Location earned the most favorable ratings. Maintenance response earned the fewest, though it also had the most students who gave no rating.

![Location led at 83.0% positive, followed by living space at 69.9%. Maintenance response was lowest at 51.7%.](housing.png)

## Who answered?

Our team collected 144 responses. We restricted the analysis to 136 current students. One skipped the overall question, leaving 135 ratings.

| Overall rating | Students | Share |
| --- | ---: | ---: |
| Very satisfied | 18 | 13.3% |
| Satisfied | 75 | 55.6% |
| Neutral | 26 | 19.3% |
| Dissatisfied | 13 | 9.6% |
| Very dissatisfied | 3 | 2.2% |

## How we sampled

We randomly selected 20 complexes from a list of student housing properties, then selected up to two buildings per complex without replacement. We knocked on doors and invited available residents to participate.

Some doors were skipped, residents could decline, and the list did not cover every student residence. These unweighted results describe the students who responded. We cannot assume they represent all students in Provo.

## Why the denominator matters

For maintenance, 62 of 120 students who gave a rating responded positively. Dividing by all 136 students would lower the result from **51.7% to 45.6%** by counting 16 nonratings against maintenance. A follow-up survey could ask whether students requested maintenance before asking them to rate the response.

## Reproduce the analysis

From the repository directory, run the following in R.

```r
source("analysis.R")
source("sampling.R")
```

[analysis.R](analysis.R) checks the totals, prints the results and rebuilds the figure. It uses base R with optional ragg for rendering. [sampling.R](sampling.R) illustrates the two random stages with synthetic building counts and the original seeds. It does not reconstruct field visits.

[ratings.csv](ratings.csv) contains one row per question. Columns score1 through score5 count responses from least to most favorable. The unrated column combines missing answers and nonrating choices. The positive share divides scores 4 and 5 combined by the sum of scores 1 through 5. Each student can contribute to several rows.

[report.qmd](report.qmd) renders an HTML summary with Quarto and knitr.

[prepare.R](prepare.R) documents the optional aggregation step for researchers with authorized access to the private scored export. It reads a path from the HOUSING_SCORED_CSV environment variable. No individual responses, addresses, property names or timestamps are included.

## Credits

Original STAT 234 research by Brendan Peery, Whitney Tippets and Taran Stout at Brigham Young University. This portfolio adaptation uses the team's aggregate results and includes AI-assisted R refactoring, visualization and documentation.
