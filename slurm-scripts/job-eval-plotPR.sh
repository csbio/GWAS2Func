#!/bin/bash -l
#SBATCH --time=00:30:00
#SBATCH --ntasks=1
#SBATCH --mem=100g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-r-test


Rscript flex-eval/plot_PR.R dataset1:dataset1/PR-func_network0.Rdata dataset1/flex-PR
