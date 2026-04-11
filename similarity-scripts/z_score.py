# Computes Z-scores and correct for low standard deviations
import numpy as np
import pandas as pd
import pickle
from sklearn import metrics
import sys
from scipy.stats import median_abs_deviation,variation
import datetime
from os import path
import re

# call by python z_score.py [cosine_file0.pkl] [number of networks] [output file]

# get arguments
input_file = sys.argv[1]

if input_file == None:
        sys.exit('missing argument: input file not provided')

# make sure input filename follows the correct naming template
match = re.search(r"(.*?)(\d+)\.pkl$", input_file)
if match:
	rand_id = int(match.group(2))
	sub_network_file = match.group(1)
else:
	sys.exit('input file must end with r.pkl, with r being the random id number ')
#if not input_file.endswith("0.pkl"):
#	sys.exit('input file must end with 0.pkl')

n = int(sys.argv[2])

output_file = sys.argv[3]

if output_file == None:
        sys.exit('missing argument: output file not provided')

if not path.exists(input_file):
        sys.exit('input file not found')



real_network_file = input_file
#rand_id = 0
# Load real scores
real_file = open(real_network_file,'rb')
real_data = pickle.load(real_file)
real_file.close()
scores_2d = real_data.to_numpy()
n_snp = scores_2d.shape[0]
d = np.triu_indices(n_snp, 1)
real_scores = scores_2d[d]

mean_scores = np.zeros(real_scores.shape)

nums_net = 0
# Compute mean
for r in range(1,n+1):
	if (rand_id != 0) and (r == rand_id):
		continue
	nums_net = nums_net + 1 
	# Create file name
	#network_name = real_network_file[:-5] + f"{r}.pkl"
	network_name = sub_network_file + f"{r}.pkl"
	network_file = open(network_name,'rb')
	network_data = pickle.load(network_file)
	network_file.close()
	scores = network_data.to_numpy()
	scores = scores[d]
	mean_scores = mean_scores + scores

mean_scores = mean_scores / nums_net

# Compute SD
sd_scores = np.zeros(real_scores.shape)

for r in range(1,n+1):
	if (rand_id != 0) and (r == rand_id):
		continue
	# Create file name
	#network_name = real_network_file[:-5] + f"{r}.pkl"
	network_name = sub_network_file + f"{r}.pkl"
	network_file = open(network_name,'rb')
	network_data = pickle.load(network_file)
	network_file.close()
	scores = network_data.to_numpy()
	scores = scores[d]
	sd_scores = sd_scores + np.multiply((scores - mean_scores) , (scores - mean_scores))

sd_scores = sd_scores / (nums_net - 1) 
sd_scores = np.sqrt(sd_scores)



# percentiles
p = np.arange(0,1,0.01)
qs = np.quantile(sd_scores,p)

# divide based on quantile
sd_divided = []
mean_divided = []
scores_divided = []


for i in range(100):
	if i == 99:
		q1 = qs[-1]
		sd_divided.append(sd_scores[sd_scores>=q1])
		mean_divided.append(mean_scores[sd_scores>=q1])
		scores_divided.append(real_scores[sd_scores>=q1])
	else:
		q1 = qs[i]
		q2 = qs[i+1]
		sd_divided.append(sd_scores[(sd_scores>=q1) & (sd_scores<q2)])
		mean_divided.append(mean_scores[(sd_scores>=q1) & (sd_scores<q2)])
		scores_divided.append(real_scores[(sd_scores>=q1) & (sd_scores<q2)])

cvs = []
for alpha in range(0,100,5):
	mads = np.zeros((100,))
	s0 = qs[alpha]
	for i in range(100):
		tmp_scores = np.divide((scores_divided[i] - mean_divided[i]),(sd_divided[i]+s0))
		tmp_scores[np.isnan(tmp_scores)] = 0
		mads[i] = median_abs_deviation(tmp_scores)/0.64
	cvs.append(variation(mads))
cvs = np.array(cvs)
a = np.argmin(cvs)
i = int(a*5)
s0 = qs[i]


# Compute corrected z-scores
network_file = open(input_file,'rb')
network_data = pickle.load(network_file)
network_file.close()
scores = network_data.to_numpy()
scores = scores[d]
new_scores = np.divide((scores - mean_scores),(sd_scores+s0))
new_scores[np.isnan(new_scores)] = 0
scores = np.zeros((n_snp,n_snp))
scores[d] = new_scores
scores = scores + scores.T
output = pd.DataFrame(scores,index=None)
z_file = open(output_file,'wb')
pickle.dump(output,z_file,protocol=4)
z_file.close()

