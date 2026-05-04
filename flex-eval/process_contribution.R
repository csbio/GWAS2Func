require(devtools)
load_all('FLEX_R')

# Usage: Rscript process_contribution.R input_file [min_precision_cutoff] [output_file]
# input_file = Processed PR data (.Rdata file)
# optional: min_precision_cutoff: minimum precision level to be considered for contribution analysis
##    with format --min-cutoff=x, default = 0.1
# optional: output_file, if not provided will be cont-{input_file}
args <- commandArgs(trailingOnly = TRUE)
input_file = args[1]
num_args = length(args)
min_cutoff = 0.1

# construct default output_file
tmp = strsplit(input_file,'/')
tmp[[1]][length(tmp[[1]])] <- paste0('cont-',tmp[[1]][length(tmp[[1]])])
output_file <- paste(tmp[[1]],collapse='/')

if (num_args > 1){
	for (i in 2:num_args){
		tmp_arg = args[i]
		if (grepl( "--min-cutoff=", tmp_arg, fixed = TRUE)){
			tmp = strsplit(tmp_arg,'--min-cutoff=')
			min_cutoff = as.numeric(tmp[[1]][2])
		} else {
			output_file = tmp_arg
		}
	}
}

# load standard
data('data_GO_BP', package = 'FLEX')

# load data file
load(input_file)

# Process data
tmp <- GenerateDataForPerfCurve(value.predicted = pd_z$predicted, value.true = pd_z$true, 
		x.axis = 'TP', y.axis = 'precision')
precision_cutoffs <- c(tmp$y[length(tmp$y)], seq(min_cutoff, max(tmp$y), length = 8))
# Avoid drop in precision_cutoffs
neg_dif <- which(precision_cutoffs-precision_cutoffs[1]<0)
if (length(neg_dif) > 0 ){
	precision_cutoffs <- precision_cutoffs[-neg_dif]
}
precision_cutoffs <- round(precision_cutoffs, 3)
precision_cutoffs <- unique(precision_cutoffs)

Pairs.in.data <- data.frame(true = pd_z$true, predicted = pd_z$predicted,
		ID = pd_z$ID, stringsAsFactors = FALSE)

output.stepwise.contribution <- GetStepwiseContributionOfEntities(Pairs.in.data = Pairs.in.data,
		cutoff.all = precision_cutoffs, summary.standard = data_GO_BP)

save(precision_cutoffs,output.stepwise.contribution,file=output_file)
