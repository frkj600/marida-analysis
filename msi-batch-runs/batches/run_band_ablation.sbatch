#!/bin/bash
# Runs band_ablation.ipynb as an MSI batch job (no browser session needed).
# Submit with:  sbatch run_band_ablation.sbatch
# If the job stops (time limit or error), submit it again: finished runs are skipped.
#SBATCH --job-name=marida_band_ablation
#SBATCH --time=03:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --mem=32G
#SBATCH --partition=msismall
#SBATCH --account=csci8523
#SBATCH --output=band_ablation_%j.log

set -euo pipefail
cd /projects/standard/csci8523/shared/anjum029

module load conda
eval "$(conda shell.bash hook)"
conda activate marida

echo "Started $(date) on $(hostname) with ${SLURM_CPUS_PER_TASK} cores"
jupyter nbconvert --to notebook --execute band_ablation.ipynb \
    --output band_ablation_run.ipynb \
    --ExecutePreprocessor.timeout=-1 \
    --ExecutePreprocessor.kernel_name=marida
echo "Finished $(date)"
