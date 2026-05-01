# Usage: Rscript GO_perf_eval.R [params] 
# Parameters and options:
## -l, --list: provide list of input files in a text file
## -t, --template: provide input files using a template filename with place holders; Three different placeholders can 
###   be used in the filename template: {run-id}, {job-id}, {test-id}. Example: probs-run{run-id}-test{test-id}-job{job-id}.Rdata,
###   The range (with - ) of numbers (separated by ,) used in each placeholder is mentioned using "run:...", "tests:...", "jobs...". 
###   For example: runs:1-3,5
## -o, --output: providing output file base name (without extension).
## -e, --excel: flag for generating an excel file of the results
## -s, --matrix-standard: file path to the standard matrix (a .Rdata file). This is required
## -p, --perm: run permutation analysis and add emprical p-values to the results. The number of permutations must be provided.


library(pROC)
library(PRROC)
library(dplyr)
library(openxlsx)
library(optparse)

# Function to parse ID ranges
parse_id_range <- function(range_str) {
  # Handle single numbers, comma-separated lists, and ranges
  # Examples: "3,5,7" or "1-5" or "1-5,8,10-12"
  parts <- strsplit(range_str, ",")[[1]]
  values <- c()
  
  for (part in parts) {
    if (grepl("-", part)) {
      # It's a range
      range_parts <- as.numeric(strsplit(part, "-")[[1]])
      if (length(range_parts) == 2) {
        values <- c(values, seq(range_parts[1], range_parts[2]))
      }
    } else {
      # It's a single number
      values <- c(values, as.numeric(part))
    }
  }
  
  return(sort(unique(values)))
}

# Function to expand file template with ID combinations
expand_file_template <- function(template, id_lists) {
  # Extract placeholder names from template
  placeholders <- regmatches(template, gregexpr("\\{[^}]+\\}", template))[[1]]
  placeholder_names <- gsub("[{}]", "", placeholders)

  # change names of id_list
  names(id_lists) <- paste0(names(id_lists),"-id")
  
  # Check if all required IDs are provided
  missing_ids <- setdiff(placeholder_names, names(id_lists))
  if (length(missing_ids) > 0) {
    stop(paste("Missing ID specifications for:", paste(missing_ids, collapse=", ")))
  }
  
  # Create all combinations of IDs
  id_combinations <- expand.grid(id_lists[placeholder_names])
  
  # Generate file paths
  file_paths <- c()
  for (i in 1:nrow(id_combinations)) {
    file_path <- template
    for (j in 1:length(placeholder_names)) {
      placeholder <- paste0("{", placeholder_names[j], "}")
      value <- id_combinations[i, j]
      file_path <- gsub(placeholder, value, file_path, fixed = TRUE)
    }
    file_paths <- c(file_paths, file_path)
  }
  
  return(file_paths)
}

# Define command line options
option_list <- list(
  make_option(c("-l", "--list"), type="character", default=NULL,
              help="Path to text file containing list of input files"),
  
  make_option(c("-t", "--template"), type="character", default=NULL,
              help="File template with placeholders (e.g., 'dir/file-x{job-id}-y{test-id}-{run-id}.Rdata')"),
  
  make_option(c("-o", "--output"), type="character", default=NULL,
              help="Output file name (without extension)", metavar="filename"),

  make_option(c("-s", "--matrix-standard"), type="character", default=NULL,
              help="Path to the matrix of the standard", metavar="filename"),
  
  make_option(c("-e", "--excel"), action="store_true", default=FALSE,
              help="Generate Excel output"),
  make_option(c("-p", "--perm"), type="numeric", default=NULL,
              help="permutation analysis", metavar="filename")
)

# Parse arguments
parser <- OptionParser(option_list=option_list,
                      description="Evaluate GO term prediction signal from the BIONIC-predicted SNP probabilities")

# Add custom parsing for ID specifications
args <- commandArgs(trailingOnly = TRUE)

# Separate standard options from ID specifications
id_args <- grep("*:", args, value = TRUE)
other_args <- setdiff(args, id_args)

# Parse standard options
opt <- parse_args(parser, args = other_args)

