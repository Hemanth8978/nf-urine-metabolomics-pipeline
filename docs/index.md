# nf-urine-metabolomics-pipeline

This pipeline performs preprocessing, feature extraction, and pathway analysis for urine metabolomics experiments.  
It follows nf-core structural standards and uses modular Nextflow processes.

## Features

- Accepts `.mzML` metabolomics raw data
- Performs preprocessing using R-based workflows
- Generates input for mummichog analysis
- Runs mummichog pathway enrichment
- Supports Docker and Conda profiles
- Includes test dataset under `tests/test_data/`
