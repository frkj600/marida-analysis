#!/bin/bash
# Runs unet_comparison.ipynb as an MSI batch job (no browser session needed).
# Submit with:  sbatch run_unet_comparison.sbatch
# If the job stops (time limit or error), submit it again: finished runs are skipped.
#SBATCH --job-name=marida_unet_comparison
#SBATCH --time=01:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --partition=msismall
#SBATCH --account=csci8523
#SBATCH --output=unet_comparison_%j.log

set -euo pipefail
cd /projects/standard/csci8523/shared/anjum029

module load conda
eval "$(conda shell.bash hook)"
conda activate marida

echo "Started $(date) on $(hostname) with ${SLURM_CPUS_PER_TASK} cores"
jupyter nbconvert --to notebook --execute unet_comparison.ipynb \
    --output unet_comparison_run.ipynb \
    --ExecutePreprocessor.timeout=-1 \
    --ExecutePreprocessor.kernel_name=marida
echo "Finished $(date)"
