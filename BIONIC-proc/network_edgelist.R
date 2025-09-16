library(dplyr)
library(data.table)

# Usage: Rscript network_edgelist.R input_file snp_rsid_file [output_file]
# input_file = a functional network (genetic interaction profile similarity network) (.txt file)
# snp_rsid_file = snp rsids of the SNPs in the network
# optional: output_file , a .txt file is generated, 
##      set to "{input_file without .txt}-edg.txt" if not provided
args <- commandArgs(trailingOnly = TRUE)
network_file = args[1]
snp_rsids = args[2]

if (length(args) == 3){
        output_file = args[3]
} else {
        tmp = strsplit(network_file,'.txt')
        output_file <- paste0(tmp[[1]],'-edg.txt')
}

density_th = 0.01

net <- fread(network_file, header=FALSE, sep='\t',data.table=FALSE)
#net <- fread(network_file, header=TRUE, sep='\t',data.table=FALSE)
rs <- net[1,]
rs <- rs[-1]
net <- net[-1,-1]
net <- sapply( net, as.numeric )
rownames(net) <- rs
colnames(net) <- rs

# match rsids
rsids <- read.csv(snp_rsids, header = TRUE, sep = ",")
rsids <- rsids[,1]
rs <- unlist(rs)
idx <- match(rsids,rs)

# reduce net to GO-mapped SNPs
net <- net[idx,][,idx]

# get top values
upper_tri <- net[upper.tri(net)]
names_upper_tri <- which(upper.tri(net), arr.ind = TRUE)
sorted_indices <- order(upper_tri, decreasing = TRUE)
n_edges <- floor(length(upper_tri) * density_th)
top_indices <- sorted_indices[1:n_edges]
edges <- data.frame(
  name1 = rownames(net)[names_upper_tri[top_indices, 1]],
  name2 = colnames(net)[names_upper_tri[top_indices, 2]],
  value = upper_tri[top_indices]
)

write.table(edges, output_file, sep = " ", 
            row.names = FALSE, col.names = FALSE, quote = FALSE)
