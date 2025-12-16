#!/usr/bin/env nextflow

process HEATMAP {
    label 'process_high'
    container "ghcr.io/bf528/deeptools:latest"
    publishDir "${params.outdir}/heatmaps", mode:'copy'

    input:
    tuple val(name), path(matrix)
    
    output:
    path("*_heatmap.pdf")

    script:
    """ 
    plotHeatmap \
    -m ${matrix} \
    -out ${name}_heatmap.pdf \
    --regionsLabel "Gain" "Loss" \
    --colorMap "Purples" \
    --zMax 40 \
    --refPointLabel "peak center" \
    --whatToShow 'plot, heatmap and colorbar'
    """

    stub:
    """

    """
}