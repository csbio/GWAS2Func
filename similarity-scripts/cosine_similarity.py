# Compute pairwise cosine similarity on interaction networks
import numpy as np
import pandas as pd
import pickle
from sklearn.metrics import pairwise
from classes import InteractionNetwork
import sys
from os import path

# get arguments
input_file = sys.argv[1]

if input_file == None:
	sys.exit('missing argument: input file not provided')

output_file = sys.argv[2]

if output_file == None:
        sys.exit('missing argument: output file not provided')

if not path.exists(input_file):
	sys.exit('input file not found')

# variables set for degree cutoff and score threshold ( for computing interaction degrees)
degree_cutoff = 50
score_quantile = 0.1 # changed to quantile of non-zero scores in each network

# Load interaction data
f = open(input_file,'rb')
int_network = pickle.load(f)
f.close()

# get protective and risk networks
pro_network = int_network.protective
risk_network = int_network.risk

# index of pairs passing degree cutoff
tmp = pro_network[pro_network>0]
pro_score_th = np.quantile(tmp,score_quantile)
pro_bin = pro_network >= pro_score_th
pro_degree = np.sum(pro_bin,axis=1)
pro_deg_id = pro_degree <= degree_cutoff
tmp = risk_network[risk_network>0]
risk_score_th = np.quantile(tmp,score_quantile)
risk_bin = risk_network >= risk_score_th
risk_degree = np.sum(risk_bin,axis=1)
risk_deg_id = risk_degree <= degree_cutoff

# normalize columns by mean-variance
norm_ext = 'norm-concat-'
norm_pro = (pro_network - np.mean(pro_network, axis=0)) / (np.std(pro_network, axis=0)+0.000001)
norm_risk = (risk_network - np.mean(risk_network, axis=0)) / (np.std(risk_network, axis=0)+0.000001)
pro_network = norm_pro.T
risk_network = norm_risk.T


# concat rows
combined_network = np.hstack((pro_network, risk_network))
combined_bin = np.hstack((pro_bin, risk_bin))
combined_degree = np.sum(combined_bin,axis=1)
combined_deg_id = combined_degree <= degree_cutoff

# compute cosine
c = pairwise.cosine_similarity(combined_network)
c_pro = pairwise.cosine_similarity(pro_network)
c_risk = pairwise.cosine_similarity(risk_network)

c[combined_deg_id,:] = 0
c[:,combined_deg_id] = 0


# save to file
output = pd.DataFrame(c,index=None)
f = open(output_file,'wb')
pickle.dump(output,f,protocol=4)
f.close()



