


nextflow.enable.dsl=2
process preprocessing {

    label 'preprocessing'
    tag "${mzml_file}"

    input:
        
        path mzml_file
        path script_file

    output:
       tuple path("processed_with_all_columns.csv"), path("processed_with_extracted_columns.csv")

    script:
    """
    Rscript ${script_file} ${mzml_file} processed_with_all_columns.csv processed_with_extracted_columns.csv
    """
}



workflow preprocessing_workflow {

    take:
        mzml_ch

    main:
        

        script_ch = Channel.fromPath("${projectDir}/bin/preprocessing.R")

        out_ch = preprocessing(mzml_ch,script_ch)
        processed_1 = out_ch.map { it[0] }
        processed_2 = out_ch.map { it[1] }

    emit:
        processed_1
        processed_2
}

