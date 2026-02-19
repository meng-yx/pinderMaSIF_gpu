#!/bin/bash
#
#SBATCH --job-name=extract_tar
#SBATCH --output=logs/extract_tar.%j.out
#SBATCH --error=logs/extract_tar.%j.out
#SBATCH --time=02:00:00
#SBATCH --partition=h100
#SBATCH --cpus-per-task=4
#SBATCH --gres=gpu:1
#SBATCH --mem=16G

# Paths
SCR_TAR=$1
DEST_DIR=$2

echo "[$(date)] Copying ${SCR_TAR} to ${DEST_DIR}..."
# Ensure DEST_DIR exists
mkdir -p "${DEST_DIR}"
# Copy tarball
cp "${SCR_TAR}" "${DEST_DIR}/" || { echo "ERROR: Copy failed"; exit 1; }
echo "[$(date)] Copy complete."

# Work in DEST_DIR
cd "${DEST_DIR}" || { echo "ERROR: Cannot cd to ${DEST_DIR}"; exit 1; }

# Extract using pigz (parallel gzip) and tar
echo "[$(date)] Extracting $(basename "${SCR_TAR}") with pigz on ${SLURM_CPUS_PER_TASK} threads..."
tar -I pigz -xvf "$(basename "${SCR_TAR}")" || { echo "ERROR: Extraction failed"; exit 1; }

echo "[$(date)] Extraction complete."