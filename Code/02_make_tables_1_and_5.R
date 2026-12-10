# Table 1 in its published layout and Table 5 (appliance wattages), as printed.
# The original code wrote Table 1 in a raw stargazer layout, which was rounded
# and given a "Grid electrification: Yes" row by hand for the paper; no script
# wrote Table 5. Reads `vill_summary` from Code/01_make_tables_and_figures.R and
# `apps` from Code/lib/load_survey_data.R (run_all.R runs 01 first).
# Writes Manuscript/Tables/table1_village_summary.tex and table5_appliance_wattages.tex.

suppressMessages({library(dplyr); library(tidyr); library(here)})
if (!exists("vill_summary") || !exists("apps")) source(here("Code", "01_make_tables_and_figures.R"))

# Table 1: villages by electrification group -----------------------------------
fmt <- function(x, d) ifelse(is.na(x) | is.nan(x), "-", formatC(round(x, d), format = "f", digits = d))
row_digits <- c("Households" = 0, "Share of BPL households" = 2, "Marketplaces" = 2,
                "Grid supply hours" = 1, "All hamlets electrified" = 2,
                "Grid Connection Cost" = 0, "Minigrid Connection Cost" = 0)
grp <- c("Grid (Franchise)", "Grid (Public)", "Grid (Public) + Minigrid")
vs <- as.data.frame(vill_summary)
rownames(vs) <- vs$Variable
t1_row <- function(v) paste0(v, " & ", paste(sapply(grp, function(g) fmt(vs[v, g], row_digits[[v]])),
                                             collapse = " & "), " \\\\ ")
t1 <- c(
  "\\begin{tabular}{@{\\extracolsep{5pt}} lrrr} ",
  "\\hline \\hline  ",
  paste0("Villages Sampled  & ", paste(grp, collapse = " & "), " \\\\ "),
  "\\hline ",
  paste0("& ", paste(vs["Villages Sampled", grp], collapse = " & "), " \\\\ "),
  "\\hline \\hline ",
  paste0("Group Means & ", paste(grp, collapse = " & "), " \\\\ "),
  "\\hline  ",
  # Every sampled village is grid electrified (all three groups are grid groups).
  "Grid electrification: Yes & 1 & 1 & 1\\\\",
  sapply(names(row_digits), t1_row),
  "\\hline ",
  "\\end{tabular} "
)
writeLines(t1, here("Manuscript", "Tables", "table1_village_summary.tex"))

# Table 5: per-unit appliance wattage among MSEs that own the appliance -------
t5_apps <- tibble::tribble(
  ~app,         ~Service,        ~Appliance,
  "bulb",       "Light",         "Bulb",
  "CFL",        "Light",         "CFL bulb",
  "LED",        "Light",         "Led",
  "tubelight",  "Light",         "Tubelight",
  "ceilingfan", "Fans",          "Ceiling fan",
  "tablefan",   "Fans",          "Table fan",
  "cooler",     "Fans",          "Cooler",
  "tv",         "ICT",           "TV",
  "computer",   "ICT",           "Computer",
  "printer",    "ICT",           "Printer",
  "sewingmc",   "Mechanical",    "Sewing Machine",
  "weighingmc", "Mechanical",    "Weighing Machine",
  "fridge",     "Refrigeration", "Fridge"
)
watts <- apps %>%
  select(enterprise_id, matches("^(num|watt)_")) %>%
  pivot_longer(-enterprise_id, names_to = c(".value", "app"), names_sep = "_") %>%
  filter(num > 0, !is.na(watt)) %>%
  group_by(app) %>%
  summarise(mean = round(mean(watt)), min = round(min(watt)), max = round(max(watt)), .groups = "drop")
t5 <- t5_apps %>% left_join(watts, by = "app")
writeLines(c(
  "\\begin{tabular}{@{\\extracolsep{5pt}} llrrr} ",
  "\\\\[-1.8ex]\\hline ",
  "\\hline \\\\[-1.8ex] ",
  "Service & Appliance & Mean Wattage & Minimum Wattage & Maximum Wattage \\\\ ",
  "\\hline \\\\[-1.8ex] ",
  sprintf("%s & %s & %d & %d & %d \\\\ ", t5$Service, t5$Appliance, t5$mean, t5$min, t5$max),
  "\\hline \\\\[-1.8ex] ",
  "\\end{tabular} "
), here("Manuscript", "Tables", "table5_appliance_wattages.tex"))
