

# Usage: Rscript aggregate_snp_probs.R [params] 
# Parameters and options:
## -l, --l: provide list of input files in a text file
## -t, --template: provide input files using a template filename with place holders; Three different placeholders can 
###   be used in the filename template: {run-id}, {job-id}, {test-id}. Example: probs-run{run-id}-test{test-id}-job{job-id}.Rdata,
###   The range (with - ) of numbers (separated by ,) used in each placeholder is mentioned using "run:...", "tests:...", "jobs...". 
###   For example: runs:1-3,5
## -o, --output: providing output file base name (without extension).
## -c, --csv: flag for saving the full results in a csv file
## -e, --excel: flag for generating an excel file with summary of the results (top 20 predictions for each GO term).
## -s, --matrix-standard: file path to the standard matrix (a .Rdata file). This is required if an excel summary is generated. 
## --s2g: option used for providing a snp to gene mapping csv file. If provided, the summary excel file has a column showing genes 
###      mapped to each SNP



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

  make_option(c("--s2g"), type="character", default=NULL,
              help="Path to the snp2gene file", metavar="filename"),
  
  make_option(c("-e", "--excel"), action="store_true", default=FALSE,
              help="Generate Excel output"),

  make_option(c("-c", "--csv"), action="store_true", default=FALSE,
              help="Generate csv output")
)

# Parse arguments
parser <- OptionParser(option_list=option_list,
                      description="Process SNP-GO probabilities")

# test
# args --template "IPDGC2/emb-sim-IPDGC-eval-cv{test-id}-run{run-id}-{job-id}.Rdata" jobs:1-3,4,5  --output IPDGC2/snp-GO-eval 

# test split
## args = c("--template", "IPDGC2/cv1-run1-{job-id}.Rdata","jobs:1-3,4,5", "-s", 
##  "FLEX-data/matrix-data_GO-IPDGC.rda" ,"--output", "IPDGC2/snp-GO-eval", "-e", "--csv","--s2g", "IPDGC2/snp2gene_IPDGC.csv")

# test CV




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

