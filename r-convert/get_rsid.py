# extracting SNP rsids
import pandas as pd
import numpy as np
import pickle
from classes import SNPdataclass
import sys
from os import path

# usage: python get_rsid.py input_file output_file
# input_file = SNPdataAD.pkl or SNPdataAR.pkl from BridGE
# output_file = a csv file to save the results
try:
	input_file = sys.argv[1]
except Exception as e:
	sys.exit('missing argument: input file not provided')

try:
	output_file = sys.argv[2]
except Exception as e:
	sys.exit('missing argument: output file not provided')

if not path.exists(input_file):
        sys.exit('input file not found')

# load input file
in_file = open(input_file,'rb')
snp_data = pickle.load(in_file)
in_file.close()

# exctract rsids 
rsids = snp_data.rsid

# Convert to dataframe and save to csv without index
rsids.to_csv(output_file, index=False)

