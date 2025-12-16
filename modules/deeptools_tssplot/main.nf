#!/usr/bin/env nextflow

process TSSPLOT {
    label 'process_high'
    container "ghcr.io/bf528/deeptools:latest"
    publishDir "${params.outdir}/tssenrichment", mode:'copy'

    input:
    tuple val(name), path(matrix)
    
    output:
    path("*.txt")
    path("*.pdf")

    script:
    """ 
    plotProfile \
        -m ${matrix} \
        -out ${name}_TSS_Profile.pdf \
        --outFileNameData ${name}_TSS_data.txt \
        --perGroup
    """

    stub:
    """

    """
}