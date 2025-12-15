import pandas as pd
import numpy as np
import os
import glob

folder_path = '/projectnb/bf528/students/ryleighj/final-project-template-ryljerome/results/tssenrichment/'

txt_files = []
for filename in os.listdir(folder_path):
    if filename.endswith('.txt'):
        full_path = os.path.join(folder_path, filename)
        txt_files.append(full_path)

# total bins = 200
# -500 kb to 1.5kb --> 2000 bases covered
# 2000/200 = 10 bp per bin
# tss is at position 0 -- spanning about 100 bp (50 in each direction)

tss_start = int((0 - -500)/10)
tss_end = int(tss_start + 10)
flank_bins = int(10)

scores = {}

for file in txt_files:
    # read data as df
    df = pd.read_csv(file, sep='\t')

    name = file.replace("/projectnb/bf528/students/ryleighj/final-project-template-ryljerome/results/tssenrichment/", '').replace('_TSS_data.txt', '')
    coverage = df.iloc[1, 2:].values.astype(float)
    
    # Calculate means
    tss_mean = np.mean(coverage[tss_start:tss_end])
    flank_mean = np.mean(np.concatenate([
        coverage[:flank_bins],  # Left flank
        coverage[-flank_bins:]  # Right flank
    ]))
    # Calculate TSS enrichment score
    tss_enrichment = tss_mean / flank_mean

    scores[name] = tss_enrichment

df = pd.DataFrame(list(scores.items()), columns=['Sample', 'Score'])
df.to_csv('tss_enrichment_scores.csv', index=False)