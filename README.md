# Marine debris detection on MARIDA (Sentinel-2)

Course project for CSCI 8523. We reproduce the Random Forest and U-Net baselines of the MARIDA benchmark and add boosted tree models (XGBoost, LightGBM) and a second network (UNet++). We then study class weights, decision thresholds, feature sets, single-band ablation and the sources of false positives.

**Paper:** Kikaki et al., "MARIDA: A benchmark for Marine Debris detection from Sentinel-2 remote sensing data", *PLOS ONE* 17(1), 2022.

Full results and explanations are in [MARIDA_results.md](MARIDA_results.md).

## Main results (test set, mean of 5 seeds)

Of the 194,863 labelled test pixels, only 381 (0.2%) are marine debris.

| Model | Features | Debris IoU | False alarms | Mean IoU |
|---|---|---|---|---|
| *Paper RF* | 25 | *0.65* | – | *0.69* |
| RF (paper settings) | 25 | 0.594 | 225 | 0.681 |
| RF tuned (threshold) | 25 | 0.669 | 121 | 0.687 |
| **XGBoost final** | 25 | 0.665 | **81** | **0.692** |
| LightGBM final | 19 | **0.675** | 94 | 0.609 |
| *Paper U-Net* | 11 | *0.33* | – | *0.57* |
| U-Net baseline | 11 | 0.279 | 621 | 0.540 |
| UNet++ baseline | 11 | 0.244 | 681 | 0.533 |
| U-Net fine-tuned | 19 | 0.503 | 193 | 0.630 |
| UNet++ fine-tuned | 19 | 0.496 | 261 | 0.637 |

**Key findings**
- The paper's strong class weights (debris 79× Sediment-Laden Water) make boosting over-predict debris. Softer weights (α = 0.5 or 0) and a validation-tuned debris threshold fix this.
- With the same tuned threshold, RF ties with the boosting models on debris IoU. XGBoost on 25 features is best overall, with the fewest false alarms and the best mean IoU.
- Spectral indices help every model. The near-infrared band B8 is essential.
- The networks reproduce the paper but stay below the tree models on debris. Adding spectral indices as input nearly doubles their debris IoU.
- Most remaining false alarms come from marine water and ships.

## Feature sets

| Name | Features |
|---|---|
| SS | 11 Sentinel-2 bands |
| SS_SI | + 8 spectral indices (NDVI, FAI, FDI, SI, NDWI, NRD, NDMI, BSI) = 19 |
| SS_SI_GLCM | + 6 GLCM texture features (13 × 13 window) = 25 |

## Data

- MARIDA: 1,381 patches of 256 × 256 pixels with train, validation and test splits. Only labelled pixels are used. Classes 12–15 are merged into Marine Water, which gives 11 classes.
- On MSI the data is in `/projects/standard/csci8523/shared/marida` (`patches/`, `splits/`).

## Setup (UMN MSI)

```bash
module load conda
conda activate marida
# The networks also need a GPU build of torch:
pip install torch --index-url https://download.pytorch.org/whl/cu126
```

Before running anything, set `DATA_DIR` and `PROJECT_DIR` in each notebook's settings cell to your own folders.

## How to run

Each notebook has an sbatch script. Submit it from the project folder with the course account:

```bash
sbatch --account=csci8523 run_xgb_final.sbatch
```

Every job saves its progress. If it hits the time limit, submit it again, and finished runs are skipped. The executed notebook is saved as `<name>_run.ipynb`.

**Order**

1. `rf_all_3_models.ipynb` and `rf_all_3_models_remaining_4_seeds.ipynb`: RF reproduction, 5 seeds. This also builds the feature cache in `~/marida_rf_reproduction`, which the tree notebooks reuse.
2. `xgb_final.ipynb` (`run_xgb_final.sbatch`) and `lgbm_final.ipynb` (`run_lgbm_final.sbatch`): baselines, tuned final models, RF tuned and feature importance.
3. `final_comparison.ipynb` (`run_final_comparison.sbatch`): master table and plots. It trains nothing.
4. `band_ablation.ipynb` (`run_band_ablation.sbatch`): removes one band at a time.
5. `unet_final.ipynb` and `unetpp_final.ipynb` (`run_unet_final.sbatch`, `run_unetpp_final.sbatch`): network baselines. They need a GPU.
6. `unet_fine_tuned.ipynb` (`run_unet_fine_tuned.sbatch`): network experiments (11 or 19 channels × class-weight strength × decision rule). It needs a GPU and the baselines from step 5.
7. `unet_comparison.ipynb` (`run_unet_comparison.sbatch`): compares all networks with the paper and the tree models. It runs without a GPU.

## Files

| File | Results folder | Purpose |
|---|---|---|
| `rf_all_3_models*.ipynb` | `~/marida_rf_reproduction/paper` | RF reproduction and feature cache |
| `xgb_final.ipynb` | `results/final_xgb/` | XGBoost baseline and final, RF tuned, feature importance |
| `lgbm_final.ipynb` | `results/final_lgbm/` | LightGBM baseline and final, feature importance |
| `final_comparison.ipynb` | `results/final_comparison/` | Master table and plots |
| `band_ablation.ipynb` | `results/band_ablation/` | Single-band ablation |
| `unet_final.ipynb` | `results/unet/` | U-Net baseline |
| `unetpp_final.ipynb` | `results/unetpp/` | UNet++ baseline |
| `unet_fine_tuned.ipynb` | `results/unet_fine_tuned/` | Fine-tuned U-Net and UNet++ |
| `unet_comparison.ipynb` | `results/unet_comparison/` | Network comparison |
| `plot_xgboost_overall.py` | `results/final_comparison/` | Overall XGBoost plots |
| `tools/build_net_experiments.py` | – | Generates `unet_fine_tuned.ipynb` and `unet_comparison.ipynb` |
| `tools/test_nb.py` | – | Runs a notebook locally on a small fake MARIDA dataset |
| `MARIDA_results.md` | – | Full results, methods and limitations |

Older notebooks (`UNet.ipynb`, `xgb_improve.ipynb`, `lgbm_improve.ipynb`, `xgb_all_3_models_old.ipynb`) are earlier versions, kept for reference only.

## Evaluation

- **Main metric:** debris IoU = TP / (TP + FP + FN). We also report precision, recall, false alarms, F1 and mean IoU over the 11 classes.
- **Seeds:** every model is trained with seeds 0, 1, 2, 3 and 5, and results are reported as mean ± standard deviation.
- **Model selection:** all settings (class-weight strength, tree size, decision rule and threshold) are chosen on validation with the score (debris IoU + mean IoU) / 2. The test set is used once, at the end.
