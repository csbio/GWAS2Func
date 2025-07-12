require(devtools)
load_all('FLEX_R')

data('data_GO_BP', package = 'FLEX')

# Usage: Rscript convert_standard.R snp2gene_file output_standard_file
args <- commandArgs(trailingOnly = TRUE)
snp2gene_file = args[1]
file_name = args[2]

data.ca <- MakeCoAnnotationFromSNPSymbols(data_standard = data_GO_BP, overlap_length = 1, snp_to_gene=snp2gene_file, file_location = file_name)
