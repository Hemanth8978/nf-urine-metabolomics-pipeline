# mummichog.py
import sys
import subprocess

mummichog_input = sys.argv[1]
output_folder = "mummichog_results"

cmd = [
    "mummichog",
    "-f", mummichog_input,
    "-o", output_folder,
    "-m", "negative",
    "-u", "10",
    "-c", "0.05",
    "-n", "human_mfn"
]

print("▶️ Running Mummichog...")
subprocess.run(cmd, check=True)
print(f"✔️ Mummichog finished. Results in: {output_folder}/")
