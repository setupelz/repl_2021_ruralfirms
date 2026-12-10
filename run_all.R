# Entry point: regenerates every table and figure in Manuscript/Tables and
# Manuscript/Figures from the de-identified survey files in Data/raw.
# Usage, from the archive root: Rscript run_all.R
# Run time is about 20 seconds.

# fixest::etable(file = ...) appends to an existing file, so start from empty
# output folders.
for (f in c(list.files("Manuscript/Tables", "\\.tex$", full.names = TRUE),
            list.files("Manuscript/Figures", "\\.png$", full.names = TRUE))) file.remove(f)
dir.create("Data/processed/unused", showWarnings = FALSE, recursive = TRUE)
cat("R:", R.version.string, "\n")

# 1. Main analysis (Tables 1-4, 6-8, A1-A3; Figs. 1-5).
# The script draws SI Figs. A1 and A2 on screen without saving them; they go to
# Data/processed/rplots_device.pdf. Saved versions are written in step 3.
pdf("Data/processed/rplots_device.pdf", width = 8, height = 6)
# ggrepel places the Fig. 5 bar labels at random; the seed makes the PNG
# reproducible byte for byte.
set.seed(1)
source("Code/01_make_tables_and_figures.R", echo = FALSE)
dev.off()

# 2. Table 1 in its published layout and Table 5 (appliance wattages).
source("Code/02_make_tables_1_and_5.R", echo = FALSE)

# 3. Updated versions of Table 3(b) and SI Figs. A1, A2, next to the
# as-published versions (see REPLICATION.md).
source("Code/03_make_updated_outputs.R", echo = FALSE)

pk <- c("fixest", "dplyr", "tidyr", "readr", "ggplot2", "stargazer", "arm", "psych",
        "sf", "patchwork", "ggrepel", "scales", "here")
print(sapply(pk, function(p) as.character(packageVersion(p))))
