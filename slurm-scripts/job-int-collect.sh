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
dmArray=("RR" "DD" "RD")

n_id=$SLURM_ARRAY_TASK_ID
i=$(( n_id  / 3 ))
r=$(( n_id % 3 ))

dm=${dmArray[$r]}

echo $i
echo $dm

python bridge_fast.py --projectDir=data --job=CollectNodes --model=$dm --i=$i
