#!/bin/bash -l
#SBATCH --time=00:30:00
#SBATCH --ntasks=1
#SBATCH --mem=50g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-r

Rscript BIONIC-proc/network_edgelist.R dataset1/func_network0.txt dataset1/snprsids.csv
