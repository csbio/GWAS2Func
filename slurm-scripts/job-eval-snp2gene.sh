#!/bin/bash -l
#SBATCH --time=00:30:00
#SBATCH --ntasks=1
#SBATCH --mem=50g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-test
source setup.sh

python r-convert/snp2gene.py data/intermediate/snpgenemapping_50kb.pkl data2/snp2gene.csv
