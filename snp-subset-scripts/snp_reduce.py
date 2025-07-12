import pandas as pd
import pickle
import numpy as np
from classes import SNPdataclass
from classes import InteractionNetwork
from os import path
import sys


# call by python snp_reduce.py [input_file: snp data file, interaction file, or cosine or z] [reduced rsids file] [output file] [reduced_snp_data_file]
## reduced_snp_data_file is needed only when input file is not snp data 
# get arguments

try:
	input_file = sys.argv[1]
except Exception as e:
	sys.exit('missing argument: input file not provided')

try:
	rsids_file = sys.argv[2]
except:
	sys.exit('missing argument: reduced SNP-rsids file not provided')

try:
	output_file = sys.argv[3]
except Exception as e:
	sys.exit('missing argument: output file not provided')

if not path.exists(input_file):
	sys.exit('input file not found')

if not path.exists(rsids_file):
	sys.exit('reduced snp rsids file not found')

# load snp rsids
rsid_data = pd.read_csv(rsids_file)
rsids = rsid_data.to_numpy().flatten()

# load input file
infile = open(input_file, 'rb')
obj = pickle.load(infile)

# determine object type
if isinstance(obj, pd.DataFrame): # profile similarity network
	reduced_snp_data = sys.argv[4]
	f = open(reduced_snp_data, 'rb')
	sd = pickle.load(f)
	rsid_orig = sd.rsid
	idx = np.array([np.where(rsid_orig == i)[0][0] if i in rsids else -1 for i in rsids])
	scores = obj.to_numpy()
	scores = scores[idx[idx != -1],:][:,idx[idx != -1]]
	obj = pd.DataFrame(scores,index=None)
else:
	class_name = obj.__class__.__name__
	if class_name == 'SNPclass': # SNP data
		rsid_orig = obj.rsid
		idx = np.array([np.where(rsid_orig == i)[0][0] if i in rsids else -1 for i in rsids])
		subset_rsid = rsid_orig.iloc[idx[idx != -1]]
		subset_chr = obj.chr.iloc[idx[idx != -1]]
		subset_loc = obj.loc[idx[idx != -1]]
		obj.rsid = subset_rsid
		obj.chr = subset_chr
		obj.loc = subset_loc
		obj.data = obj.data.iloc[:,idx[idx != -1]]
	elif class_name == 'InteractionNetwork':
		reduced_snp_data = sys.argv[4]
		f = open(reduced_snp_data, 'rb')
		sd = pickle.load(f)
		rsid_orig = sd.rsid
		idx = np.array([np.where(rsid_orig == i)[0][0] if i in rsids else -1 for i in rsids])
		obj.protective = obj.protective[idx[idx != -1],:][:,idx[idx != -1]]
		obj.risk = obj.risk[idx[idx != -1],:][:,idx[idx != -1]]
# save results
pkl_out = open(output_file,'wb')
pickle.dump(obj,pkl_out,protocol=4)
pkl_out.close()
