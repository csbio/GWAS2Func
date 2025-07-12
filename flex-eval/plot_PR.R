require(devtools)
load_all('FLEX_R')

# Usage: Rscript plot_PR.R input_data1 [input_data2 ...] output_file
# input_data: input data in format of legend:input_file for each network needed to be in the network
# output_file: output file name without extension; A pdf and a .Rdata file to be saved
args <- commandArgs(trailingOnly = TRUE)
params_len = length(args)
input_len = params_len - 1

legend_txt <- list()
input_files <- list()
for (i in 1:input_len){
	tmp = strsplit(args[i],':')
	legend_txt <- c(legend_txt,list(tmp[[1]][1]))
	input_files <- c(input_files,list(tmp[[1]][2]))
}

output_file <- args[params_len]
legend_txt <- unlist(legend_txt)
input_files <- unlist(input_files)

# load data
data_list = list()
for (i in 1:length(input_files)){
	load(input_files[i])
	data_list <- c(data_list,list(pd_z))
}

# assign colors
c25 <- c(
  "dodgerblue2", "#E31A1C", # red
  "green4",
  "#6A3D9A", # purple
  "#FF7F00", # orange
  "black", "gold1",
  "skyblue2", "#FB9A99", # lt pink
  "palegreen2",
  "#CAB2D6", # lt purple
  "#FDBF6F", # lt orange
  "khaki2",
  "maroon", "orchid1", "deeppink1", "blue1", "steelblue4",
  "darkturquoise", "green1", "yellow4", "yellow3",
  "darkorange4", "brown"
)

cl <- c25[1:input_len]


# Plot
PlotPRSimilarity (data_list, subsample = TRUE, type.plot = 'log',is.bgdline = TRUE,
                  fig.title = "PR curve for GO standard",legend.names = legend_txt, 
                  legend.color = cl, fig.labs = c('TP', 'Precision'), save.figure = TRUE,
                  outfile.name = output_file, outfile.type = 'pdf',save.data=TRUE)
