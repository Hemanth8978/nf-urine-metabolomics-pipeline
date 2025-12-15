nextflow.enable.dsl=2

process run_mummichog {
    label "run_mummichog"
    tag "${mummichog_input}"

    input:
        path(mummichog_input)
        path(script_file)

   
    output:
        path "*mummichog_results*/**"

    script:
    """
    python3 ${script_file} ${mummichog_input}
    """
}

workflow run_mummichog_workflow {

    take:
        tsv_ch     // input from Step 1

    main:
       

        script_ch=Channel.fromPath("${projectDir}/bin/mummichog.py")
        out_ch = run_mummichog(tsv_ch,script_ch)

    emit:
        out_ch
}

