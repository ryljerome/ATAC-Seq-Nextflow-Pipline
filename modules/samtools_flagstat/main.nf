#!/usr/bin/env nextflow

process SAMTOOLS_FLAGSTAT {
    label 'process_low'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(name), path(bam), path(bai)

    output:
    path('*.txt')

    script:
    """
    samtools flagstat ${bam} -@ ${task.cpus} > ${name}_flagstat.txt
    """

    stub:
    """
    touch ${name}_flagstat.txt
    """
}