require(devtools)
load_all('FLEX_R')

# Usage: Rscript GO_perf_eval.R input_file standard_file snp2gene_file cpu_cors [output_file]
# input_file = Processed PR data (.Rdata file)
# standard_file = Standard file created by FLEX for this dataset
# snp2gene_file = snp to gene mapping csv file for this GWAS dataset
# cpu_cores = number of cores for parallel computation of GO term AUPRCs
# optional: output_file (without extension), an Excel file and a .Rdata file is generated, 
##	set to "perf-{input_file}.xlsx" and "perf-{input_file}.Rdata" and if not provided
args <- commandArgs(trailingOnly = TRUE)
input_file = args[1]
standard_file = args[2]
snp2gene_file = args[3]
n_cores = as.integer(args[4])

if (length(args) == 5){
	output_file = args[5]
} else {
	tmp = strsplit(input_file,'/')
	tmp[[1]][length(tmp[[1]])] <- paste0('perf-',tmp[[1]][length(tmp[[1]])])
	output_file <- paste(tmp[[1]],collapse='/')
	output_file <- strsplit(output_file,".Rdata")[[1]]
}



# load standard
data('data_GO_BP', package = 'FLEX')
data.ca <- MakeCoAnnotationFromSNPSymbols(data_standard = data_GO_BP, overlap_length = 1, 
	snp_to_gene=snp2gene_file, file_location = standard_file)

# load data file
load(input_file)

# evaluate performance for all GO terms(AUPRC)
entity.matrix <- as.data.frame(pd_z, stringsAsFactors = FALSE)
data.AUPRC <- GetAreaUnderPRCurveForEntities_snps(summary.standard = data_GO_BP, data.standard = data.ca, 
	entity.matrix = entity.matrix,snp2gene=snp2gene_file,st='GO',ncores=n_cores)

# Compute Normalized AUPRC
data.AUPRC$AUPRC.Norm <- data.AUPRC$diff.AUPRC / (1 + data.AUPRC$diff.AUPRC - data.AUPRC$AUPRC)

# save results to Rdata
save(data.AUPRC , file = paste0(output_file,'.Rdata'))

# save results to Excel
##
library(openxlsx)
excel_data = list()
excel_data <- c(excel_data,list("Sheet 1"=data.AUPRC))
write.xlsx(excel_data, file = paste0(output_file,'.xlsx'))
