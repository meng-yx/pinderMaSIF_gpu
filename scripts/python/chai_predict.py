#!/usr/bin/env python3
import argparse
import logging
import shutil
from pathlib import Path

import numpy as np

from chai_lab.chai1 import run_inference  # Import your inference function

# Configure logging
logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")


def run_chai_inference(fasta_path: Path, output_dir: Path) -> None:
    """
    Runs the CHAI inference pipeline on a given FASTA file and writes outputs to the specified directory.

    Parameters:
        fasta_path (Path): Path to the input FASTA file.
        output_dir (Path): Path to the output directory.
    """
    # Check if input FASTA exists
    if not fasta_path.exists():
        logging.error(f"Input FASTA file does not exist: {fasta_path}")
        return

    # Ensure that the output directory is empty; remove if exists
    if output_dir.exists():
        logging.warning(f"Removing old output directory: {output_dir}")
        shutil.rmtree(output_dir)
    output_dir.mkdir(exist_ok=True)
    logging.info(f"Output directory created at: {output_dir}")

    # Run inference with preset parameters (customize as needed)
    logging.info("Starting inference...")
    candidates = run_inference(
        fasta_file=fasta_path,
        output_dir=output_dir,
        # Default setup parameters
        num_trunk_recycles=3,
        num_diffn_timesteps=200,
        seed=42,
        device="cuda:0",
        use_esm_embeddings=True,
    )
    logging.info("Inference complete.")

    # Retrieve candidate information
    cif_paths = candidates.cif_paths
    agg_scores = [rd.aggregate_score.item() for rd in candidates.ranking_data]
    logging.info(f"Found {len(cif_paths)} CIF files with aggregate scores: {agg_scores}")

    # Load additional scores from model index 2
    scores_file = output_dir.joinpath("scores.model_idx_2.npz")
    if scores_file.exists():
        scores = np.load(scores_file)
        logging.info("Loaded scores from: %s", scores_file)
    else:
        logging.warning("Scores file not found at: %s", scores_file)


def parse_args() -> argparse.Namespace:
    """
    Parse command-line arguments.
    """
    parser = argparse.ArgumentParser(
        description="Run CHAI inference on a FASTA file and output predictions."
    )
    parser.add_argument(
        "--fasta",
        type=Path,
        required=True,
        help="Path to the input FASTA file.",
    )
    parser.add_argument(
        "--out",
        type=Path,
        required=True,
        help="Path to the output directory.",
    )
    return parser.parse_args()


def main():
    args = parse_args()
    run_chai_inference(fasta_path=args.fasta, output_dir=args.out)


if __name__ == "__main__":
    main()