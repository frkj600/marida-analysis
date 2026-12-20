# Making Waves with Waste: Identifying Marine Plastics in Oceans

### CSCI 8523 – Final Project
University of Minnesota Twin Cities | Fall 2026

## Team Members

- Farhana Anjum
- Saanvi Surve
- Hui Qin Rochelle Kwang

## Project Overview

This project focuses on detecting floating marine debris using Sentinel-2 satellite imagery from the MARIDA dataset. Marine debris detection is challenging due to severe class imbalance, limited labelled data and spectral similarities between debris and other marine materials.

We reproduced the Random Forest and U-Net baselines from the original MARIDA paper and extended the experiments by implementing additional machine learning and deep learning models. We investigated how feature engineering, class weighting and decision threshold tuning affect model performance.

## Dataset

We used the Marine Debris Archive (MARIDA) dataset, which consists of 1,381 Sentinel-2 image patches of size 256 × 256 pixels. Only labelled pixels are used, and classes 12–15 are merged into Marine Water, which gives 11 classes. The official dataset splits were maintained throughout the experiments.

| Split | Patches | Labelled Pixels | Debris Pixels |
|-------|---------|-----------------|---------------|
| Training | 694 | 429,412 | 1,943 |
| Validation | 328 | 213,102 | 1,075 |
| Testing | 359 | 194,863 | 381 |
| Total | 1,381 | 837,377 | 3,399 |

The MARIDA images are **not included** in this repository. Download them from https://marine-debris.github.io/.

## Models Implemented

- Random Forest (RF)
- XGBoost
- LightGBM
- U-Net
- U-Net++

## Feature Engineering

We experimented with three different feature sets.

| Feature Set | Description | Total Features |
|-------------|-------------|----------------|
| SS | Sentinel-2 spectral bands | 11 |
| SS + SI | Spectral bands and spectral indices | 19 |
| SS + SI + GLCM | Spectral bands, spectral indices and texture features | 25 |

The spectral indices include NDVI, NDWI, NDMI, FAI, FDI, SI, NRD and BSI.

The GLCM texture features include contrast, dissimilarity, homogeneity, energy, correlation and angular second moment, computed over a 13 × 13 window.

## Experiments Performed

- Reproduction of the original MARIDA baselines
- Comparison of tree-based and deep learning models
- Hyperparameter tuning
- Class weighting and soft weighting
- Decision threshold tuning
- Feature set ablation study
- Individual spectral band ablation study
- Feature importance analysis
- Confusion matrix analysis
- False-positive analysis
- Evaluation across annotation confidence levels

## Evaluation Metrics

- Intersection over Union (IoU)
- Mean Intersection over Union (mIoU)
- Precision
- Recall / Class Pixel Accuracy
- F1 Score
- False Positives

All final model configurations were evaluated using five random seeds (0, 1, 2, 3 and 5), and results are reported as the mean. All settings (class-weight strength, tree size, decision rule and threshold) were chosen on the validation set; the test set was used once, at the end.

## Final Results

The following table summarizes the performance of the selected model configurations on the test set, averaged across five random seeds.

| Model | Features | Debris IoU | Precision | Recall | False Positives | mIoU |
|-------|----------|------------|-----------|--------|-----------------|------|
| Random Forest (tuned threshold) | 25 | 0.669 | 0.735 | **0.882** | 121 | 0.687 |
| XGBoost | 25 | 0.665 | **0.792** | 0.806 | **81** | **0.692** |
| LightGBM | 19 | **0.675** | 0.773 | 0.841 | 94 | 0.609 |
| U-Net (fine-tuned) | 19 | 0.503 | 0.606 | 0.755 | 193 | 0.630 |
| U-Net++ (fine-tuned) | 19 | 0.496 | 0.558 | 0.821 | 261 | 0.637 |

For reference, the paper reports a debris IoU of 0.65 for its RF and 0.33 for its U-Net. Our U-Net and U-Net++ baselines on 11 bands reached 0.279 and 0.244.

## Key Findings

- LightGBM achieved the highest debris IoU of 0.675 among the selected models.
- XGBoost achieved the highest precision and the fewest false positives.
- Random Forest achieved the highest recall among the selected configurations.
- Spectral indices improved debris detection across all five model families.
- Adding texture features did not consistently improve debris detection.
- Decision threshold tuning substantially improved the performance of several models.
- The near-infrared band B8 was particularly important for marine debris detection.
- Marine water, ships and natural organic material were common sources of false positives.

## Repository Layout

```
marida-analysis/
├── models/                      notebooks (executed versions, with outputs)
├── results/                     tables, plots and settings produced by each notebook
├── msi-batch-runs/batches/      sbatch scripts used to run the notebooks on MSI
├── splits.zip                   train / validation / test patch lists
└── marida_rf_reproduction.zip   RF reproduction results
```

## Notebooks

