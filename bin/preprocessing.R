



# #!/usr/bin/env Rscript

# ###############################################################################
# # LC–MS PREPROCESSING PIPELINE (STEP 3 → STEP 8)
# # Generates MZmine-style output for downstream analysis (Mummichog, MetaboAnalyst)
# ###############################################################################

# library(xcms)
# library(MSnbase)
# library(CAMERA)

# # ---------------------------------------------------------------------------
# # Read command-line arguments
# # ---------------------------------------------------------------------------
# args <- commandArgs(trailingOnly = TRUE)

# if (length(args) < 2) {
#     stop("Usage: preprocessing.R <mzml_file_or_directory> <output_csv>")
# }

# input_path  <- args[1]
# output_file <- args[2]

# ###############################################################################
# # STEP 3: IMPORT LC–MS DATA
# ###############################################################################

# cat("STEP 3: Importing LC–MS data...\n")

# if (dir.exists(input_path)) {
#     mzml_files <- list.files(
#         input_path,
#         pattern = "\\.mzML$|\\.mzml$",
#         full.names = TRUE
#     )
#     cat("Detected directory. Found", length(mzml_files), "mzML files.\n")
# } else if (file.exists(input_path)) {
#     mzml_files <- c(input_path)
#     cat("Detected single mzML file.\n")
# } else {
#     stop("ERROR: Invalid input path:", input_path)
# }

# if (length(mzml_files) == 0)
#     stop("No mzML files found.")

# raw_data <- readMSData(mzml_files, mode = "onDisk")
# cat("Loaded", length(mzml_files), "file(s).\n")

# ###############################################################################
# # STEP 4: BPC VISUALIZATION (Optional — QC only)
# ###############################################################################
# # (Disabled for automation)

# ###############################################################################
# # STEP 5: CENTWAVE PEAK DETECTION  (mass detetion and chromotogram building in mzmine tool)
# ###############################################################################

# cat("STEP 5: Running CentWave peak detection...\n")

# cwp <- CentWaveParam(
#     ppm = 5,
#     peakwidth = c(5, 30),
#     snthresh = 10,
#     mzdiff = -0.001,
#     prefilter = c(3, 10000)
# )

# xdata <- findChromPeaks(raw_data, param = cwp)
# cat("Peak detection completed.\n")

# ###############################################################################
# # STEP 6: RETENTION TIME ALIGNMENT + PEAK GROUPING + GAP FILLING
# ###############################################################################

# # ---------- RT ALIGNMENT ----------
# if (length(mzml_files) > 1) {
#     cat("Aligning retention time (Obiwarp)...\n")
#     xdata <- adjustRtime(xdata, param = ObiwarpParam(binSize = 0.6))
# } else {
#     cat("Skipping RT alignment (single sample).\n")
# }

# # ---------- GROUPING ----------
# cat("Grouping peaks across samples...\n")

# if (length(mzml_files) > 1) {
#     pgp <- PeakDensityParam(
#         sampleGroups = rep(1, length(mzml_files)),
#         minFraction = 0.5,
#         bw = 5,
#         binSize = 0.01
#     )
# } else {
#     pgp <- PeakDensityParam(
#         sampleGroups = 1,
#         minFraction = 1,
#         bw = 5,
#         binSize = 0.01
#     )
# }

# xdata <- groupChromPeaks(xdata, param = pgp)

# # ---------- GAP FILLING ----------
# cat("Performing gap filling...\n")
# xdata <- fillChromPeaks(xdata)

# ###############################################################################
# # STEP 7: CAMERA ANNOTATION
# ###############################################################################

# if (length(mzml_files) > 1) {
#     cat("Running CAMERA annotation...\n")
#     xs <- as(xdata, "xcmsSet")
#     an <- annotate(xs)
#     isotope_vec <- unlist(an@isotopes$annotation)
#     adduct_vec  <- unlist(an@adduct$annotation)
# } else {
#     cat("Skipping CAMERA (single sample).\n")
#     isotope_vec <- NULL
#     adduct_vec  <- NULL
# }

# ###############################################################################
# # STEP 8: EXPORT RESULTS — MZmine-Style Output
# ###############################################################################

# cat("Preparing MZmine-style feature table...\n")

# # Feature definitions (mz/rt ranges)
# feat_def  <- featureDefinitions(xdata)

# # Integrated intensity ("area")
# feat_area <- featureValues(xdata, value = "into")

# # Peak height
# feat_height <- featureValues(xdata, value = "maxo")

# # Fix list columns
# feat_def_fixed <- as.data.frame(lapply(feat_def, function(col) {
#     if (is.list(col)) sapply(col, function(x) paste(x, collapse = ","))
#     else col
# }))

# # ------------------ Build output table -----------------------
# feature_table <- feat_def_fixed

# # -------- Add MZmine-like essential fields --------
# feature_table$mz  <- feature_table$mzmed
# feature_table$rt  <- feature_table$rtmed

# # intensity_range:min and max
# feature_table$intensity_range_min <- apply(feat_area, 1, min, na.rm = TRUE)
# feature_table$intensity_range_max <- apply(feat_area, 1, max, na.rm = TRUE)

# # peak area (sum of intensities)
# feature_table$area <- rowSums(feat_area, na.rm = TRUE)

