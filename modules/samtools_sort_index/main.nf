#!/usr/bin/env nextflow

process SAMTOOLS_SORT_INDEX {
    label 'process_low'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(name), path(bam)

    output:
    tuple val(name), path('*_blacklist_filtered.sorted.bam'), path("*.bai"), emit: sorted
    

    script:
    """
    samtools sort ${bam} -o ${name}_blacklist_filtered.sorted.bam

    samtools index ${name}_blacklist_filtered.sorted.bam
    """

    stub:
    """
    touch ${sample_id}.stub.sorted.bam
    """
}