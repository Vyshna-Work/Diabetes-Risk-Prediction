# ==============================================================================
# Script: 04_diagnostic_plots.R
# Project: Diabetes Risk Prediction (Semester 3 | Data Dynamics)
# Purpose: Check how many trees the Random Forest needs (OOB error curve)
#          and which features matter most (variable importance).
# Requires: run 01_baseline_and_rf_evaluation.R first (needs rf_mod).
# ==============================================================================

library(randomForest)

# 1. OOB error at 100, 200, 300, 400 and 500 trees ------------------------------
# OOB (out-of-bag) error = error on the training rows each tree did NOT see.
# If the error stops changing between 300, 400 and 500 trees, 500 is enough.
oob <- rf_mod$err.rate[, "OOB"]
cat("\n=== OOB ERROR BY NUMBER OF TREES (%) ===\n")
print(round(oob[c(100, 200, 300, 400, 500)] * 100, 2))

png("oob_error_plot.png", width = 900, height = 550)
plot(rf_mod, main = "Random Forest error as trees are added")
legend("topright", colnames(rf_mod$err.rate),
       col = 1:ncol(rf_mod$err.rate), lty = 1:ncol(rf_mod$err.rate), cex = 0.9)
abline(v = c(300, 400, 500), lty = 3, col = "grey40")
dev.off()

# 2. Variable importance (Mean Decrease Gini) -----------------------------------
importance_tbl <- importance(rf_mod)[, "MeanDecreaseGini", drop = FALSE]
importance_tbl <- importance_tbl[order(-importance_tbl[, 1]), , drop = FALSE]
cat("\n=== VARIABLE IMPORTANCE (MEAN DECREASE GINI) ===\n")
print(round(importance_tbl, 1))

png("variable_importance_gini.png", width = 900, height = 650)
varImpPlot(rf_mod, type = 2, main = "Variable importance (Mean Decrease Gini)")
dev.off()

cat("\nCharts saved: oob_error_plot.png, variable_importance_gini.png\n")
