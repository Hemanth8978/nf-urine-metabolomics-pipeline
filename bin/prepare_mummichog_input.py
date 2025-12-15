# prepare_mummichog_input.py

import pandas as pd
import numpy as np
import sys

# Usage:
# python prepare_mummichog_input.py input.csv output.tsv

input_file = sys.argv[1]      # CSV from MZmine
output_tsv = sys.argv[2]      # Name of the output tsv file

df = pd.read_csv(input_file)

# Create pseudo p-value
df["pvalue"] = 1 / (df["intensity_range:min"] + 1)

# Create stat column (log intensity)
df["stat"] = np.log(df["intensity_range:min"] + 1)

# Convert RT from minutes → seconds
if "rt" in df.columns:
    df["rt"] = df["rt"] * 60
else:
    df["rt"] = 0

# Select only required columns
df_out = df[["mz", "rt", "pvalue", "stat"]]

# Save TSV file
df_out.to_csv(output_tsv, sep="\t", index=False)

print(f"✔️ Step 1 complete — Created Mummichog input file: {output_tsv}")