# # peak height (max intensity)
# feature_table$height <- apply(feat_height, 1, max, na.rm = TRUE)

# # rt range
# feature_table$rt_range_min <- feature_table$rtmin
# feature_table$rt_range_max <- feature_table$rtmax

# # mz range
# feature_table$mz_range_min <- feature_table$mzmin
# feature_table$mz_range_max <- feature_table$mzmax

# # CAMERA annotations
# feature_table$isotope <- NA
# feature_table$adduct  <- NA

# if (!is.null(isotope_vec))
#     feature_table$isotope[seq_along(isotope_vec)] <- isotope_vec

# if (!is.null(adduct_vec))
#     feature_table$adduct[seq_along(adduct_vec)] <- adduct_vec

# # Save final CSV
# write.csv(feature_table, output_file, row.names = FALSE)

# cat("Preprocessing completed.\n")
# cat("Saved output to:", output_file, "\n")



#!/usr/bin/env Rscript

###############################################################################
# LC–MS PREPROCESSING R SCRIPT FOR NEXTFLOW
# Usage:
#   Rscript preprocessing.R <input_mzML> <output_all> <output_simple>
###############################################################################

library(xcms)
library(MSnbase)
library(CAMERA)

# ---------------------------------------------------------------------------
# Read command-line arguments
# ---------------------------------------------------------------------------
args <- commandArgs(trailingOnly = TRUE)

if (length(args) < 3) {
    stop("Usage: preprocessing.R <mzml_file> <output_all.csv> <output_simple.csv>")
}

input_mzml  <- args[1]
output_full <- args[2]
output_simple <- args[3]

###############################################################################
# STEP 1: IMPORT LC–MS DATA
###############################################################################

cat("STEP 3: Importing LC–MS data...\n")

if (!file.exists(input_mzml)) {
    stop("ERROR: Input mzML file not found: ", input_mzml)
}

raw_data <- readMSData(input_mzml, mode = "onDisk")
cat("Loaded file:", input_mzml, "\n")

###############################################################################
# STEP 2: CENTWAVE PEAK DETECTION
###############################################################################

cat("STEP 5: Running CentWave peak detection...\n")

cwp <- CentWaveParam(
    ppm = 5,
    peakwidth = c(5, 30),
    snthresh = 10,
    mzdiff = -0.001,
    prefilter = c(3, 10000)
)

xdata <- findChromPeaks(raw_data, param = cwp)
cat("Peak detection completed.\n")

###############################################################################
# STEP 3: RT ALIGNMENT + GROUPING + GAP FILLING
###############################################################################

cat("STEP 6: Processing alignment + grouping + gap filling...\n")

# RT alignment (skipped because single file)
cat("Skipping RT alignment (single file expected by Nextflow).\n")

# Peak grouping (single sample settings)
pgp <- PeakDensityParam(
    sampleGroups = 1,
    minFraction = 1,
    bw = 5,
    binSize = 0.01
)
xdata <- groupChromPeaks(xdata, param = pgp)

# Gap filling
xdata <- fillChromPeaks(xdata)

###############################################################################
# STEP 4: CAMERA ANNOTATION (SKIPPED FOR SINGLE SAMPLE)
###############################################################################

cat("Skipping CAMERA (single sample).\n")
isotope_vec <- NULL
adduct_vec <- NULL

###############################################################################
# STEP 5: BUILD FEATURE TABLE
###############################################################################

cat("Preparing MZmine-style feature table...\n")

feat_def    <- featureDefinitions(xdata)
feat_area   <- featureValues(xdata, value = "into")
feat_height <- featureValues(xdata, value = "maxo")

# Fix list columns
feat_def_fixed <- as.data.frame(lapply(feat_def, function(col) {
    if (is.list(col)) sapply(col, function(x) paste(x, collapse = ","))
    else col
}))

# Build table
feature_table <- feat_def_fixed

# Essential fields
feature_table$mz <- feature_table$mzmed
feature_table$rt <- feature_table$rtmed

# intensity range
# feature_table$intensity_range_min <- apply(feat_area, 1, min, na.rm = TRUE)
feature_table$`intensity_range:min` <- apply(feat_area, 1, min, na.rm = TRUE)
feature_table$`intensity_range:max` <- apply(feat_area, 1, max, na.rm = TRUE)

# area and height
feature_table$area   <- rowSums(feat_area, na.rm = TRUE)
feature_table$height <- apply(feat_height, 1, max, na.rm = TRUE)

# ranges
feature_table$rt_range_min <- feature_table$rtmin
feature_table$rt_range_max <- feature_table$rtmax
feature_table$mz_range_min <- feature_table$mzmin
feature_table$mz_range_max <- feature_table$mzmax

###############################################################################
# SAVE FULL OUTPUT (all columns)
###############################################################################

write.csv(feature_table, output_full, row.names = FALSE)
cat("Saved full feature table →", output_full, "\n")

###############################################################################
# SAVE SIMPLE OUTPUT (minimal columns)
###############################################################################

# simple_table <- feature_table[, c("rt", "mz", "intensity_range_min")]
simple_table <- feature_table[, c("rt", "mz", "intensity_range:min")]

write.csv(simple_table, output_simple, row.names = FALSE)
cat("Saved simplified output →", output_simple, "\n")

cat("Processing finished successfully.\n")
