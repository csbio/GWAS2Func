
require(devtools)
load_all('FLEX_R')
library(dplyr)
library(jsonlite)



# Usage: Rscript generate_labels.R standard_file snp_to_gene_file output_file [mask_num]
# standard_file = The generated standard for the similarity network by FLEX
# snp_to_gene_file = SNP to gene mapping file
# output_file: output file name (without extension)
# optional: mask_num : If some labels are masked for gene-based CV, then the number of splits 
##        must be provided (default=1 which means no masking)

args <- commandArgs(trailingOnly = TRUE)
file_name = args[1]
snp2gene_file = args[2]
json_file = args[3]

if (length(args) > 3){
        mask_num = as.numeric(args[4])        
} else {
        mask_num = 1
}



ext_found <- grepl(".json", ignore.case=TRUE, json_file)

if (ext_found){
        tmp <- unlist(strsplit(json_file,'\\.'))
        if (mask_num==1){
                json_file <- paste0(paste(tmp[1:length(tmp)-1],collapse='.'),'.json')
        } else {
                json_file_tmp <- paste(tmp[1:length(tmp)-1],collapse='.')
                json_file = NaN
        }
}

# create matrix file name
tmp <- unlist(strsplit(file_name,'/'))
tmp[length(tmp)] <- paste0('matrix-',tmp[length(tmp)])
matrix_file <- paste(tmp,collapse='/')

# load or generate the standard matrix file
if (file.exists(matrix_file)){
        load(matrix_file)
} else {
        data('data_GO_BP', package = 'FLEX')
        data.ca <- MakeCoAnnotationFromSNPSymbols(data_standard = data_GO_BP, 
                overlap_length = 1, snp_to_gene=snp2gene_file, file_location = file_name)
        df <- data.ca[data.ca$is_annotated>0,]
        id_list <- strsplit(as.character(df$ID), ";")
        long_df <- data.frame(gene1 = rep(df$gene1, sapply(id_list, length)),gene2 = rep(df$gene2, sapply(id_list, length)),
                is_annotated = rep(df$is_annotated, sapply(id_list, length)),ID = unlist(id_list))
        gene1_df <- long_df %>% select(ID, gene = gene1)
        gene2_df <- long_df %>% select(ID, gene = gene2)
        long_df_genes <- bind_rows(gene1_df, gene2_df)

        membership_matrix <- with(long_df_genes, table(gene, ID))
        membership_matrix <- as.matrix(membership_matrix)
        membership_matrix[membership_matrix > 1] <- 1
        save(membership_matrix , file = matrix_file)
        print(paste0('generated matrix standard file: ', matrix_file))
}

# load snp to gene file and find gene sizes
sg_table <- read.csv(snp2gene_file)
sg_matrix <- table(sg_table)
sg_matrix <- as.matrix(sg_matrix)
sg_matrix[sg_matrix > 0] <- 1
gene_sizes <- colSums(sg_matrix,1)
indices <- order(gene_sizes)

# partition genes based on number of SNPs
set.seed(654848)
q5s <- vector("list", 20)
for (i in 1:20){
        d <- floor(length(gene_sizes)/20)
        i1 <- (i-1) * d + 1
        if (i==20){
                i2 = length(gene_sizes)
        } else{
                i2 = i1 + d - 1
        }
        q_ids <- indices[i1:i2]
        q5s[[i]] <- sample(x=q_ids, size=length(q_ids))
}

rsids <- rownames(membership_matrix)


for (split_id in 1:mask_num){
        train_matrix <- membership_matrix
        label_matrix <- membership_matrix
        label_matrix[,] <- 1
        for (i in 1:20){
                if (mask_num == 1){ # no need to do this for non-splitting mode
                        break
                }
                q_ids <- q5s[[i]]
                n = length(q_ids)
                d = floor(n/mask_num)
                i1 = (split_id - 1) * d + 1
                if (split_id==mask_num){
                        i2 = n
                } else {
                        i2 = i1 + d - 1
                }
                gene_ids <- unlist(q_ids)
                gene_ids <- gene_ids[i1:i2]
                for (j in 1:length(gene_ids)){
                        g_id <- gene_ids[j]
                        tmp <- sg_matrix[,g_id]
                        tmp_rsid <- names(tmp[tmp>0])
                        snp_ids <- match(tmp_rsid,rsids)
                        train_matrix[snp_ids,] <- 0
                        label_matrix[snp_ids,] <- 0

                }
        }
        in_labels <- rowSums(label_matrix)
        in_labels[in_labels>0] <- 1
        test_vector = 1 - in_labels

        # saving test vector
        if (is.nan(json_file)){
                test_file <- paste0(json_file_tmp,'-testVector-',split_id,'.Rdata')
        } else {
                test_file <- gsub('.json','-testVector.Rdata',json_file)
        }
        save(test_vector , file = test_file)

        # process json file
        gene_to_ids_list <- list()
        #in_labels <- rowSums(label_matrix)
        for (gene in rownames(train_matrix)) {
                # check if it is in train set
                if (in_labels[gene] == 0){
                        next
                }
                # Get the column names (IDs) where the gene is a member (value is 1)
                ids <- colnames(train_matrix)[train_matrix[gene, ] == 1]
                # Add the gene and its related IDs to the list
                gene_to_ids_list[[gene]] <- ids
        }
        json_data <- toJSON(gene_to_ids_list, pretty = TRUE)
        if (is.nan(json_file)){
                j_file <- paste0(json_file_tmp,'-split-',split_id,'.json')
                write(json_data, file = j_file)
        } else {
                write(json_data, file = json_file)
        }
}
