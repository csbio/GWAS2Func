#!/bin/bash -l
#SBATCH --time=00:30:00
#SBATCH --ntasks=1
#SBATCH --mem=100g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-r-test

echo $SLURM_ARRAY_TASK_ID


Rscript flex-eval/process_PR.R dataset1/func_network$SLURM_ARRAY_TASK_ID.txt FLEX-data/dataset1_GO_standard.rda
