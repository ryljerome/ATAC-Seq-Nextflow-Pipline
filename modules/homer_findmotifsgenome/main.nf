#!/usr/bin/env nextflow

process FIND_MOTIFS_GENOME {
    label 'process_high'
    container "ghcr.io/bf528/homer_samtools:latest"
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(name), path(filteredpeaks)
    path(genome)

    output:
    path("motifs_${name}/*")

    script:
    """
    mkdir motifs
    findMotifsGenome.pl ${filteredpeaks} ${genome} motifs_${name} -size 200
    """

    stub:
    """
    mkdir motifs
    """
}

