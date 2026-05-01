#!/bin/bash -l
#SBATCH --time=00:30:00
#SBATCH --ntasks=1
#SBATCH --mem=50g
#SBATCH --tmp=10g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=user@email
cd /path/to/project

source activate pro-sim-r


Rscript BIONIC-proc/GO_perf_eval.R --template dataset1/bionic-embs{test-id}_features-probs-{job-id}.Rdata \
	jobs:1-5 tests:1-5 --output dataset1/bionic-GO-perf \
	--matrix-standard FLEX-data/matrix-dataset1_GO_standard.rda -e --perm 100
