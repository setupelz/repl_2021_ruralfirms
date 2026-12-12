# Electrification and productive use among micro- and small-enterprises in rural North India

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25122629.svg)](https://doi.org/10.5281/zenodo.25122629)

Archived on Zenodo: https://doi.org/10.5281/zenodo.25122629 (all versions).

Replication archive for Pelz, S., Aklin, M. and Urpelainen, J. (2021). Electrification and productive use among micro- and small-enterprises in rural North India. *Energy Policy* 156, 112401. https://doi.org/10.1016/j.enpol.2021.112401

Replication data and code deposit: Harvard Dataverse, https://doi.org/10.7910/DVN/YAGQ6P (CC0 1.0). How to cite: `CITATION.cff`. Replication notes: `REPLICATION.md`.

## Data access

- **Ships with this repository:** de-identified copies of the enterprise and village survey files and the two questionnaires, in `Data/raw/`.
- **Downloaded:** nothing. The original (version 1) survey files, which also hold interviewer and supervisor names, place names below district and free-text answers, and the two codebooks, which print modal values of those columns, are on Harvard Dataverse. `python3 -I Code/checks/deidentify_survey_files.py --download --check` downloads them to `Data/raw/dataverse_v1/` (not tracked), checks their md5, rebuilds the de-identified files and confirms that the rebuild is byte-identical to the shipped files.
- **On request:** nothing.

## Requirements

- R 4.2 (tested with R 4.2.3 on macOS, aarch64).
- Packages pinned in `renv.lock` (renv 1.0.7). Restore them from the archive root:

  ```
  R_MAKEVARS_USER="$PWD/renv/build/Makevars.readr140" Rscript -e 'renv::restore()'
  ```

  readr 1.4.0 is pinned because current readr cannot read the village file; it needs the build flag above on current compilers. ggrepel 0.8.2 is pinned because newer versions drop most bar labels in Fig. 5. The path to the build flag must be absolute, because packages are compiled in a temporary folder. A restore into an empty project library takes about 1 minute with a warm renv cache (macOS, R 4.2.3).

## Run

```
Rscript run_all.R
```

From the archive root; about 20 seconds. It empties `Manuscript/Tables/` and `Manuscript/Figures/`, then runs the three numbered scripts in `Code/` with a fixed seed. On-screen plots go to `Data/processed/rplots_device.pdf`.

## Script to output

All outputs are written by `run_all.R`. Tables are in `Manuscript/Tables/`, figures in `Manuscript/Figures/`. Where an output differs from the published version, both are kept, with the suffixes `_as_published` and `_updated` (see `REPLICATION.md`).

| Script | Output | Paper |
| --- | --- | --- |
| `Code/02_make_tables_1_and_5.R` | `table1_village_summary.tex` | Table 1 as printed (rounding and the "Grid electrification: Yes" row) |
| `Code/01_make_tables_and_figures.R` | `fig1_supply_hours.png` | Fig. 1 |
| `Code/01_make_tables_and_figures.R` | `table2_enterprise_types.tex` | Table 2 |
| `Code/01_make_tables_and_figures.R` | `table3a_source_groups.tex` | Table 3(a) |
| `Code/01_make_tables_and_figures.R` | `table3b_sources_used_as_published.tex` | Table 3(b) as published |
| `Code/03_make_updated_outputs.R` | `table3b_sources_used_updated.tex` | Table 3(b) updated |
| `Code/01_make_tables_and_figures.R` | `table4a_consumption_summary_all.tex` | Table 4(a) |
| `Code/01_make_tables_and_figures.R` | `table4b_consumption_summary_grid_offgrid.tex` | Table 4(b) |
| `Code/02_make_tables_1_and_5.R` | `table5_appliance_wattages.tex` | Table 5 |
| `Code/01_make_tables_and_figures.R` | `table6_reg_grid_use.tex` | Table 6 |
| `Code/01_make_tables_and_figures.R` | `fig2_nongrid_reasons.png` | Fig. 2 |
| `Code/01_make_tables_and_figures.R` | `table7_reg_offgrid_backup.tex` | Table 7 |
| `Code/01_make_tables_and_figures.R` | `fig3_source_firm_comparison.png` | Fig. 3 |
| `Code/01_make_tables_and_figures.R` | `table8_reg_consumption_grid.tex` | Table 8 |
| `Code/01_make_tables_and_figures.R` | `fig4_type_employment_kwh.png` | Fig. 4 |
| `Code/01_make_tables_and_figures.R` | `fig5_category_employment_kwh.png` | Fig. 5 |
| `Code/01_make_tables_and_figures.R` | `tableA1_robustness_reg_grid_use.tex` | SI Table A1 |
| `Code/01_make_tables_and_figures.R` | `tableA2_robustness_reg_offgrid_backup.tex` | SI Table A2 |
| `Code/01_make_tables_and_figures.R` | `tableA3_robustness_reg_consumption_grid.tex` | SI Table A3 |
| `Code/03_make_updated_outputs.R` | `figA1_residuals_as_published.png` | SI Fig. A1 as published: OLS of log kWh on village grid hours, without the state fixed effect |
| `Code/03_make_updated_outputs.R` | `figA1_residuals_updated.png` | SI Fig. A1 updated: Table 8 Model (1), the model the caption names, with its state fixed effect |
| `Code/03_make_updated_outputs.R` | `figA2_binned_supply_hours_as_published.png`, `figA2_binned_supply_hours_updated.png` | SI Fig. A2, standard errors clustered by state (as published) and by district |
| `Code/01_make_tables_and_figures.R` | `Data/processed/rplots_device.pdf` (not tracked) | SI Figs. A1 and A2 as drawn on screen by the original script |

Two outputs are not in the paper and go to `Data/processed/unused/` (not tracked): Table 1 in the original code's stargazer layout with unrounded values (`table1_village_summary_unrounded.tex`, from `Code/01_make_tables_and_figures.R`) and the SI Fig. A1 diagnostics for Table 8 Model (3) (`figA1_residuals_model3.png`, from `Code/03_make_updated_outputs.R`).

## Layout

| Path | Contents |
| --- | --- |
| `run_all.R` | Entry point |
| `Code/01_make_tables_and_figures.R` | Analysis as deposited (`R/analysis_revision.R` on Dataverse), with the changes listed in `REPLICATION.md` |
| `Code/02_make_tables_1_and_5.R` | Table 1 in its published layout and Table 5 |
| `Code/03_make_updated_outputs.R` | Updated versions of the outputs listed in `REPLICATION.md` |
| `Code/lib/load_survey_data.R` | Reads and cleans the two survey files (sourced by scripts 01 and 03) |
| `Code/checks/deidentify_survey_files.py` | Builds the de-identified survey files from the Dataverse files; `--download` fetches them, `--check` compares the rebuild with the shipped files (Python 3, standard library; not run by `run_all.R`) |
| `Data/raw/` | De-identified survey files read by the code, and the questionnaires |
| `Data/processed/` | On-screen plots and, in `unused/`, outputs not in the paper, written by `run_all.R` (not tracked) |
| `Manuscript/Tables/`, `Manuscript/Figures/` | Generated outputs, named by the paper's table and figure numbers |
| `renv.lock`, `renv/`, `.Rprofile` | Pinned R environment; `renv/build/` holds the readr build flag |
| `repl_2021_ruralfirms.Rproj` | Marks the archive root for `here()` |

## Inputs

| File | Source | Version or DOI | Licence | Ships |
| --- | --- | --- | --- | --- |
| `Data/raw/enterprise_survey_deidentified.csv` | Derived from the Dataverse enterprise file (`Ent data CLEAN FULL - with wattage and consumption.csv`) by `Code/checks/deidentify_survey_files.py` | doi:10.7910/DVN/YAGQ6P v1.0 | CC0 1.0 | yes |
| `Data/raw/village_survey_deidentified.csv` | Derived from the Dataverse village file (`Village data CLEAN FULL 18July.csv`) by `Code/checks/deidentify_survey_files.py` | doi:10.7910/DVN/YAGQ6P v1.0 | CC0 1.0 | yes |
| `Data/raw/questionnaires/questionnaire_{enterprise,village}.docx` | Harvard Dataverse (`Final Enterprise Questionnaire English Only 9Mar.docx`, `Final Village Questionnaire English only 9Mar.docx`) | doi:10.7910/DVN/YAGQ6P v1.0 | CC0 1.0 | yes |
| Codebooks (`codebook_*.pdf`) | Harvard Dataverse | doi:10.7910/DVN/YAGQ6P v1.0 | CC0 1.0 | no (print modal values of identifier columns; withdrawn from Dataverse in December 2026) |
| Original enterprise and village survey files | Harvard Dataverse; survey by Smart Power India and ISEP (REDI, doi:10.7910/DVN/1ZNLUY) | doi:10.7910/DVN/YAGQ6P v1.0 | CC0 1.0 | no (identifiable fields; withdrawn from Dataverse in December 2026; version 2.0 holds the de-identified copies) |

## Licence

Code: MIT (`LICENSE`). Data: CC0 1.0, as deposited on Harvard Dataverse.
