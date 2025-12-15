nextflow.enable.dsl=2

process analysis_input{

    label 'analysis_input'
    tag "${compound_file}"
    
    input:
       path(compound_file)
       path(script_file)

    output:
        path "final_compound_names_YM_neg.txt"

    script: 
    """
        python3 ${script_file} ${compound_file} final_compound_names_YM_neg.txt
    """

}

workflow analysis_input_workflow{

    take:
        compund_ch

    main:
        
        script_ch = Channel.fromPath("${projectDir}/bin/prepare_analysis_input.py")
        out_ch = analysis_input(compund_ch,script_ch)
    emit:
        out_ch
}