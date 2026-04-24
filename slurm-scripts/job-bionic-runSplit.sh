#!/bin/bash -l
#SBATCH --time=01:00:00
#SBATCH --ntasks=1
#SBATCH --gres=gpu:a100:4
#SBATCH --mem=80g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate bionic-env
module load cuda 
module load cuda-sdk


filename="bionic-configs/bionic-config${SLURM_ARRAY_TASK_ID}.json"
bionic $filename
