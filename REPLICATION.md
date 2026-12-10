# Replication notes

Pelz, S., Aklin, M. and Urpelainen, J. (2021). Electrification and productive use among micro- and small-enterprises in rural North India. *Energy Policy* 156, 112401. https://doi.org/10.1016/j.enpol.2021.112401

The repository has been audited and updated since publication. The following minor changes were identified.

Replication data and code are on Harvard Dataverse at https://doi.org/10.7910/DVN/YAGQ6P. The article does not cite this deposit.

The archive was rerun and compared with the published article and its journal supplement. Every regression coefficient, standard error, observation count and R² in Tables 6 to 8 and Supplementary Tables A1 to A3 was compared with the published values, as were the figures and the descriptive tables. The code prints −0.013 where Table 7 prints −0.012; the underlying value is −0.0125.

## Changes to results

**1. Abstract, Section 1, Section 4.2 and Section 5: 75% of grid-connected MSEs consume less than about 37 kWh per month, not less than 30 kWh.**

The paper states that 75% of grid-connected MSEs consume less than 30 kWh per month, which the abstract gives as less than 1 kWh per day. In the data:
- the 75th percentile among the 1,307 grid-connected MSEs is 36.8 kWh per month, or 1.2 kWh per day;
- 68% consume less than 30 kWh;
- among MSEs on the grid alone, without an off-grid backup (876 firms), the 75th percentile is 33.9 kWh.

Section 4.2 describes the same group as "consuming on average just over 30 kWh per month". The mean is 42.9 kWh (Table 4(b)) and the median 20.7 kWh. While the threshold quoted is lower than the data give, the conclusion that grid-connected MSEs consume little electricity holds.

**2. Section 4.1: 15.5% of villages (31 of 200) report more than 20 hours of grid supply per day, where the text gives "less than 5%".**

This uses the average of winter and summer supply hours, which is the measure used throughout the paper. Summer hours alone give 5.0%. The sentence supports the argument that MSEs broadly need backup supply, so that argument rests on a smaller share than stated.

## Text and labels

**3. Section 1 and Section 4.2: among off-grid MSEs, 16% use appliances beyond lighting and fans, where the text gives 18%.**

Of the 407 off-grid MSEs in Fig. 4, 64 (15.7%) use other appliances. Fig. 4 itself prints 16%. The 42% for grid-connected MSEs is as published.

**4. Supplementary Fig. A2: the confidence intervals use standard errors clustered by state, while the caption states district.**

The caption says standard errors are clustered at district level. The plotted intervals use the default clustering of the fixed-effects package, which clusters by the first fixed effect, state. That gives only 4 clusters. The point estimates are unaffected.

| Bin | Estimate | Standard error, by state (published) | Standard error, by district |
| --- | --- | --- | --- |
| 0 to 3 h | −1.93 | 0.548 | 0.665 |

With district clustering, the 0 to 3 hour bin is still significant (95% interval −3.23 to −0.63), and all other bins still include zero. `Code/03_make_updated_outputs.R` writes both versions: `Manuscript/Figures/figA2_binned_supply_hours_as_published.png` and `figA2_binned_supply_hours_updated.png`.

**5. Supplementary Fig. A1 omits the state fixed effect of the model its caption names.**

The published panels are the residual and Q-Q plots of an OLS of log(kWh + 1) on village grid hours alone, on the 1,307 grid-connected firms; the caption names Table 8 Model (1), which also includes a state fixed effect. `Code/03_make_updated_outputs.R` regenerates the published panels (`Manuscript/Figures/figA1_residuals_as_published.png`) and the same plots for Model (1) with its fixed effect (`figA1_residuals_updated.png`).

**6. Table 3(b): the percentages are rounded to the nearest even number.**

The table code rounds to steps of 2 points. The shares of the 2,004 MSEs, rounded to 1 point, are:

| Source | Published | Rounded to 1 point |
| --- | --- | --- |
| Grid | 66% | 65% |
| Minigrid | 8% | 9% |
| SolarHomeSystem | 12% | 12% |
| Generator | 6% | 5% |
| SolarLantern | 4% | 4% |
| Battery | 16% | 17% |
| None | 12% | 13% |

The published "None" value of 12% differs from the 13% in Table 3(a), which is computed from the same firms. `Code/01_make_tables_and_figures.R` writes the published version, `Manuscript/Tables/table3b_sources_used_as_published.tex`, and `Code/03_make_updated_outputs.R` the updated one, `table3b_sources_used_updated.tex`.

