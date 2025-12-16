#!/usr/bin/env nextflow

process TSSENRICHMENT {
    label 'process_high'
    container "ghcr.io/bf528/deeptools:latest"
    publishDir "${params.outdir}/tssenrichment", mode:'copy'

    input:
    tuple val(sample_id), path(bw)
    path(annotations)

    output:
    tuple val(sample_id), path("*_tss_enrichment_matrix.gz")

    script:

    """ 
    computeMatrix reference-point \
    -S ${bw} \
    -R ${annotations} \
    -o ${sample_id}_tss_enrichment_matrix.gz \
    """

    stub:
    """
    """
}