# converting snp2gene data to csv
import pandas as pd
import numpy as np
import pickle
from classes import SNPdataclass
import sys
from os import path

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
s2g = pickle.load(in_file)
in_file.close()

# find snp-gene maps
pairs = []
pairs.append(['snp', 'gene'])

for row_name in s2g.index:
	for col_name in s2g.columns:
		if s2g.loc[row_name, col_name] == 1:
			pairs.append([row_name, col_name])

# Convert to dataframe and save to csv without index
pd.DataFrame(pairs[1:], columns=pairs[0]).to_csv(output_file, index=False)

