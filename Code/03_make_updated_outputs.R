# Updated versions of the published outputs that have code-level errors
# (REPLICATION.md). Reads Data/raw/ through Code/lib/load_survey_data.R.
# Writes, next to the as-published versions:
#   Manuscript/Tables/table3b_sources_used_updated.tex   Table 3(b), shares rounded to 1% (as published: to the nearest even %)
#   Manuscript/Figures/figA2_binned_supply_hours_{as_published,updated}.png   SI Fig. A2, SEs clustered by state (as published) and by district
#   Manuscript/Figures/figA1_residuals_as_published.png  SI Fig. A1 as published: OLS of log(kWh + 1) on village grid hours alone
#   Manuscript/Figures/figA1_residuals_updated.png       SI Fig. A1 for Table 8 Model (1), the model the caption names, with its state fixed effect
#   Data/processed/unused/figA1_residuals_model3.png    the same plots for Table 8 Model (3), not in the paper
# Run by run_all.R; on its own: Rscript Code/03_make_updated_outputs.R (from the archive root).

suppressMessages({
  library(dplyr); library(tidyr); library(readr); library(stringr)
  library(ggplot2); library(sf); library(stargazer); library(fixest); library(here)
})
source(here("Code", "lib", "load_survey_data.R"))

# Table 3(b) ------------------------------------------------------------------
srcs_table <- function(accuracy) {
  ent_df %>%
    mutate(none = as.numeric((
      select(., q301_grid_use, q335_mgrid_use, q345_dg_use, q317_shs_use, q412_sl_use, q324_battery_use) %>%
        rowSums(na.rm = T)) == 0)) %>%
    summarise(across(c(q301_grid_use, q335_mgrid_use, q345_dg_use, q317_shs_use, q412_sl_use, q324_battery_use, none),
                     list(Mean = ~mean(., na.rm = T), Sum = ~sum(., na.rm = T)))) %>%
    pivot_longer(everything(), names_pattern = "(.+)_(.+)", names_to = c("set", ".value")) %>%
    transmute(
      "Sources used" = case_when(
        grepl(set, pattern = "q301_grid_use") ~ "Grid",
        grepl(set, pattern = "q335_mgrid_use") ~ "Minigrid",
        grepl(set, pattern = "q345_dg_use") ~ "Generator",
        grepl(set, pattern = "q317_shs_use") ~ "SolarHomeSystem",
        grepl(set, pattern = "q412_sl_use") ~ "SolarLantern",
        grepl(set, pattern = "q324_battery_use") ~ "Battery",
        TRUE ~ "None"),
      `Sources used` = factor(`Sources used`, levels = c("Grid", "Minigrid", "SolarHomeSystem", "Generator",
                                                         "SolarLantern", "Battery", "None")),
      "Total firms" = Sum,
      "Proportion" = scales::percent(Mean, accuracy = accuracy)) %>%
    arrange(`Sources used`) %>%
    mutate(`Sources used` = as.character(`Sources used`))
}
# The as-published version (accuracy = 2) is written by Code/01_make_tables_and_figures.R.
stargazer(srcs_table(1), summary = F, rownames = F, float = F, digits = 3,
          out = here("Manuscript", "Tables", "table3b_sources_used_updated.tex"))

# SI Fig. A2: binned supply hours (specification as in analysis_revision.R) -----
num_covars <- c("q215_area", "q210_salaried_employees")
bin_covars <- c("q213_own", "q214_pucca", "elecsrc_ogany")
vill_covars <- c("vill_hh", "vill_markets", "vill_grid_hrs", "vill_grid_all", "vill_bpl")
hrs_bins <- c("hrs_0", "hrs_3", "hrs_6", "hrs_9", "hrs_12", "hrs_18", "hrs_21")

