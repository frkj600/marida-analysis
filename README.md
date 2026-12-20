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

We used the Marine Debris Archive (MARIDA) dataset, which consists of 1,381 Sentinel-2 image patches of size 256 × 256 pixels.

The official dataset splits were maintained throughout the experiments.

| Split | Patches | Labelled Pixels | Debris Pixels |
|-------|---------|-----------------|---------------|
| Training | 694 | 429,412 | 1,943 |
| Validation | 328 | 213,102 | 1,075 |
| Testing | 359 | 194,863 | 381 |
| Total | 1,381 | 837,377 | 3,399 |

Dataset: https://marine-debris.github.io/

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

The GLCM texture features include contrast, dissimilarity, homogeneity, energy, correlation and angular second moment.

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

All final model configurations were evaluated using five random seeds (0, 1, 2, 3 and 5).

## Final Results

The following table summarizes the performance of the selected model configurations on the test set, averaged across five random seeds.

| Model | Features | Debris IoU | Precision | Recall | False Positives | mIoU |
|-------|----------|------------|-----------|--------|-----------------|------|
| Random Forest | 25 | 0.669 | 0.735 | **0.882** | 121 | 0.687 |
| XGBoost | 25 | 0.665 | **0.792** | 0.806 | **81** | **0.692** |
| LightGBM | 19 | **0.675** | 0.773 | 0.841 | 94 | 0.609 |
| U-Net | 19 | 0.503 | 0.606 | 0.755 | 193 | 0.630 |
| U-Net++ | 19 | 0.496 | 0.558 | 0.821 | 261 | 0.637 |

## Key Findings

- LightGBM achieved the highest debris IoU of 0.675 among the selected models.
- XGBoost achieved the highest precision and the fewest false positives.
- Random Forest achieved the highest recall among the selected configurations.
- Spectral indices improved debris detection across all five model families.
- Adding texture features did not consistently improve debris detection.
- Decision threshold tuning significantly improved the performance of several models.
- The near-infrared band B8 was particularly important for marine debris detection.
- Marine water, ships and natural organic material were common sources of false positives.

## Notebooks

| Notebook | Description |
|----------|-------------|
| rf_all_3_models.ipynb | Random Forest baseline reproduction |
| rf_all_3_models_remaining_4_seeds.ipynb | Random Forest experiments across additional seeds |
| xgb_all_3_models.ipynb | Initial XGBoost experiments |
| xgb_final_run.ipynb | XGBoost tuning, final evaluation and Random Forest threshold tuning |
| lgbm_final_run.ipynb | LightGBM tuning and final evaluation |
| unet_final_run.ipynb | U-Net baseline experiments |
| unetpp_final_run.ipynb | U-Net++ baseline experiments |
| unet_fine_tuned_run.ipynb | U-Net and U-Net++ fine-tuning |
| band_ablation_run.ipynb | Individual spectral band removal experiments |
| final_comparison.ipynb | Comparison of tree-based models |
| unet_comparison.ipynb | Neural network model comparison |

## Requirements

The experiments were conducted using Python and Jupyter Notebooks on the Minnesota Supercomputing Institute (MSI) computing cluster.

The main libraries used include:

- NumPy
- Pandas
- Matplotlib
- Scikit-learn
- Scikit-image
- Rasterio
- XGBoost
- LightGBM
- PyTorch

## How to Run

1. Download the MARIDA dataset from the official dataset website.
2. Clone or download this repository.
3. Install the required Python libraries.
4. Update the dataset, cache and output directory paths in the notebooks according to your local environment.
5. Run the baseline and feature extraction notebooks.
6. Run the model training and tuning notebooks.
7. Run the comparison, ablation and evaluation notebooks after generating the required model outputs.

The notebooks were originally developed on MSI. Directory paths may need to be modified before running them on another system. GPU access is recommended for training the deep learning models.

## References

1. Kikaki K, Kakogeorgiou I, Mikeli P, Raitsos DE, Karantzalos K (2022). MARIDA: A benchmark for Marine Debris detection from Sentinel-2 remote sensing data. PLOS ONE 17(1): e0262247.
   https://doi.org/10.1371/journal.pone.0262247

2. MARIDA Dataset and Project Website.
   https://marine-debris.github.io/

