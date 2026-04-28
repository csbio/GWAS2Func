#!/bin/bash -l
#SBATCH --time=00:30:00
#SBATCH --ntasks=1
#SBATCH --mem=50g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-r

## full labels provided
#Rscript BIONIC-proc/predict_SNP_probs.R dataset1/bionic-emb-full_features.tsv FLEX-data/matrix-dataset1_GO_standard.rda

## masked labels; evaluation mode
echo $SLURM_ARRAY_TASK_ID
n_id=$SLURM_ARRAY_TASK_ID
i=$(( n_id  / 5 + 1 ))
r=$(( n_id % 5 + 1 ))
Rscript BIONIC-proc/predict_SNP_probs.R dataset1/bionic-embs${i}_features.tsv \
	FLEX-data/matrix-dataset1_GO_standard.rda test:dataset1/masked-labels-testVector-${i}.Rdata $r:5
