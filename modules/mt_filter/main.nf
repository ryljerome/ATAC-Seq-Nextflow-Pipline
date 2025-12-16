#!/usr/bin/env nextflow

process MT_FILTER {
    label 'process_single'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir "${params.outdir}/filtered_bam", mode: 'copy'

    input:
    tuple val(sample_id), path(bam), path(bai)

    output:
    tuple val(sample_id), path("${sample_id}.filtered.sorted.bam"), path("*.bai"), emit: filtered_bam

    script:

    """
    samtools view -h ${bam} | \
    awk -v mito_chr="chrM" '(\$3 != mito_chr || \$1 ~ /^@/)' | \
    samtools view -b -o ${sample_id}.filtered.bam -

    samtools sort ${sample_id}.filtered.bam -o ${sample_id}.filtered.sorted.bam

    samtools index ${sample_id}.filtered.sorted.bam
    """

    stub:
    """
    """
}