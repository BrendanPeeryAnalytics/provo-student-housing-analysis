# Public housing data dictionary

`ratings.csv` contains eight aggregate question rows from the original STAT 234 study. It is not respondent-level data. Counts are preserved exactly.

| Variable | Type and unit | Definition |
|---|---|---|
| item | character, question label | Survey dimension (overall satisfaction, location, living space, affordability, amenities, safety, physical condition or maintenance). |
| score1 | integer, respondents | Least favorable rating. |
| score2 | integer, respondents | Second-lowest rating. |
| score3 | integer, respondents | Neutral or middle rating. |
| score4 | integer, respondents | Favorable rating. |
| score5 | integer, respondents | Most favorable rating. |
| unrated | integer, respondents | Missing or nonrating response for that item (including not applicable). |

Each row counts all 136 current students. Positive share = 100 × (score4 + score5) / sum(score1 through score5); unrated is excluded from the denominator. For overall satisfaction, 135 valid ratings and 93 positives give 68.9%. Maintenance has 120 valid ratings.

Source: original survey by Brendan Peery, Whitney Tippets and Taran Stout at BYU; 144 total responses, 136 current students. The team randomly sampled 20 properties and up to two buildings per property, then recruited available residents door-to-door. Incomplete coverage, willingness to respond and lack of a recorded response rate limit generalization. These are unweighted respondent summaries, not representative estimates of every Provo student. See the [full study](../reports/full-study.qmd) for methods and original sources.

The public study uses fictional property, building and respondent examples constrained by the published counts and affordability table. Synthetic rows are not observed survey records; property-level findings and other relationships cannot be inferred from them. Private exports, names, addresses and identifiers are deliberately excluded.
