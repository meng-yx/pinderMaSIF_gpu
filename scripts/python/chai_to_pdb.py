#!/usr/bin/env python
"""
Convert Chai-1 predictions to PDB format.

Logic:
- Read ranking_debug.json to find the model index with the highest aggregate score
- Read the cif file with the highest aggregate score
- Convert the cif file to pdb format
- Save the pdb file to the output directory

Args:
    input_dir: Path to the input directory containing the Chai-1 predictions
    output_dir: Path to the output directory for the PDB files

Writes .pdb files to the output directory.

Example:
    python chai_to_pdb.py --input /scratch/ymeng/pinderMaSIF/chai/pred/chai__2o1k__B2_P04512-L --pdb /scratch/ymeng/pinderMaSIF/chai/pdb/chai__2o1k__B2_P04512-L.pdb

"""

import argparse
import json
import sys
from pathlib import Path

from Bio.PDB import MMCIFParser, PDBIO


def get_best_model_cif_path(input_dir: Path) -> Path:
    """
    Read ranking_debug.json and return the path to the best model's CIF file.

    Args:
        input_dir: Path to the directory containing Chai-1 predictions

    Returns:
        Path to the CIF file with the highest aggregate score
    """
    ranking_file = input_dir / "ranking_debug.json"
    if not ranking_file.exists():
        raise FileNotFoundError(f"ranking_debug.json not found in {input_dir}")

    with open(ranking_file, "r") as f:
        ranking_data = json.load(f)

    # The 'order' field lists models from best to worst
    best_model = ranking_data["order"][0]  # e.g., "model_1"

    # Extract model index and construct CIF filename
    # "model_X" -> "pred.model_idx_X.cif"
    model_idx = best_model.split("_")[1]
    cif_filename = f"pred.model_idx_{model_idx}.cif"

    return input_dir / cif_filename


def convert_cif_to_pdb(cif_path: str, pdb_path: str) -> None:
    """
    Convert a CIF file to PDB format.

    Args:
        cif_path: Path to the input .cif file
        pdb_path: Path to the output .pdb file
    """
    cif_path = Path(cif_path)
    pdb_path = Path(pdb_path)

    if not cif_path.exists():
        raise FileNotFoundError(f"Input CIF file not found: {cif_path}")

    # Create output directory if it doesn't exist
    pdb_path.parent.mkdir(parents=True, exist_ok=True)

    # Parse the CIF file
    parser = MMCIFParser(QUIET=True)
    structure_id = cif_path.stem
    structure = parser.get_structure(structure_id, str(cif_path))

    # Write to PDB format
    io = PDBIO()
    io.set_structure(structure)
    io.save(str(pdb_path))

    print(f"Successfully converted {cif_path} to {pdb_path}")


def main():
    parser = argparse.ArgumentParser(
        description="Convert Chai-1 predictions to PDB format, selecting the best model."
    )
    parser.add_argument(
        "--input",
        type=Path,
        required=True,
        help="Path to the input directory containing Chai-1 predictions",
    )
    parser.add_argument(
        "--pdb",
        type=Path,
        required=True,
        help="Path to the output .pdb file",
    )

    args = parser.parse_args()

    try:
        # Find the best model CIF file
        best_cif_path = get_best_model_cif_path(args.input)
        print(f"Best model CIF: {best_cif_path}")

        # Convert to PDB
        convert_cif_to_pdb(best_cif_path, args.pdb)
    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
