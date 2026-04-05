#!/bin/bash -l
#SBATCH --time=01:00:00
#SBATCH --ntasks=10
#SBATCH --mem=200g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-test

echo $SLURM_ARRAY_TASK_ID


python bridge_fast.py --projectDir=data --job=ComputeInteraction --model=combined --nWorker=10 --i=$SLURM_ARRAY_TASK_ID
