# Screening IRR: Fleiss' kappa for title/abstract screening

R scripts that measure inter-rater reliability (IRR) for the title/abstract screening stage of a systematic literature review. Several reviewers independently label the same random sample of papers as include (1) or exclude (0). The scripts calculate Fleiss' kappa, a bootstrap confidence interval and Krippendorff's alpha. They also run an exploratory analysis of agreement between pairs and subsets of reviewers.

## Method

- **Design:** six reviewers independently screen the same 100 randomly selected papers from title and abstract only. Each paper is labelled include or exclude.
- **Statistic:** Fleiss' kappa (Fleiss, 1971), using `irr::kappam.fleiss`. It works with any number of raters and corrects for chance agreement. Cohen's kappa only works with two raters.
- **Interpretation:** Cicchetti (1994): < 0.40 poor, 0.40–0.59 fair, 0.60–0.74 good, ≥ 0.75 excellent.
- **Decision rule:** κ ≥ 0.75 is required before full screening starts.
- **Missing ratings:** Fleiss' kappa needs complete cases, so a paper missing any rating is left out and listed. As a sensitivity check, Krippendorff's alpha (nominal) is calculated on all papers, because it allows missing ratings.
- **Uncertainty:** a 95% percentile bootstrap CI, resampling papers (seed 2026).

## Files

| File | Purpose |
|---|---|
| `fleiss_kappa.R` | Main analysis: Fleiss' kappa for all reviewers, bootstrap CI, Cicchetti label, threshold check, Krippendorff's alpha. Writes `irr_disagreements.csv`. |
| `fleiss_kappa_subsets.R` | Exploratory analysis: Fleiss' kappa for every combination of 2 to *k* reviewers and Cohen's kappa for every pair. Writes `irr_subsets.csv` and `irr_pairwise.csv`. |

## Input format

An `.xlsx` workbook with a sheet named `IRR` containing:

- `record_id`: a unique paper ID
- `title`: the paper title (used only in the disagreement output)
- one column per reviewer named `asreview_label (<Reviewer>)`, holding `1` = include, `0` = exclude, or blank if not rated

This matches the labels exported from [ASReview](https://asreview.nl). A workbook that follows this layout will work with any number of reviewers.

## Usage

You need R ≥ 4.1. On the first run, the scripts install `readxl` and `irr` from CRAN if they are missing.

```bash
Rscript fleiss_kappa.R path/to/IRR_Test.xlsx
Rscript fleiss_kappa_subsets.R path/to/IRR_Test.xlsx
```

If you leave out the path, the scripts look for `IRR_Test.xlsx` in the current directory. In RStudio, set the working directory to the repository folder and click **Source**.

The subset script runs 1,000 bootstrap resamples for each reviewer combination, which takes about a minute for six reviewers.

## Output

- Console: missing ratings and inclusion rate for each reviewer, Fleiss' kappa with z and p, 95% CI, interpretation, threshold decision, Krippendorff's alpha.
- `irr_disagreements.csv`: papers where at least one reviewer disagreed, for a consensus meeting.
- `irr_subsets.csv` / `irr_pairwise.csv`: agreement for each reviewer subset and each pair.

## Caveat on the subset analysis

`fleiss_kappa_subsets.R` is only for diagnosis, for example to find reviewers who read the inclusion criteria differently. Choosing the best-agreeing reviewers after seeing the data inflates kappa and is not a valid IRR result. Report the result for the full, pre-specified set of reviewers. If agreement is too low, refine the criteria and repeat the test on a new sample of papers.

## Data

The screening data are not included in this repository because they contain reviewer identities. To reproduce the analysis, provide a workbook in the format described above.

## Software

Tested with R 4.6, `irr` 0.85 and `readxl` 1.6.0.

## References

- Cicchetti, D. V. (1994). Guidelines, criteria, and rules of thumb for evaluating normed and standardized assessment instruments in psychology. *Psychological Assessment, 6*(4), 284–290. https://doi.org/10.1037/1040-3590.6.4.284
- Fleiss, J. L. (1971). Measuring nominal scale agreement among many raters. *Psychological Bulletin, 76*(5), 378–382. https://doi.org/10.1037/h0031619
- Gamer, M., Lemon, J., Fellows, I., & Singh, P. (2019). *irr: Various coefficients of interrater reliability and agreement* (R package version 0.84.1). https://CRAN.R-project.org/package=irr
- Krippendorff, K. (2004). *Content analysis: An introduction to its methodology* (2nd ed.). Sage.
