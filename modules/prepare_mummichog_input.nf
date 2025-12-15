

nextflow.enable.dsl=2
process mummichog_input {
    label 'mummichog_input'
    tag "${csv_file}"
    input:
        path(csv_file)
        path(script_file)

    output:
        path("metabolite_identification.tsv")

    script:
    """
    python3 ${script_file} ${csv_file} metabolite_identification.tsv
    """
}

workflow mummichog_input_workflow{
    take:
        preprocessed_ch
    main:
       

        script_ch=Channel.fromPath("${projectDir}/bin/prepare_mummichog_input.py")

        out_ch=mummichog_input(preprocessed_ch,script_ch)
    emit:
        out_ch


}