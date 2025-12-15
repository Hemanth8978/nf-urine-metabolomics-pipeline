# Output Description

All outputs are stored inside the directory specified by:


---

## 1. Preprocessing
**Folder:** `results/preprocessing/`

This stage includes mzML feature extraction, noise reduction, and normalization.  
Typical output files:

- `features.tsv` — extracted peak/feature table  
- `normalized_intensities.tsv` — normalized intensities for each feature  
- `qc_metrics.json` — QC summary (optional depending on your script)  

---

## 2. Analysis Input
**Folder:** `results/analysis_input/`

Files prepared for downstream statistical and pathway workflows.

Files include:

- `analysis_ready.tsv` — formatted table ready for mummichog  
- `metadata_processed.tsv` — sample metadata if applicable  

---

## 3. Mummichog Input
**Folder:** `results/mummichog_input/`

Files generated specifically for mummichog pathway analysis.

- `mummichog_features.tsv` — feature list with m/z, rt, stats  
- `mummichog_metadata.tsv` — optional metadata file  

---

## 4. Mummichog Results
**Folder:** `results/run_mummichog/`

Final pathway enrichment results produced by `mummichog.py`.

Typical files:

- `pathway_enrichment.tsv` — full enrichment results  
- `significant_pathways.tsv` — filtered list of significant pathways  
- `mummichog_summary.json` — optional summary output  
- Additional plots depending on script  

---

# Additional Files

## Pipeline Information  
**Folder:** `pipeline_info/`

Generated automatically by Nextflow:

- `execution_trace.txt`
- `timeline.html`
- `report.html`
- `dag.png`

These help with debugging and reproducibility.

---

# Summary

| Stage | Output Folder | Key Outputs |
|-------|---------------|-------------|
| Preprocessing | `results/preprocessing/` | Features, intensities, QC |
| Analysis Input | `results/analysis_input/` | analysis_ready, metadata |
| Mummichog Input | `results/mummichog_input/` | feature list, metadata |
| Mummichog Results | `results/run_mummichog/` | enriched pathways |

