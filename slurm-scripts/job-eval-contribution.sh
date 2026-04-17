#!/bin/bash -l
#SBATCH --time=01:00:00
#SBATCH --ntasks=1
#SBATCH --mem=200g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-r-test


Rscript flex-eval/process_contribution.R dataset1/PR-func_network0.Rdata
Rscript flex-eval/plot_contribution.R dataset1/cont-PR-func_network0.Rdata dataset1/flex-contribution
