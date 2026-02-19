#!/bin/bash
#SBATCH --job-name=chai_predict           # Job name
#SBATCH --output=logs/chai_batch_%A/chai_%A_%a.out     
#SBATCH --error=logs/chai_batch_%A/chai_%A_%a.out   
#SBATCH --time=02:00:00                    # Walltime (HH:MM:SS)
#SBATCH --partition=h100                    # Partition/queue name (adjust if needed)
#SBATCH --gres=gpu:1                       # Request one GPU
#SBATCH --mem=69G                          # Memory allocation
#SBATCH --cpus-per-task=12                  # Number of CPU cores per task

# Hardcoded variables:
chai_py_path=scripts/python/chai_predict.py
chai_to_pdb_py_path=scripts/python/chai_to_pdb.py
overwrite=False


########################################################
# Activate conda environment
source ~/miniconda3/etc/profile.d/conda.sh
conda activate chai

# Batch job: use SLURM_ARRAY_TASK_ID to get the subset of fasta files to process
subset=$SLURM_ARRAY_TASK_ID

# Positional arguments:
fasta_dir=$1
subset_dir=$2
pred_dir=$3
pdb_dir=$4

# Read the subset file
subset_file=$(cat $subset_dir/subset_$subset)
echo "Processing subset $subset with files:"
echo $subset_file

# Suppress pandera import warning
export DISABLE_PANDERA_IMPORT_WARNING=True

# Loop through each fasta file in the subset
for fasta_file in $subset_file; do
    echo "___________________________________________________________"
    input_fasta=$fasta_dir/$fasta_file
    fasta_name=$(basename $fasta_file .fasta)
    current_pred_dir=$pred_dir/$fasta_name
    pdb_path=$pdb_dir/$fasta_name.pdb

    # Check if .pdb already exists in pdb_dir, if overwrite is False, skip this file
    if [ -f $pdb_path ]; then
        if [ $overwrite == False ]; then
            echo "$fasta_name.pdb already exists in $pdb_dir, skipping $fasta_file"
            continue
        fi
    fi

    # Run Chai-1 inference
    echo "Running Chai-1 inference for $fasta_file"
    python "${chai_py_path}" --fasta "${input_fasta}" --out "${current_pred_dir}"

    # Convert .cif to .pdb and save to pdb_dir
    echo "Converting .cif to .pdb and saving to $pdb_dir"
    python "${chai_to_pdb_py_path}" --input "${current_pred_dir}" --pdb "${pdb_path}"
    if [ $? -ne 0 ]; then
        echo "Error converting .cif to .pdb"
        continue
    fi

    echo "Conversion complete for $fasta_file"
done


