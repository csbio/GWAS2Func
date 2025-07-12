require(devtools)
load_all('FLEX_R')

data('data_GO_BP', package = 'FLEX')

# Usage: Rscript extract_GO_rsids.R standard_file output_rsids_file
args <- commandArgs(trailingOnly = TRUE)
input_file = args[1]
output_file = args[2]


# load standard
snp2gene_file = "dummy"
data.ca <- MakeCoAnnotationFromSNPSymbols(data_standard = data_GO_BP, overlap_length = 1, snp_to_gene=snp2gene_file, file_location = input_file)

# find unique snps that are in at least one GO term
annotated_df <- subset(data.ca, is_annotated == 1)
unique_gene1 <- unique(annotated_df$gene1)
unique_gene2 <- unique(annotated_df$gene2)
unique_genes <- union(unique_gene1, unique_gene2)
unique_genes <- c("Var1",unique_genes)
write(unique_genes,file=output_file)
