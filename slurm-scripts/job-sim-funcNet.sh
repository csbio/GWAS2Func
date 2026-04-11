#!/bin/bash -l
#SBATCH --time=00:30:00
#SBATCH --ntasks=10
#SBATCH --mem=200g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-test
#source setup.sh

python similarity-scripts/z_score.py data/cosine_sim$SLURM_ARRAY_TASK_ID.pkl 20 data/func_network$SLURM_ARRAY_TASK_ID.pkl
