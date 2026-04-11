#!/bin/bash -l
#SBATCH --time=00:30:00
#SBATCH --ntasks=10
#SBATCH --mem=200g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-test
source setup.sh

echo $SLURM_ARRAY_TASK_ID

python similarity-scripts/cosine_similarity.py data/ssM_mhygessi_combined_R$SLURM_ARRAY_TASK_ID.pkl data/cosine_sim$SLURM_ARRAY_TASK_ID.pkl
