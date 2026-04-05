#!/bin/bash -l
#SBATCH --time=04:00:00
#SBATCH --ntasks=10
#SBATCH --mem=200g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-test

echo $SLURM_ARRAY_TASK_ID
#plink --help
dmArray=("RR" "DD" "RD")

n_id=$SLURM_ARRAY_TASK_ID
i=$(( n_id  / 30 ))
r=$(( n_id % 30 ))
rid=$(( r  / 10 ))
n=$(( r % 10 ))

dm=${dmArray[$rid]}


python bridge_fast.py --projectDir=data --job=ComputeInteraction --model=$dm --nWorker=10 --i=$i --node=$n
