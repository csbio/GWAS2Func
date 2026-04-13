#!/bin/bash -l
#SBATCH --time=02:00:00
#SBATCH --ntasks=1
#SBATCH --mem=200g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-test
source setup.sh

python bridge_fast.py --projectDir=data --job=DataProcess --plinkFile=gwas_data_final --geneAnnotation=glist-hg38 --genesets=c2.cp.v7.1
