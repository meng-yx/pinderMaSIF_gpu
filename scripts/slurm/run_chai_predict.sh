#!/bin/bash
#SBATCH --job-name=chai_predict           # Job name
#SBATCH --output=logs/chai_%j.out     
#SBATCH --error=logs/chai_%j.out   
#SBATCH --time=01:00:00                    # Walltime (HH:MM:SS)
#SBATCH --partition=h100                    # Partition/queue name (adjust if needed)
#SBATCH --gres=gpu:1                       # Request one GPU
#SBATCH --mem=32G                          # Memory allocation
#SBATCH --cpus-per-task=8                  # Number of CPU cores per task

# Get the directory of the script

chai_py_path=scripts/python/chai_predict.py

# Activate conda environment
source ~/miniconda3/etc/profile.d/conda.sh
conda activate chai

# Positional arguments:
#input_fasta=$1
#out_dir=$2

input_fasta=/scratch/ymeng/pinderMaSIF/chai/fasta/chai__1b35__A3_P13418-R.fasta
out_dir=/scratch/ymeng/pinderMaSIF/chai/pred/test-$SLURM_JOB_ID

# Keep track of the time it took
start_time=$(date +%s)

# Run Chai-1 inference
echo "Running Chai-1 inference for $input_fasta"

python "${chai_py_path}" --fasta "${input_fasta}" --out "${out_dir}"
end_time=$(date +%s)
elapsed_time=$((end_time - start_time))

echo "Time taken: $elapsed_time seconds"

# Print the SBATCH resources used
echo "SBATCH resources used:"
echo "Job mem: $SLURM_JOB_MEM"
echo "Job cpus: $SLURM_JOB_CPUS"
echo "Job gres: $SLURM_JOB_GRES"