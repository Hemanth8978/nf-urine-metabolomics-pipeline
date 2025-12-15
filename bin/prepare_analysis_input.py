# import pandas as pd
# import sys

# # Input file (update name if needed)
# # input_file = "your_input_file.tsv"   # or .txt if tab-separated
# input_file = sys.argv[1]
# extracted_file = "compound_names.txt"

# # Read file (tab-separated)
# df = pd.read_csv(input_file, sep="\t")

# # Extract only 5th column (compound_names)
# df['compound_names'].to_csv(extracted_file, index=False, header=False)

# print("Saved 5th column to:", extracted_file)



# #To remove semicolon 
# # input_file = "YM_Neg_compounds_name.txt"     # your raw file
# # input_file = extracted_file
# # output_file = "final_compound_names_YM_neg.txt"   # cleaned output file
# output_file = sys.argv[2]
 
# with open(extracted_file, "r", encoding="utf-8") as f:
#     raw_text = f.read()
 
# # Replace `$` with `;` so we can split uniformly
# clean_text = raw_text.replace("$", ";")
 
# # Split on `;` and clean up whitespace
# compounds = [c.strip() for c in clean_text.split(";") if c.strip()]
 
# # Save to file, one per line
# with open(output_file, "w", encoding="utf-8") as f:
#     for compound in compounds:
#         f.write(compound + "\n")
 
# print(f"✅ Done! Extracted {len(compounds)} compounds into {output_file}")
 




import pandas as pd
import sys
import re

# Input TSV and final output file
input_file = sys.argv[1]
output_file = sys.argv[2]

# Temporary file to store extracted column
extracted_file = "compound_names_raw.txt"

# =====================================
# STEP 1: Extract compound_names column
# =====================================
df = pd.read_csv(input_file, sep="\t")

df["compound_names"].to_csv(extracted_file, index=False, header=False)
print("Extracted compound_names →", extracted_file)

# =====================================
# STEP 2: Clean and split compounds
# =====================================
with open(extracted_file, "r", encoding="utf-8") as f:
    raw_text = f.read()

# Unify separators: replace $ with ;
raw_text = raw_text.replace("$", ";")

# Remove double quotes
raw_text = raw_text.replace('"', '')

# Split on newlines OR semicolons (handles blocks)
split_items = re.split(r"[;\n]+", raw_text)

# Clean whitespace
compounds = [item.strip() for item in split_items if item.strip()]

# Remove duplicates
compounds = sorted(set(compounds))

# =====================================
# STEP 3: Save final clean file
# =====================================
with open(output_file, "w", encoding="utf-8") as f:
    for c in compounds:
        f.write(c + "\n")

print(f"✅ CLEANED {len(compounds)} metabolites → {output_file}")
