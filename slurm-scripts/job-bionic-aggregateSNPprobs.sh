#!/bin/bash -l
#SBATCH --time=01:00:00
#SBATCH --ntasks=1
#SBATCH --mem=100g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-r

## For all GO labels provided. If not job distribution in the previous step, then only to generate summary of the results
#echo "dataset1/bionic-emb-full_features-probs.Rdata" > list_of_files.txt
#Rscript BIONIC-proc/aggregate_snp_probs.R --list list_of_files.txt \
#	--output dataset1/snp-GO-full-probs \
#	-s FLEX-data/matrix-dataset1_GO_standard.rda -c -e \
#	--s2g dataset1/snp2gene.csv
#rm list_of_files.txt

## For multiple train-test splits + csv file + excel file + snp to gene mapping in summary
Rscript BIONIC-proc/aggregate_snp_probs.R --template \
	dataset1/bionic-embs{test-id}_features-probs-{job-id}.Rdata \
	tests:1-5 jobs:1-5 --output dataset1/snp-GO-probs-eval -c -e \
	-s FLEX-data/matrix-dataset1_GO_standard.rda \
	--s2g dataset1/snp2gene.csv
