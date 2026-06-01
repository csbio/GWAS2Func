#' Create a co-annotation standard for SNP pairs from given gene memberships into entities (complex, pw etc.).
#' 
#' @param data_standard the functional standard as a data.frame ($ID, $Name, $Genes as columns)
#' @param overlap_length Number of common annotations to a complex/pathway to qualify as a co-annoation
#' @param subset_str Set this (a vector of strings) if interested in a subset of the data (i.e. 'KEGG' for pathway)
#' @param file_location The location of the file (path + filename) to store the co-annotation data. If NULL is given, we still return the co_annotation data.
#' @param snp_to_gene csv file containing snp-to-gene mapping
#'
#' @return a data frame for co-annotations of gene pairs
#'  gene1: combined.true: true co-ann values (from the standard 0/1) for pairs
#'  gene2: combined.score: predicted scores (according to similarity) for pairs
#'  is_annotated: 0/1 value (Are the gene pairs co-annotated to the standard)
#'  ID: Source(s) of the co-annotation
#'  
#' @examples 
#'  
#' @export
#'  

MakeCoAnnotationFromSNPSymbols <- function(data_standard, overlap_length = 1,snp_to_gene, subset_str = NULL, file_location = NULL){
	if (!is.null(file_location)){ # If a path for the file is given
    if (file.exists(file_location)){
      message('File already exists .. Loading data from file ...')
      
      load(file_location)
      ifelse (grep('data_co_annotation', ls()), return (data_co_annotation), return(NULL))
      
    } else{
      message("File doesn't exist! Will create a new one!!!")
    }
  }
  ## Subset the input data (only keep the Names that include the string as provided in subset_str)
  ind <- c()
  if (!is.null(subset_str)){
    for (i in 1 : length(subset_str)){
      tmp_ind <- grep(subset_str[i], data_standard$Name, ignore.case = FALSE)
      ind <- union(ind, tmp_ind)
    }
    data_standard <- data_standard[ind,]
  }

   ## Make a gene to ID (complex/pathway etc.) map -------------------------
  # https://blog.dominodatalab.com/a-quick-benchmark-of-hashtable-implementations-in-r/
  gene_id_map <- new.env() # env is better than other hash implementations in R (pretty fast, faster than Matlab containers.Map)
  get_hash <- Vectorize(get, vectorize.args = "x") # https://www.r-bloggers.com/hash-me-if-you-can/
  
  print('Mapping Genes to the standard (complex for example) IDs ... ')
  
  for (i in 1 : length(data_standard$ID)){
    # gene_list = unlist(strsplit(toupper(data_standard$Genes[i]), ';'))
    gene_list = unlist(strsplit(data_standard$Genes[i], split = ';')) # There are genes like c4orf3 where it may make difference
    gene_list = gsub(' ', '', gene_list) # Replacing any spaces with nothing
    
    for (j in 1 : length(gene_list)){
      key <- gene_list[j]
      key <- gsub(' ', '', key) # Remove spaces in name (if any)
      
      if (key == '') { # If it's an empty character
        next
      }
      
      # If the key is absent insert, otherwise append (the complex ID)
      # exists('MAP3K20', envir = gene_id_map) retruns T/F
      ifelse(is.null(gene_id_map[[key]]), gene_id_map[[key]] <- data_standard$ID[i], 
             gene_id_map[[key]] <- c(gene_id_map[[key]], data_standard$ID[i]))
    }
  }

  all_genes_in_std <- ls(gene_id_map)
  ### load snps
  snp2gene <- read.csv(file = snp_to_gene,sep=',')
  ### only keeping SNPs mapped to at least one gene in the original standard
  snp2gene <- snp2gene[snp2gene$gene %in% all_genes_in_std,] 
  tmp <- sapply(snp2gene, as.character)
  ### create snp to gene hash
  snp_id_map <- new.env()
  snp_hash <- Vectorize(get, vectorize.args = "x")
  for (i in 1 : dim(tmp)[1]){
    rs <- tmp[i,1]
	g <- tmp[i,2]
	ifelse(is.null(snp_id_map[[rs]]), snp_id_map[[rs]] <- g, 
             snp_id_map[[rs]] <- c(snp_id_map[[rs]], g))
  }

  #all_genes_in_std <- ls(gene_id_map)
  entity_list_of_genes <- get_hash(all_genes_in_std, gene_id_map)

  all_snps_in_std <- ls(snp_id_map)
  candidate_IDs <- entity_list_of_genes # A list with candiate_genes as list names
  candidate_snps <- all_snps_in_std
  n <- length(candidate_snps)

  snp_first <- rep('', choose(n, 2))
  snp_second <- rep('', choose(n, 2))
  annotation_value <- rep(0, choose(n, 2))
  complex_id_association <- rep('', choose(n, 2))
  count <- 1
  ### loop for snps
  print('Generating Co-annotation Gold Standard ... ')
  pb <- txtProgressBar(style = 3) # Progress bar
  for (i in 1:(n-1)){
    g1s <- snp_id_map[[candidate_snps[i]]]
	  for (j in (i+1):n){
		g2s <- snp_id_map[[candidate_snps[j]]]
		snp_first[count] <- candidate_snps[i]
		snp_second[count] <- candidate_snps[j]
		# what if same gene

		# if different, must locate
		for (gi in 1:length(g1s)){
			for (gj in 1:1:length(g2s)){
				g1 <- g1s[gi]
				g2 <- g2s[gj]
				tmp <- intersect(gene_id_map[[g1]], gene_id_map[[g2]])
				if (length(tmp) > 0){
		        ifelse(length(tmp) > 1, complex_id_association[count] <- paste0(as.character(tmp), collapse = ';'), 
		               complex_id_association[count] <- as.character(tmp))  
		      }
			}
		}
		annotation_value[count] <- length(strsplit(complex_id_association[count], ";")[[1]])
		count <- count + 1
	}
	setTxtProgressBar(pb, count/length(snp_first))
  }

  close(pb)
  data_co_annotation <- data.frame(gene1 = snp_first, gene2 = snp_second, is_annotated = annotation_value, ID = complex_id_association, stringsAsFactors = FALSE) # stringAsFactors is super important here
  data_co_annotation$is_annotated[data_co_annotation$is_annotated < overlap_length] <- 0
  data_co_annotation$is_annotated[data_co_annotation$is_annotated >= overlap_length] <- 1
  if (!is.null(file_location)){
    result = tryCatch(save(data_co_annotation, file = file_location), 
                      error=function(e) {
                        message(paste("Directory/File does not to exist / no permission", file_location))
                        # message("Here's the original error message:")
                        # message(e)
                        
                        # Choose a return value in case of error
                        return(data_co_annotation)
                      },
                      finally = {})
  }
  
  return(data_co_annotation)
}