if (opt$excel && is.null(opt$`matrix-standard` )) {
  stop("For generating the excel file of the summary of predictions the satandard matrix must be provided ")
} else {
  membership_matrix <- opt$`matrix-standard`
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

# aggregating results
tmp_networks = list()
all_rsids <- c()
for (i in 1:length(input_files)){
  tmp_file <- input_files[i]
  load(tmp_file)
  row_na <- rowSums(is.na(net_mat))
  valid_snp_ids <- which(row_na < ncol(net_mat))
  net <- net_mat[valid_snp_ids,]
  tmp_networks <- c(tmp_networks,list(net))
  rsids <- rownames(net)
  all_rsids <- c(all_rsids,rsids)
}

unique_rsids <- unique(all_rsids)
res <- matrix(0,nrow = length(unique_rsids),ncol=ncol(net))
rownames(res) <- unique_rsids
colnames(res) <- colnames(net)
test_label <- res


for (i in 1:length(input_files)){
  net <- tmp_networks[[i]]
  match_idx <- match(rownames(net),rownames(res))
  net_label <- net
  net_label[] <- 0
  net_label[!is.na(net)] <- 1
  net[is.na(net)] <- 0
  res[match_idx,] <- res[match_idx,] + net
  test_label[match_idx,] <- test_label[match_idx,] + net_label
}

final_net <- res / test_label
final_net[final_net<0.00001] <- 0
final_net[test_label==0] <- NA


# save results in Rdata
output_R = paste0(opt$output,".Rdata")
save(final_net,file=output_R)

# save results to full excel file if required
if ( opt$csv ){
  csv_file = paste0(opt$output,".csv")
  cat("Writing full result in csv file:", csv_file, "\n")
  cat("This may take long ... \n")
  library(data.table)
  final_csv <- final_net
  final_csv[is.na(final_csv)] <- -1
  dt <- as.data.table(final_csv, keep.rownames = TRUE)
  fwrite(dt, file = csv_file)
}


# writing to excel file
if ( opt$excel ){

  # print information
  excel_file = paste0(opt$output,"-summary.xlsx")
  cat("Writing summary of predictions in excel file:", excel_file, "\n")

  library(dplyr)
  library(openxlsx)
  require(devtools)
  load_all('FLEX_R')
  data('data_GO_BP', package = 'FLEX')

  load(membership_matrix)

  # find SNP ids in the standard
  map_idx <- match(rownames(final_net),rownames(membership_matrix))

  # load snp to gene file if provided
  if (!is.null(opt$s2g)) {
    s2g <- read.csv(opt$s2g, header = TRUE, sep = ",")
    s2g$gene <- as.character(s2g$gene)
    s2g$snp <- as.character(s2g$snp)
  }


  # Iterate over all GO terms and find top 20
  cat("Finding top 20 predicted SNPs for each GO term, this may take long ... \n")
  dfs = list()
  pb <- txtProgressBar(style = 3)
  for (i in 1:ncol(final_net)){
    scores <- final_net[,i]
    if (sum(!is.na(scores)) < 1){
      next
    }
    GO_id = colnames(final_net)[i]
    GO_term <- data_GO_BP$Name[data_GO_BP$ID==GO_id]
    ranks <- list()
    probs <- list()
    tmp_mat <- matrix(NA,nrow=nrow(final_net),ncol=length(tmp_networks))
    rownames(tmp_mat) <- rownames(final_net)
    rank_mat <- tmp_mat

    for (j in 1:length(tmp_networks)){
      net <- tmp_networks[[j]]
      sc <- net[,GO_id]
      sc <- sc[!is.na(sc)]
      match_idx <- match(names(sc),rownames(tmp_mat))
      tmp_mat[match_idx,j] <- sc
      rank_local <- rank(-sc)
      rank_mat[match_idx,j] <- rank_local 
    }
    rank_median <- apply(rank_mat, 1, median, na.rm = TRUE)
    rank_mean <- apply(rank_mat, 1, mean, na.rm = TRUE)
    prob_median <- apply(tmp_mat, 1, median, na.rm = TRUE)
    prob_mean <- apply(tmp_mat, 1, mean, na.rm = TRUE)
    rank_ids <- order(rank_mean)
    labels <- membership_matrix[map_idx[rank_ids[1:20]],GO_id]
    labels[is.na(labels)] <- -1
    snps = names(rank_mean)[rank_ids[1:20]]

    if (!is.null(opt$s2g)){
      gene_maps = list()
      for (s in snps){
        gs <- s2g$gene[s2g$snp==s]
        gene_maps <- c(gene_maps,list(paste(gs,collapse=";")))
      }
      tmp_rows <- data.frame(SNP=snps,GO=GO_term,Rank.mean=rank_mean[rank_ids[1:20]],Rank.median=rank_median[rank_ids[1:20]], 
        Prob.mean=prob_mean[rank_ids[1:20]],Prob.median=prob_median[rank_ids[1:20]], 
        Annotation=labels,Genes=unlist(gene_maps))
    } else {
      tmp_rows <- data.frame(SNP=snps,GO=GO_term,Rank.mean=rank_mean[rank_ids[1:20]],Rank.median=rank_median[rank_ids[1:20]], 
        Prob.mean=prob_mean[rank_ids[1:20]],Prob.median=prob_median[rank_ids[1:20]], 
        Annotation=labels)
    }
    dfs <- c(dfs,list(tmp_rows))
    setTxtProgressBar(pb, i/ncol(final_net))
  }
  close(pb)

  pred_df <- bind_rows(dfs)
  excel_data = list()
  excel_data <- c(excel_data,list('Sheet 1' = pred_df))
  write.xlsx(excel_data, file = excel_file)

}