# Parse ID specifications
id_lists <- list()
for (id_arg in id_args) {
  parts <- strsplit(id_arg, ":")[[1]]
  if (length(parts) == 2) {
    id_name <- gsub("s$", "", parts[1])  # Remove trailing 's'
    id_values <- parse_id_range(parts[2])
    id_lists[[id_name]] <- id_values
  }
}

# Validate inputs
if (is.null(opt$list) && is.null(opt$template)) {
  stop("Either --list or --template must be specified")
}

if (!is.null(opt$list) && !is.null(opt$template)) {
  stop("Cannot specify both --list and --template")
}

if (is.null(opt$output)) {
  stop("Output file name must be specified with --output")
}

if (is.null(opt$`matrix-standard` )) {
  stop("The satandard matrix must be provided ")
} else {
  membership_matrix <- opt$`matrix-standard`
  load(membership_matrix)
}


# Get list of input files
input_files <- c()

if (!is.null(opt$list)) {
  # Read file list from text file
  if (!file.exists(opt$list)) {
    stop(paste("List file not found:", opt$list))
  }
  input_files <- readLines(opt$list)
  input_files <- input_files[nchar(trimws(input_files)) > 0]  # Remove empty lines
  
} else if (!is.null(opt$template)) {
  # Expand template with ID combinations
  input_files <- expand_file_template(opt$template, id_lists)
}

# Check if files exist
missing_files <- input_files[!file.exists(input_files)]
if (length(missing_files) > 0) {
  warning(paste("Warning: The following files do not exist:\n",
                paste(missing_files, collapse="\n")))
  input_files <- setdiff(input_files, missing_files)
}

if (length(input_files) == 0) {
  stop("No valid input files found")
}

# Print parsed configuration
cat("Configuration:\n")
cat(paste("  Input files:", length(input_files), "files\n"))
cat(paste("  Output base name:", opt$output, "\n"))
if (opt$excel) {
  cat(paste("  Excel output enabled \n"))
} else {
  cat("  Excel output: disabled\n")
}

# Print list o files
if (!is.null(opt$template)){
  cat("\n Input files from template filename:\n")
  for (i in 1:length(input_files)) {
    cat(paste("  ", input_files[i], "\n"))
  }
}


#AUPRC_fold_mat <- (NA,nrow=ncol(membership_matrix),ncol=length(input_files))
#AUPRC_norm_mat <- (NA,nrow=ncol(membership_matrix),ncol=length(input_files))

# loading standard data with FLEX
require(devtools)
load_all('FLEX_R')
data('data_GO_BP', package = 'FLEX')

dfs = list()
for (i in 1:length(input_files)){
  tmp_file <- input_files[i]
  cat("\n Evaluating GO terms in ",tmp_file)
  load(tmp_file)
  col_na <- colSums(!is.na(net_mat))
  match_idx <- match(rownames(net_mat),rownames(membership_matrix))
  map_idx <- match_idx[!is.na(match_idx)]
  for (j in 1:ncol(net_mat)){

	if (col_na[j] == 0){ # No prediction for this GO term in this file
		next
	}

	# finding SNPs available in test set
	avail_snps <- !is.na(net_mat[,j])
	sc_test <- net_mat[avail_snps,j]
	avail_snps <- avail_snps[!is.na(match_idx)]
	y_test <- membership_matrix[map_idx[avail_snps],j]

	if (sum(y_test) < 3){
		next
	}

	# evaluating performance
	ind <- order(sc_test,decreasing=T)
	roc_object <- roc(y_test, sc_test,direction="<",quit=TRUE,levels = c(0, 1))
	a <- auc(roc_object)
	pr <- pr.curve(scores.class0 = sc_test, weights.class0 = y_test)
	auprc <- pr$auc.integral
	pr_bckg <- sum(y_test) / length(y_test)
	auprc_fold = auprc / pr_bckg
	auprc_norm = (auprc - pr_bckg) / (1 - pr_bckg)
	go_size = sum(membership_matrix[map_idx,j]) # Number of SNPs in GO class for all available SNPs
	go_test_size = sum(y_test)
	test_ratio = go_test_size / go_size
	go_term <- data_GO_BP$Name[data_GO_BP$ID==colnames(membership_matrix)[j]]
	tmp_df <- data.frame(Name=c(go_term),AUC=c(a),AUPRC=c(auprc),AUPRCFold=c(auprc_fold),
                        AUPRCNorm=c(auprc_norm),TestRatio=c(test_ratio),size=c(go_size),Run=c(tmp_file))
    dfs <- c(dfs,list(tmp_df))
  }
}
all_df <- bind_rows(dfs)

