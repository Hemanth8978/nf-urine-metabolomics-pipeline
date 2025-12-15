nextflow.enable.dsl = 2

// Defaults – overridden by CLI (--input / --outdir)
params.input  = params.input  ?: 'assets/example_samplesheet.csv'
params.outdir = params.outdir ?: 'results'

include { preprocessing_workflow } from './modules/preprocessing.nf'
include { mummichog_input_workflow } from './modules/prepare_mummichog_input.nf'
include { run_mummichog_workflow } from './modules/mummichog.nf'
include { analysis_input_workflow } from './modules/prepare_analysis_input.nf'
// include { enrichment_analysis_workflow } from './modules/enrichment_analysis.nf'


workflow {


    // mzml_ch = Channel.fromPath("${params.data_dir}/raw/*.mzML")
    mzml_ch = Channel.fromPath(params.input)

    

    (proce_1, proce_2) = preprocessing_workflow(mzml_ch)

    

    mummichog_input_ch = mummichog_input_workflow(proce_2)

    mummichog_out_ch = run_mummichog_workflow(mummichog_input_ch)

    empirical_compounds_ch = mummichog_out_ch.map { files ->
    files.find { it.name == "ListOfEmpiricalCompounds.tsv" }
    }

    // empirical_compounds_ch.view()

    analysis_input_ch = analysis_input_workflow(empirical_compounds_ch)




}