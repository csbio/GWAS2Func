#!/bin/bash -l
#SBATCH --time=02:00:00
#SBATCH --ntasks=1
#SBATCH --mem=200g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-r-test

Rscript flex-eval/convert_standard.R dataset1/snp2gene.csv FLEX-data/dataset1_GO_standard.rda
