#!/bin/bash

module load sratoolkit
module load pigz

cd full_files  # run from home dir

for acc in $(cat /projectnb/bf528/students/ryleighj/final-project-template-ryljerome/refs/SRR_Acc_List.txt); do
    prefetch $acc
    fasterq-dump $acc
    pigz -p 8 ${acc}.fastq  # compress after downloading
done