| Notebook | Results folder | Description |
|---|---|---|
| `rf_all_3_models.ipynb` | `marida_rf_reproduction.zip` | Random Forest baseline reproduction |
| `rf_all_3_models_remaining_4_seeds.ipynb` | `marida_rf_reproduction.zip` | Random Forest experiments across additional seeds |
| `xgb_all_3_models.ipynb` | `results/xgb/` | Initial XGBoost experiments |
| `xgb_final_run.ipynb` | `results/final_xgb/` | XGBoost tuning, final evaluation and Random Forest threshold tuning |
| `lgbm_final_run.ipynb` | `results/final_lgbm/` | LightGBM tuning and final evaluation |
| `final_comparison.ipynb` | `results/final_comparison/` | Comparison of tree-based models |
| `band_ablation_run.ipynb` | `results/band_ablation/` | Individual spectral band removal experiments |
| `unet_final_run.ipynb` | `results/unet/` | U-Net baseline experiments |
| `unetpp_final_run.ipynb` | `results/unetpp/` | U-Net++ baseline experiments |
| `unet_fine_tuned_run.ipynb` | `results/unet_fine_tuned/` | U-Net and U-Net++ fine-tuning |
| `unet_comparison.ipynb` | `results/unet_comparison/` | Neural network model comparison |
| `MARIDA_5_models_MSI.ipynb` | `results/MARIDA_confusion_49ksspoy.zip` | Final test confusion matrices for the five main models |

`results/xgb_improve/` and `results/lgbm_improve/` hold earlier intermediate runs, kept for reference.

## Paths: Where Data Is Read and Results Are Saved

Every notebook sets its paths in the **first code cell (settings)**:

| Setting | Our value on MSI | Meaning |
|---|---|---|
| `DATA_DIR` | `/projects/standard/csci8523/shared/marida` | The MARIDA dataset (read only) |
| `PROJECT_DIR` | our project folder on MSI | A writable folder; results go to `PROJECT_DIR/results/<name>/` |
| `RF_DIR` | `~/marida_rf_reproduction` | RF results and the feature cache that the tree notebooks reuse |
| `ROOT` (only `MARIDA_5_models_MSI.ipynb`) | `PROJECT_DIR/results` | Where it reads the saved results |

`DATA_DIR` must have the standard MARIDA layout:

```
DATA_DIR/
├── splits/    train_X.txt, val_X.txt, test_X.txt   (patch names, as in splits.zip)
└── patches/   <scene>/<patch>.tif        11-band image
               <scene>/<patch>_cl.tif     class labels
               <scene>/<patch>_conf.tif   annotation confidence
```

**How results are saved**

| Notebook | Saved to |
|---|---|
| RF | `RF_DIR/paper/` (results) and `RF_DIR/features/` (feature cache) |
| XGBoost final, LightGBM final | `PROJECT_DIR/results/final_xgb/`, `.../final_lgbm/` |
| Initial XGBoost | `PROJECT_DIR/results/xgb/` |
| Final comparison, band ablation | `.../final_comparison/`, `.../band_ablation/` |
| U-Net, U-Net++, fine-tuned, comparison | `.../unet/`, `.../unetpp/`, `.../unet_fine_tuned/`, `.../unet_comparison/` |

- Each run writes per-seed files: `<MODEL>_seed<N>_test_metrics.csv`, `_test_confusion.csv` and `_test_pred.npy`. The networks also save checkpoints in `checkpoints/` and training histories.
- Summary tables, plots and `settings.json` are written to the same folder.
- With `SANITY_RUN = True`, a notebook runs a quick check on a small sample and writes to a `sanity/` subfolder, so the real results are untouched.
- The `results/` folder in this repository is a copy of `PROJECT_DIR/results/` from MSI. `marida_rf_reproduction.zip` is a copy of `RF_DIR`, without the feature cache.

## Requirements

The experiments were conducted using Python and Jupyter Notebooks on the Minnesota Supercomputing Institute (MSI) computing cluster.

The main libraries used include:

- NumPy
- Matplotlib
- Scikit-learn
- Scikit-image
- Rasterio
- XGBoost
- LightGBM
- PyTorch (CUDA build, for the networks)

## How to Run

1. Download the MARIDA dataset from the official dataset website.
2. Clone or download this repository.
3. Install the required Python libraries.
4. Set `DATA_DIR`, `PROJECT_DIR` and `RF_DIR` in each notebook's settings cell, and the `cd` path in each sbatch script, to your own folders.
5. Run the notebooks in this order:
   1. Random Forest (builds the feature cache that the tree notebooks reuse)
   2. XGBoost and LightGBM
   3. Final comparison and band ablation
   4. U-Net and U-Net++ baselines
   5. Fine-tuned networks
   6. Network comparison

On MSI, each notebook was run with its sbatch script, for example `sbatch --account=csci8523 msi-batch-runs/batches/run_xgb_final.sbatch`. Each notebook saves its progress and skips finished runs when it is run again. GPU access is needed to train the deep learning models.

## References

1. Kikaki K, Kakogeorgiou I, Mikeli P, Raitsos DE, Karantzalos K (2022). MARIDA: A benchmark for Marine Debris detection from Sentinel-2 remote sensing data. PLOS ONE 17(1): e0262247.
   https://doi.org/10.1371/journal.pone.0262247

2. MARIDA Dataset and Project Website.
   https://marine-debris.github.io/
