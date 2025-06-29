# converting pairwsie networks from .pkl to .txt to be processed by FLEX evaluation pipeline
import pandas as pd
import numpy as np
import pickle
import sys
from os import path

# usage: python network2txt.py input_file snp_rsids_file [output_file] 
try:
	input_file = sys.argv[1]
except Exception as e:
	sys.exit('missing argument: input file not provided')

try:
	snp_rsids_file = sys.argv[2]
except Exception as e:
	sys.exit('missing argument: SNP-rsids file not provided')

if not path.exists(input_file):
	sys.exit('input file not found')

if not path.exists(snp_rsids_file):
	sys.exit('SNP-rsids file not found')

try:
	output_file = sys.argv[3]
except Exception as e:
	output_file = input_file.replace(".pkl",".txt")

# Load snp rsid data
rsids = pd.read_csv(snp_rsids_file)
rsids = rsids.to_numpy()
rsids = rsids.flatten()

# load scores
fin = open(input_file,'rb')
scores = pickle.load(fin)
## test ##
print(scores.shape)
fin.close()

scores[scores<0] = 0
scores = scores.abs()
scores.index = rsids.tolist()

scores.to_csv(output_file, header=rsids.tolist(), index=True, sep='\t')

