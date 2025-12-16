#!/usr/bin/env nextflow

process BEDTOOLS_INTERSECT {
    label 'process_medium'
    container "ghcr.io/bf528/bedtools:latest"
    publishDir "${params.outdir}/filtered_bam", mode: 'copy'

    input:
    tuple val(name), path(bam), path(bai)
    path(blacklist)

    output:
    tuple val(name), path("*_blacklist_filtered.bam")

    script:
    """
    bedtools intersect -v -abam ${bam} -b ${blacklist} > ${name}_blacklist_filtered.bam
    """

    stub:
    """
    """
}