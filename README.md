# Student housing satisfaction in Provo

## Run and verify the public analysis

Install R 4.5.3 and [Quarto](https://quarto.org). Download and unpack the repository, open a terminal in its root and run:

```sh
Rscript --vanilla run_all.R
```

The first run needs internet access for missing R packages. Source builds may require compilers and system libraries (see the [Linux setup](.github/workflows/reproduce.yml)). The script checks versions against [renv.lock](renv.lock), restores missing or mismatched packages to a separate user cache, and checks the published estimates. It writes HTML reports, charts and session information into a fresh `run-*` directory. Keep that folder together to view the reports and exclude it from commits.

[GitHub Actions](https://github.com/BrendanPeeryAnalytics/provo-student-housing-analysis/actions/workflows/reproduce.yml) runs the same command on pushes and pull requests. This check covers the public inputs below. Optional private inputs and live data collection are outside the check.

## Reproduce the full workflow

[Full 42-step Quarto study](reports/full-study.qmd) · [Synthetic input generator](scripts/example_inputs.R) · [Field sampling script](scripts/sample_provo_housing.R) · [Earlier directory import](scripts/import_housing.R)

Install the R packages readxl, writexl, knitr, ggplot2, dplyr, readr and ragg. From this repository run:

    quarto render reports/full-study.qmd --to html

The report generates a fictional workbook and CSV under demo/, runs both sampling stages, cleans and scores answers, validates counts and writes tables and figures to demo/results. The generator uses the published rating frequencies and affordability cross-tabulation. Matching these counts checks the code, not the raw observations. All property-level findings in demo mode are artificial. The synthetic data cannot recover other relationships between answers.

To inspect the earlier fieldwork tool, run `Rscript scripts/sample_provo_housing.R frame practice demo/frame.xlsx` after rendering. The staged fieldwork plan differs from the two stages used in the report. The historical import script expects the original local directory CSVs.

For authorized original-data work only, set HOUSING_PRIVATE_DIR to the private project root with the two input paths in step 3. Use a private working copy and keep all generated files private. The historical survey export and directory are excluded. The public summary analysis below needs neither file.

## Project overview

**68.9% of students who answered the overall question were satisfied or very satisfied with their housing.** Location earned the most favorable ratings. Maintenance response earned the fewest, though it also had the most students who gave no rating.

![Location led at 83.0% positive, followed by living space at 69.9%. Maintenance response was lowest at 51.7%.](figures/housing.png)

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
source("scripts/analysis.R")
source("scripts/sampling.R")
```

[analysis.R](scripts/analysis.R) checks the totals, prints the results and rebuilds the figure. It uses base R with optional ragg for rendering. [sampling.R](scripts/sampling.R) illustrates the two random stages with synthetic building counts and the original seeds. It does not reconstruct field visits.

[ratings.csv](data/ratings.csv) contains one row per question. Columns score1 through score5 count responses from least to most favorable. The unrated column combines missing answers and nonrating choices. The positive share divides scores 4 and 5 combined by the sum of scores 1 through 5. Each student can contribute to several rows. See the [data dictionary](data/README.md) for definitions, collection and limitations.

[report.qmd](reports/report.qmd) renders an HTML summary with Quarto and knitr.

[prepare.R](scripts/prepare.R) documents the optional aggregation step for researchers with authorized access to the private scored export. It reads a path from the HOUSING_SCORED_CSV environment variable and writes a comparison copy to refresh/ratings.csv without overwriting the frozen public data. No individual responses, addresses, property names or timestamps are included.

## Credits

Original STAT 234 research by Brendan Peery, Whitney Tippets and Taran Stout at Brigham Young University. This portfolio adaptation uses the team's aggregate results and includes AI-assisted R refactoring, visualization and documentation.
