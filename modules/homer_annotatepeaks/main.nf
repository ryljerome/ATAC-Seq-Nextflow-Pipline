#!/usr/bin/env nextflow

process ANNOTATE {
    label 'process_medium'
    container "ghcr.io/bf528/homer_samtools:latest"
    publishDir "${params.outdir}/peaks", mode: 'copy'

    input:
    tuple path(dc1_filtered_peaks), path(dc2_filtered_peaks)
    path(genome)
    path(gtf)

    output:
    path("*_annotated_peaks.txt")


    script:
    """
    annotatePeaks.pl ${dc1_filtered_peaks} ${genome} -gtf ${gtf} -cpu ${task.cpus} > dc1_annotated_peaks.txt
    annotatePeaks.pl ${dc2_filtered_peaks} ${genome} -gtf ${gtf} -cpu ${task.cpus} > dc2_annotated_peaks.txt
    """

    stub:
    """
    touch annotated_peaks.txt
    """
}



