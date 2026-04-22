#!/bin/bash -l
#SBATCH --time=06:00:00
#SBATCH --ntasks=1
#SBATCH --mem=200g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-r


Rscript flex-eval/GO_perf_eval.R dataset1/PR-func_network0.Rdata FLEX-data/dataset1_GO_standard.rda dataset1/snp2gene.csv 8
