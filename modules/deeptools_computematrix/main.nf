#!/usr/bin/env nextflow

process COMPUTEMATRIX {
    label 'process_high'
    container "ghcr.io/bf528/deeptools:latest"
    publishDir "${params.outdir}/profileplots", mode:'copy'

    input:
    path(bw_list)
    path(gain_loss_list)
    val(name)

    output:
    tuple val(name), path("*_matrix.gz")

    script:
    """ 
    computeMatrix reference-point \
    --referencePoint center \
    --beforeRegionStartLength 1500 \
    --afterRegionStartLength 1500 -S ${bw_list.join(' ')} -R ${gain_loss_list.join(' ')} -o ${name}_matrix.gz \
    --samplesLabel "WT-1" "WT-2" "KO-1" "KO-2"
    """

    stub:
    """
    """
}