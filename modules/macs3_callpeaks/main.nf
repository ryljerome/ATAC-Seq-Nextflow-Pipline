#!/usr/bin/env nextflow

process CALLPEAKS {
    label 'process_high'
    container 'ghcr.io/bf528/macs3:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(sample_id), path(filtered_bam), path(bai)

    output:
    path('macs_peaks/*')

    script:
    """
    macs3 callpeak -f BAM -t ${filtered_bam} -n ${sample_id} -g mm --nomodel --extsize 147 --keep-dup auto -q 0.01 --outdir macs_peaks
    """

    stub:
    """

    """
}