# aggregate test across different runs
df <- all_df[all_df$TestRatio <= 0.7 |  all_df$TestRatio >= 0.2,]
agg_df <- df %>%
	group_by(Name) %>%
        summarise(
		n=n(),
		nonrandom=mean(AUPRCNorm > 0.001,na.rm = TRUE),
		mean_AUPRC_norm = mean(AUPRCNorm,na.rm = TRUE),
		sd_AUPRC_norm = sd(AUPRCNorm,na.rm = TRUE),
		mean_AUPRC_fold = mean(AUPRCFold,na.rm = TRUE),
		sd_AUPRC_fold = sd(AUPRCFold,na.rm = TRUE),
		size=mean(size),
		TestRatio = mean(TestRatio),
		#p_value = t.test(AUPRCNorm, mu = 0, alternative = "greater", na.rm = TRUE)$p.value,
		p_value = if(sum(!is.na(AUPRCNorm)) >= 2) {
                		t.test(AUPRCNorm, mu = 0, alternative = "greater")$p.value 
              		} else { 
                		NA_real_ 
              		},
		,.groups = 'drop')

# best performance for each GO term
best_df <- all_df %>%
            group_by(Name) %>%
            arrange(desc(AUPRCNorm)) %>%
            slice_head(n=1) %>%
            ungroup()



## permutation analysis if needed
if (!is.null(opt$perm)){
	agg_df2 <- agg_df
	cat("\nRunning permutation analysis for ", opt$perm, " permutations\n")
	agg_df2$emp.pval <- 1
	set.seed(105964)
	agg_df2$tsize <- floor(agg_df2$size * agg_df2$TestRatio)
	g_sizes <- unique(agg_df2$tsize)
	snp_size = length(map_idx)
	for (g_size in g_sizes){
		y = rep(0,snp_size)
		y[sample(g_size)] <- 1
		norm_auprcs = c()
		for (r in 1:opt$perm){
			if (r %% 10 == 1){
				s_vec <- runif(n = snp_size, min = 0, max = 1)
			}
			rand <- sample(length(s_vec))
			y <- y[rand]
			pr <- pr.curve(scores.class0 = s_vec[y==1], scores.class1 = s_vec[y==0], curve = T)
			auprc = pr$auc.integral
			pr_bckg <- sum(y) / length(y)
			auprc_norm = (auprc - pr_bckg) / (1 - pr_bckg)
			norm_auprcs <- c(norm_auprcs,auprc_norm)
		}
		g_size_ids <- which(agg_df2$tsize==g_size)
		for (x in g_size_ids){
			agg_df2$emp.pval[x] <- mean(norm_auprcs >= agg_df2$mean_AUPRC_norm[x])
		}
	}
}

agg_df$emp.pval <- agg_df2$emp.pval

# adjust for multiple-testing
agg_df <- agg_df %>%
    mutate(adjusted_pv = p.adjust(p_value, method = "fdr")) %>%
    ungroup()

## writing the results into files
output_R = paste0(opt$output,".Rdata")
save(all_df,agg_df,best_df,file=output_R)

if ( opt$excel ){
  # print information
  excel_file = paste0(opt$output,"-summary.xlsx")
  cat("Writing results in excel file:", excel_file, "\n")
  excel_data = list()
  excel_data <- c(excel_data,list('Average' = agg_df))
  excel_data <- c(excel_data,list('Best' = best_df))
  excel_data <- c(excel_data,list('All' = all_df))
  write.xlsx(excel_data, file = excel_file)
}




