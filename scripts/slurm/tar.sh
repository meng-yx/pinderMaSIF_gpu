#!/bin/bash
#SBATCH --job-name=tar
#SBATCH --output=logs/tar_%j.out
#SBATCH --error=logs/tar_%j.out
#SBATCH --time=02:00:00
#SBATCH --partition=h100
#SBATCH --cpus-per-task=2
#SBATCH --gres=gpu:1
#SBATCH --mem=8G

# Source directory to be archived
SRC_DIR=$1
# Destination for the backup tar file
DEST_DIR=$2

# Echo start time
echo "Starting tar backup at $(date)"

# Full path to the temporary tar file and destination tar file
TEMP_TAR="${SRC_DIR}.tar.gz"
DEST_TAR="${DEST_DIR}/$(basename "$SRC_DIR").tar.gz"

# Check if the temporary tar file already exists
if [[ -f "$TEMP_TAR" ]]; then
    echo "$TEMP_TAR already exists. Removing."
    rm -f "$TEMP_TAR"
fi

echo "Writing tar archive from $SRC_DIR to $TEMP_TAR"

# Create the tar archive in the temporary source directory
tar -I pigz -cf "$TEMP_TAR" -C "$(dirname "$SRC_DIR")" "$(basename "$SRC_DIR")"


# copy the tar file to the destination directory
echo "Copying $TEMP_TAR to $DEST_TAR"
rsync -av "$TEMP_TAR" "$DEST_TAR"

# Echo end time
echo "Finished tar backup at $(date)"