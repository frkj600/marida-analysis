#!/bin/bash
# Runs unet_fine_tuned.ipynb (all U-Net and UNet++ fine-tuning experiments) as an MSI batch job on one GPU (GPU only: the notebook stops if no GPU is visible).
# Submit with:  sbatch --account=csci8523 run_unet_fine_tuned.sbatch
# If the job stops (time limit or error), submit it again: finished seeds are skipped and an
# unfinished seed continues from its last finished epoch.
# GPU partition: check which ones you can use with   sinfo -o "%P %G %l" | grep -i gpu
#SBATCH --job-name=marida_unet_ft
#SBATCH --time=12:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=64G
#SBATCH --gres=gpu:1
#SBATCH --partition=msigpu
#SBATCH --account=csci8523
#SBATCH --output=unet_fine_tuned_%j.log

set -euo pipefail
cd /projects/standard/csci8523/shared/anjum029

module load conda
eval "$(conda shell.bash hook)"
conda activate marida

echo "Started $(date) on $(hostname) with ${SLURM_CPUS_PER_TASK} cores"
nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv || true
python -c "import torch; print('torch', torch.__version__, '| CUDA available:', torch.cuda.is_available())" \
    || { echo "torch is not installed in the marida env: run  conda activate marida; pip install torch --index-url https://download.pytorch.org/whl/cu126"; exit 1; }

# Put the CUDA/cuDNN libraries that come with torch (site-packages/nvidia/*/lib) on the library path,
# so cuDNN can find its sub-libraries (e.g. libcudnn_graph.so.9).
NVIDIA_LIBS=$(python -c "
import glob, os, nvidia
roots = [p for p in nvidia.__path__]
print(':'.join(sorted({d for r in roots for d in glob.glob(os.path.join(r, '*', 'lib'))})))" 2>/dev/null || true)
if [ -n "$NVIDIA_LIBS" ]; then
    export LD_LIBRARY_PATH="${NVIDIA_LIBS}:${LD_LIBRARY_PATH:-}"
    echo "Added torch's NVIDIA libraries to LD_LIBRARY_PATH"
fi

# GPU self-test in a separate process (a cuDNN load failure aborts the process, so it cannot be caught inside the notebook).
GPU_TEST="import torch, torch.nn as nn
m = nn.Sequential(nn.Conv2d(11, 16, 3, padding=1), nn.BatchNorm2d(16)).cuda()
y = m(torch.randn(5, 11, 256, 256, device='cuda')); y.mean().backward(); torch.cuda.synchronize()
print('GPU test ok:', torch.cuda.get_device_name(0), '| cudnn enabled:', torch.backends.cudnn.enabled, '| cudnn', torch.backends.cudnn.version())"
if python -c "$GPU_TEST"; then
    echo "cuDNN test ok: training with cuDNN on the GPU"
elif UNET_DISABLE_CUDNN=1 python -c "import torch; torch.backends.cudnn.enabled = False
$GPU_TEST"; then
    export UNET_DISABLE_CUDNN=1
    echo "WARNING: cuDNN could not be loaded on this node. Training on the GPU WITHOUT cuDNN (slower, same results)."
else
    echo "ERROR: the GPU test failed even without cuDNN. Check the torch install (see the messages above)."
    exit 1
fi

jupyter nbconvert --to notebook --execute unet_fine_tuned.ipynb \
    --output unet_fine_tuned_run.ipynb \
    --ExecutePreprocessor.timeout=-1 \
    --ExecutePreprocessor.kernel_name=marida
echo "Finished $(date)"
