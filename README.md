# Diabetes Risk Prediction

Solo project for Semester 3 – Data Dynamics.

This project predicts whether a patient has **Low, Moderate or High** diabetes risk, and compares a simple, interpretable model (multinomial logistic regression) with a more complex one (Random Forest), to see whether the extra complexity is worth it.

## Dataset

- **Source:** "Diabetes Risk Prediction" by Mansi Aggarwal, Kaggle (licence: CC0 Public Domain)
- **Size:** 15,000 patients, 19 columns (age, BMI, blood sugar, HbA1c, blood pressure, lifestyle and demographic information)
- **Target:** `diabetes_risk` (Low 60%, Moderate 25%, High 15%)
- **Important:** the dataset is **synthetic** (computer-generated). The results show how the methods work, but they cannot be used to make claims about real patients.

## Scripts

Run the scripts in number order. Each script reads `drpDataset.csv` from the same folder.

- `00_eda.R`: exploratory data analysis (missing values, class balance, age groups, correlations)

## Main findings so far (EDA)

- **Missing values** in three columns: alcohol consumption (25.25%), smoking status (3.15%) and income bracket (3.09%). Chi-square tests showed no link between missingness and risk level, so missing values are kept as a separate "Unknown" category instead of deleting patients.
- Alcohol answers are missing much more often for women (41%) than for men (10%).
- **Strong correlations:** fasting blood sugar vs HbA1c (r = 0.91) and BMI vs waist circumference (r = 0.94). One feature from each pair is removed from the logistic regression baseline.
- **Age matters:** the share of High-risk patients rises from 4.1% (under 30) to 32.8% (over 60).

## How to run

1. Install R and RStudio.
2. Install the packages once:
   `install.packages(c("tidyverse", "randomForest", "nnet"))`
3. Put the scripts and `drpDataset.csv` in the same folder and set it as the working directory.
4. Open a script and run it with **Ctrl + Shift + Enter**.

## Charts

- `eda_class_balance.png`: number of patients per risk level
- `eda_risk_by_age_group.png`: risk level by age group
- `eda_correlation_heatmap.png`: correlations between numeric features

