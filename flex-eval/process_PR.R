require(devtools)
load_all('FLEX_R')

# Usage: Rscript process_PR.R input_file standard_file [output_file]
# input_file = functional network .txt file
# optional: output_file, set to "PR-{input_file}.Rdata" if not provided
args <- commandArgs(trailingOnly = TRUE)
input_file = args[1]
standard_file = args[2]

if (length(args) == 3){
	output_file = args[3]
} else {
	tmp = strsplit(input_file,'/')
	tmp[[1]][length(tmp[[1]])] <- gsub('.txt','.Rdata',tmp[[1]][length(tmp[[1]])])
	tmp[[1]][length(tmp[[1]])] <- paste0('PR-',tmp[[1]][length(tmp[[1]])])
	output_file <- paste(tmp[[1]],collapse='/')
}



# load standard
data('data_GO_BP', package = 'FLEX')
snp2gene_file = "x"
data.ca <- MakeCoAnnotationFromSNPSymbols(data_standard = data_GO_BP, overlap_length = 1, 
	snp_to_gene=snp2gene_file, file_location = standard_file)

# load functional network
data.interaction <- GetInteractionData(input_file)

# process data
pd_z <- CalculatePredictionAndTrueOnLibraryProfiles (data.ca, data.interaction)

# save results
save(pd_z , file = output_file)
