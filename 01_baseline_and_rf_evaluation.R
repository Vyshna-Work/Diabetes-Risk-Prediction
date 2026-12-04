# ==============================================================================
# Script: 01_baseline_and_rf_evaluation.R
# Project: Diabetes Risk Prediction (Semester 3 | Data Dynamics)
# Purpose: Data prep, stratified 80/20 split, pruned multinomial baseline,
#          500-tree Random Forest, and evaluation on the test set
#          (confusion matrix, accuracy, precision and recall per class).
# ==============================================================================

# Install packages once if needed:
# install.packages(c("tidyverse", "randomForest", "nnet"))

library(tidyverse)
library(randomForest)
library(nnet)

# 1. Load dataset ---------------------------------------------------------------
df <- read_csv("drpDataset.csv")

# 2. Clean and feature engineering ----------------------------------------------
clean_data <- df %>%
  select(-patient_id) %>%                      # ID is only a label, not a feature
  replace_na(list(
    smoking_status      = "Unknown",
    alcohol_consumption = "Unknown",
    income_bracket      = "Unknown"
  )) %>%
  mutate(
    across(where(is.character), as.factor),
    diabetes_risk = factor(diabetes_risk, levels = c("Low", "Moderate", "High"),
                           ordered = TRUE),
    age_group     = cut(age, breaks = c(0, 29, 45, 60, Inf),
                        labels = c("<30", "30-45", "46-60", "60+"))
  )

# 3. Stratified 80/20 train/test split (seed 42) --------------------------------
set.seed(42)
train_indices <- clean_data %>%
  mutate(row_id = row_number()) %>%
  group_by(diabetes_risk) %>%
  slice_sample(prop = 0.8) %>%
  pull(row_id)

train_data <- clean_data[train_indices, ]
test_data  <- clean_data[-train_indices, ]

cat("Training rows:", nrow(train_data), " Test rows:", nrow(test_data), "\n")

# Helper: print confusion matrix, accuracy, precision and recall ----------------
# Precision = of the patients PREDICTED as a class, how many really were that class
# Recall    = of the patients who REALLY were a class, how many the model found
evaluate_model <- function(predicted, actual, model_name) {
  tbl       <- table(Predicted = predicted, Actual = actual)
  accuracy  <- sum(diag(tbl)) / sum(tbl)
  precision <- diag(tbl) / rowSums(tbl)
  recall    <- diag(tbl) / colSums(tbl)
  
  cat("\n=====", model_name, "=====\n")
  print(tbl)
  cat("\nOverall accuracy:", round(accuracy * 100, 2), "%\n\n")
  print(data.frame(
    Precision_pct = round(precision * 100, 2),
    Recall_pct    = round(recall * 100, 2)
  ))
}

# 4. Pruned baseline: multinomial logistic regression ---------------------------
# Dropped: fasting_blood_sugar (r = 0.91 with HbA1c),
#          waist_circumference_cm (r = 0.94 with BMI),
#          age_group (same information as age)
baseline_mod <- multinom(
  diabetes_risk ~ . - fasting_blood_sugar - waist_circumference_cm - age_group,
  data  = train_data,
  trace = FALSE
)
base_preds <- predict(baseline_mod, newdata = test_data)
evaluate_model(base_preds, test_data$diabetes_risk, "BASELINE (LOGISTIC REGRESSION)")

# 5. Random Forest: 500 trees, mtry = 4 ------------------------------------------
# Keeps all features except age_group (same information as age)
set.seed(42)
rf_mod <- randomForest(
  diabetes_risk ~ . - age_group,
  data       = train_data,
  ntree      = 500,
  mtry       = 4,
  importance = TRUE
)
rf_preds <- predict(rf_mod, newdata = test_data)
evaluate_model(rf_preds, test_data$diabetes_risk, "RANDOM FOREST (500 TREES)")