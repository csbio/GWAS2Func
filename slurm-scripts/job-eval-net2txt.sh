#!/bin/bash -l
#SBATCH --time=00:30:00
#SBATCH --ntasks=1
#SBATCH --mem=100g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-test
source setup.sh

echo $SLURM_ARRAY_TASK_ID

python r-convert/network2txt.py data2/func_network$SLURM_ARRAY_TASK_ID.pkl data2/snprsids.csv data2/func_network$SLURM_ARRAY_TASK_ID.txt