bin_df <- ent_df %>%
  filter(elecsrc_gridany == 1) %>%
  arrange(vill_grid_hrs) %>%
  mutate(vill_grid_hrs_bin = cut(vill_grid_hrs, breaks = seq(0, 24, 3),
                                 include.lowest = TRUE, labels = paste0("hrs_", seq(0, 21, 3))),
         vals = 1) %>%
  pivot_wider(names_from = vill_grid_hrs_bin, values_from = vals, values_fill = list(vals = 0)) %>%
  mutate(across(all_of(c(num_covars, bin_covars, vill_covars, hrs_bins)), ~arm::rescale(.))) %>%
  select(monthly_consumption, q007_state, q009_district,
         all_of(c(hrs_bins, num_covars, bin_covars, vill_covars)), ent_cat)

bin_model <- feols(as.formula(paste0("log(monthly_consumption+1) ~ ",
                                     paste(c(hrs_bins, num_covars, bin_covars, vill_covars), collapse = " + "))),
                   data = bin_df, fixef = c("q007_state", "ent_cat"))

bin_plot <- function(cluster_var, subtitle, file) {
  s <- summary(bin_model, cluster = cluster_var)
  d <- data.frame(bin = factor(hrs_bins, levels = hrs_bins),
                  est = coef(s)[hrs_bins], se = se(s)[hrs_bins])
  ggplot(d, aes(bin, est)) +
    geom_hline(yintercept = 0) +
    geom_errorbar(aes(ymin = est - 1.96 * se, ymax = est + 1.96 * se), width = 0.1) +
    geom_point() +
    labs(x = NULL, y = "Estimate and 95% Conf. Int.",
         title = "Effect on log(monthly_consumption+1)", subtitle = subtitle) +
    theme_bw()
  ggsave(here("Manuscript", "Figures", file), device = "png", width = 8, height = 5)
}
bin_plot(~q007_state, "Standard errors clustered by state (4 clusters), as published",
         "figA2_binned_supply_hours_as_published.png")
bin_plot(~q009_district, "Standard errors clustered by district",
         "figA2_binned_supply_hours_updated.png")

# SI Fig. A1: residual diagnostics -------------------------------------------
gc_df <- ent_df %>%
  filter(elecsrc_gridany == 1) %>%
  mutate(across(all_of(c(num_covars, bin_covars, vill_covars)), ~arm::rescale(.)))
resid_png <- function(model, file, dir = here("Manuscript", "Figures")) {
  png(file.path(dir, file), width = 800, height = 400)
  par(mfrow = c(1, 2)); plot(model, which = 1:2); par(mfrow = c(1, 1))
  dev.off()
}
a1_published <- lm(log(monthly_consumption + 1) ~ vill_grid_hrs, data = gc_df)
png(here("Manuscript", "Figures", "figA1_residuals_as_published.png"), width = 809, height = 551)
par(mfrow = c(1, 2)); plot(a1_published, which = 1:2); par(mfrow = c(1, 1))
dev.off()
cat("SI Fig. A1 as published: fitted", sprintf("%.2f to %.2f", min(fitted(a1_published)), max(fitted(a1_published))),
    "; largest residuals at rows", paste(names(sort(abs(resid(a1_published)), decreasing = TRUE))[1:3], collapse = ", "), "\n")
resid_png(lm(log(monthly_consumption + 1) ~ vill_grid_hrs + q007_state, data = gc_df),
          "figA1_residuals_updated.png")
resid_png(lm(as.formula(paste0("log(monthly_consumption + 1) ~ ",
                               paste(c(num_covars, bin_covars, vill_covars), collapse = " + "),
                               " + q007_state + ent_cat")), data = gc_df),
          "figA1_residuals_model3.png", dir = here("Data", "processed", "unused"))

cat("hrs_0 SE, state-clustered:", round(se(summary(bin_model, cluster = ~q007_state))["hrs_0"], 3),
    " district-clustered:", round(se(summary(bin_model, cluster = ~q009_district))["hrs_0"], 3), "\n")
