#!/usr/bin/env nextflow

// modules here
include {FASTQC} from './modules/fastqc'
include {BOWTIE2_BUILD} from './modules/bowtie2_build'
include {TRIM} from './modules/trimmomatic'
include {BOWTIE2_ALIGN} from './modules/bowtie2_align'
include {SAMTOOLS_IDX} from './modules/samtools_idx'
include {SAMTOOLS_SORT} from './modules/samtools_sort'
include {MT_FILTER} from './modules/mt_filter'
include {BEDTOOLS_INTERSECT} from './modules/bedtools_intersect'
include {SAMTOOLS_SORT_INDEX} from './modules/samtools_sort_index'
include {SAMTOOLS_FLAGSTAT} from './modules/samtools_flagstat'
include {MULTIQC} from './modules/multiqc'
include {BAMCOVERAGE} from './modules/deeptools_bamcoverage'
include {CALLPEAKS} from './modules/macs3_callpeaks'
include {FIND_MOTIFS_GENOME} from './modules/homer_findmotifsgenome'
include {COMPUTEMATRIX} from './modules/deeptools_computematrix'
include {COMPUTEMATRIX as COMPUTEMATRIX2} from './modules/deeptools_computematrix'
include {TSSENRICHMENT} from './modules/deeptools_tssenrichmentmatrix'
include {HEATMAP} from './modules/deeptools_heatmap'
include {HEATMAP as HEATMAP2} from './modules/deeptools_heatmap'
include {TSSPLOT} from './modules/deeptools_tssplot'

workflow {

    // Download the data from the publication
    //bash script in bin

    Channel.fromPath(params.metadata) 
    | splitCsv( header: true)
    | map { row -> tuple(row.cond, row.file) }
    | set { read_ch }

    // ==== Sequence quality control on the raw reads 
    FASTQC(read_ch)

    // ==== Adapter trimming (if necessary) and quality filtering
    TRIM(read_ch)

    // ==== Alignment to the reference genome (GRCm38(mm10)) using ATACseq specific parameters
    BOWTIE2_BUILD(params.genome)
    BOWTIE2_ALIGN(TRIM.out.fastq, BOWTIE2_BUILD.out)  // alignment was performed to the GRCm38(mm10), using the “—very-sensitive” parameter

    // // sort and filter the BAM files & ==== Remove any alignments aligning to mitochondrial DNA 
    SAMTOOLS_SORT(BOWTIE2_ALIGN.out)
    SAMTOOLS_IDX(SAMTOOLS_SORT.out)

    MT_FILTER(SAMTOOLS_IDX.out)  // filter out MT DNA here, then do samtools sort and index again

    SAMTOOLS_FLAGSTAT(MT_FILTER.out) // qc on filtered data

    // combine qc
    multiqc_ch = FASTQC.out.zip
    .map { sample, file -> file }   
    .mix(SAMTOOLS_FLAGSTAT.out)
    .mix(TRIM.out.log)           
    .collect()

    MULTIQC(multiqc_ch)

    BEDTOOLS_INTERSECT(MT_FILTER.out, params.blacklist)  // filter out blacklist regions
    SAMTOOLS_SORT_INDEX(BEDTOOLS_INTERSECT.out)  // sort and index


    //7.OPTIONAL Split your dataset into the nucleosome-free (NFR) and nucleosome-bound (NBR) fractions. If you choose to do this, please justify why and make it clear which fraction you are working with for each subsequent analysis.
    
    // ==== Peak calling

    CALLPEAKS(SAMTOOLS_SORT_INDEX.out)


    // bigwig for genome tracks for visualiztion
    // make bigwigs with deeptools bamcoverage
    BAMCOVERAGE(SAMTOOLS_SORT_INDEX.out)

    // Differential chromatin accessibility analysis
        // using diffbind in R

    // Annotation of differentially accessible peaks
        // also in R

    // Motif finding of differentially accessible peaks
    Channel.of(file("/projectnb/bf528/students/ryleighj/final-project-template-ryljerome/all_dc1_diff_peaks.bed"), 
                file("/projectnb/bf528/students/ryleighj/final-project-template-ryljerome/all_dc2_diff_peaks.bed"))
    | map { file -> 
            def name = file.baseName
            tuple(name, file)}
    | set { diff_peaks_ch }     // channel for motif finding

    BAMCOVERAGE.out
    | map { name, file ->
            [name, file] }
    | branch { name, file ->
            cDC1: name.contains("cDC1")
            cDC2: name.contains("cDC2")
            }
    | set { bw_ch }   // channel for heatmap plotting

    ///////
    def get_sort_key = { file ->
        def filename = file.name
        def parts = filename.split('_')
        def genotype_rank = parts[2] == 'WT' ? 0 : 1 
        def replicate_num_string = parts[3].substring(0, 1)
        return [genotype_rank, replicate_num_string]
    }
    //////

    cDC1_bw_list = bw_ch.cDC1.map { name, file -> file }.collect().map { list ->            
                                    list.sort { get_sort_key(it) }}

    cDC2_bw_list = bw_ch.cDC2.map { name, file -> file }.collect().map { list ->              
                                    list.sort { get_sort_key(it) }}

    FIND_MOTIFS_GENOME(diff_peaks_ch, params.genome)
    
    // Reproduce figures 6a-6f (it’s only three distinct figures from two conditions)
    // compute matrices

    gain_loss_dc1 = Channel.of([file("/projectnb/bf528/students/ryleighj/final-project-template-ryljerome/gain_dc1_diff_peaks.bed"), 
                file("/projectnb/bf528/students/ryleighj/final-project-template-ryljerome/lost_dc1_diff_peaks.bed")])

    gain_loss_dc2 = Channel.of([file("/projectnb/bf528/students/ryleighj/final-project-template-ryljerome/gain_dc2_diff_peaks.bed"), 
                file("/projectnb/bf528/students/ryleighj/final-project-template-ryljerome/lost_dc2_diff_peaks.bed")])

    COMPUTEMATRIX(cDC1_bw_list, gain_loss_dc1, 'cDC1')
    COMPUTEMATRIX2(cDC2_bw_list, gain_loss_dc2, 'cDC2')

    // plotprofile twice, once for line graph and then again but specify heatmap
    HEATMAP(COMPUTEMATRIX.out)
    HEATMAP2(COMPUTEMATRIX2.out)

    TSSENRICHMENT(BAMCOVERAGE.out, params.anno)
    TSSPLOT(TSSENRICHMENT.out)



}
