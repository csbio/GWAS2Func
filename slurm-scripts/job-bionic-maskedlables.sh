#!/bin/bash -l
#SBATCH --time=00:15:00
#SBATCH --ntasks=1
#SBATCH --mem=50g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-r

Rscript BIONIC-proc/generate_labels.R FLEX-data/dataset1_GO_standard.rda dataset1/snp2gene.csv dataset1/masked-labels.json 5
