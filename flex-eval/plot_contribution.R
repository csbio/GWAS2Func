require(devtools)
load_all('FLEX_R')

# Usage: Rscript plot_contribution.R input_file output_file
# input_file = Processed contribution data (.Rdata file)
# output_file = output file name without extension (a pdf will be saved)
args <- commandArgs(trailingOnly = TRUE)
input_file = args[1]
output_file = args[2]

# load processed data
load(input_file)
output.stepwise.contribution <- output.stepwise.contribution[!duplicated(output.stepwise.contribution$Name), ]

# plot
PlotContributionStructure(plot.data = output.stepwise.contribution, cutoff.all = precision_cutoffs, 
	min.pairs = 10, fig.title = 'Contriubtion Structure Plot GO standard',
        min.precision.cutoff = min(precision_cutoffs),save.figure = TRUE, outfile.name = output_file,
        outfile.type = 'pdf',save.data=FALSE)
