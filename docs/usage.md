# Usage

This pipeline processes urine metabolomics `.mzML` files and performs preprocessing,
feature extraction, analysis input preparation, and mummichog pathway enrichment.

---

## 🔧 Basic Command (Docker)

```bash
nextflow run YOUR_GITHUB/nf-urine-metabolomics-pipeline \
    -profile docker \
    --input "path/to/*.mzML" \
    --outdir results
