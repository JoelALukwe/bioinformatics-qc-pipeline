#!/usr/bin/env nextflow
/*
Simple Nextflow skeleton for QC and reporting.
Usage:
  nextflow run workflows/main.nf --reads "data/*_R1.fastq.gz" --outdir results
*/
params.reads = "$baseDir/data/*_R1.fastq.gz"
params.outdir = params.outdir ?: "$baseDir/results"

process fastqc {
    tag { sample_id }
    input:
    path read from Channel.fromPath(params.reads)
    output:
    path "${read.baseName}_fastqc.zip" into fastqc_reports
    script:
    """
    fastqc ${read} -o .
    """
}

process multiqc {
    input:
    path reports from fastqc_reports.collect()
    output:
    path "multiqc_report.html" into multiqc_report
    script:
    """
    multiqc . -o .
    """
}

workflow {
    Channel.fromPath(params.reads).set { all_reads }
    fastqc(all_reads)
    multiqc()
}