**7. Abstract, Section 3.1 and Section 5:** 697 of 2,004 MSEs (34.8%) have no grid connection, which rounds to 35%; the text gives 34%.

**8. Table 4(a):** the mean of "MSE grid connected" is 0.65 (1,307 of 2,004); the table gives 0.66. The code gives 0.65; the published 0.66 does not come from the code.

**9. Section 5:** 43% of MSEs use an off-grid source (868 of 2,004); the text gives 44%. Table 4 prints 0.43.

**10. Section 4.2:** Figs. 4 and 5 are based on 1,714 MSEs; the text gives 1,744. The figure of 1,744 counts every MSE with an electricity source. The figures also leave out 30 MSEs whose appliances use no electricity. The 1,653 MSEs in Fig. 5 are a subset of the 1,714.

**11. Section 3.1:** connection costs reported by MSEs range up to 60,000 INR, where the text gives "just over 10,000 INR". Thirteen firms report more than 10,000 INR, and six villages have an average above 10,000 INR (highest 30,350). The averages of 1,600 to 1,900 INR are as published.

**12. Section 3.1:** average grid supply across the three village groups ranges from 13.6 to 19.4 hours (Table 1), slightly below the stated "14 to 19 h".

## Notes on method

- **Share of BPL households above 1.** The share of below-poverty-line households (BPL households divided by total households) is above 1 in 14 of the 200 villages, up to 1.65 (Table 4). This variable is a control in every regression. Values above 1 point to an inconsistency in the village survey responses.
- **Fig. 1, connection-cost panel.** The horizontal axis is cut at 10,000 INR, which leaves six villages with higher average costs off the axis.
- **Fig. 3.** The panels labelled "(%)" plot proportions between 0 and 1.
- **Tables 1 and 5.** Table 1 was rounded and given an extra row by hand after it was generated; its values match the code. No script produces Table 5 (appliance wattages). Its values were recomputed from the data and match.

## Changes made to run the archive

These restore the published code or fix the software environment. No analysis logic was changed.

- `Code/lib/load_survey_data.R` is the version deposited on Harvard Dataverse as `R/load_data.R` (doi:10.7910/DVN/YAGQ6P). The local copy had been edited in September 2021, after the deposit, and no longer loaded the data. The local copy is not part of this archive.
- `Code/01_make_tables_and_figures.R` no longer reads `R/custom_functions.R` (line 24 of the deposited script `R/analysis_revision.R`), and `Code/lib/load_survey_data.R` no longer joins `Data/Spatial/timetocity.rds` (lines 287 to 288 of the deposited script). Neither file is in the Dataverse deposit, so the deposited code stopped at these lines. The functions were never called, and the travel-time variable entered no model. Neither file is part of this archive: `timetocity.rds` holds district boundaries from GADM, whose terms do not allow redistribution without permission. With a fixed random seed, every table and figure is byte-identical with and without these lines. Without a seed, the label positions in Fig. 5 vary slightly between runs, because the label placement is random.
- Package versions are pinned in `renv.lock`:
  - readr 1.4.0, because current readr cannot read the village file; it needs a build flag on current compilers (see `renv/build/`);
  - ggrepel 0.8.2, because newer versions drop most bar labels in Fig. 5.
- `run_all.R` clears the output folders before each run. The regression-table code appends to existing files, so a second run would otherwise duplicate every table.
- `Code/01_make_tables_and_figures.R` loads its packages with `library()` instead of `pacman::p_load()`, which installed the latest CRAN version of any missing package mid-run. The packages `psych`, `arm` and `scales`, which the code uses without loading, are in `renv.lock`.
- `Code/lib/load_survey_data.R` reads the de-identified files in `Data/raw/` (next section).

## Data

`Data/raw/enterprise_survey_deidentified.csv` and `village_survey_deidentified.csv` are copies of the two survey files without interviewer and supervisor names and IDs, village, block, hamlet and market names, and free-text answers; the village code is replaced by a pseudonymous code. `Code/checks/deidentify_survey_files.py` builds them from the deposited files. Every table and figure is identical when the code runs on these files, and the code in this archive reads them. The original files are on Harvard Dataverse (doi:10.7910/DVN/YAGQ6P) and are not part of this repository.
