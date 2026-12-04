# ==============================================================================
# Script: 00_eda.R
# Project: Diabetes Risk Prediction (Semester 3 | Data Dynamics)
# Purpose: Exploratory data analysis before modelling:
#          missing values, class balance, risk by age group, correlations.
#          Charts are saved as PNG files in the working directory.
# ==============================================================================

# Install packages once if needed:
# install.packages("tidyverse")

library(tidyverse)

# 1. Load dataset ---------------------------------------------------------------
df <- read_csv("drpDataset.csv", show_col_types = FALSE)

cat("Rows:", nrow(df), " Columns:", ncol(df), "\n")
cat("Duplicate patient IDs:", sum(duplicated(df$patient_id)), "\n")

# 2. Missing values -------------------------------------------------------------
missing_summary <- df %>%
  summarise(across(everything(), ~ sum(is.na(.)))) %>%
  pivot_longer(everything(), names_to = "column", values_to = "n_missing") %>%
  mutate(pct_missing = round(100 * n_missing / nrow(df), 2)) %>%
  filter(n_missing > 0)

cat("\n=== MISSING VALUES ===\n")
print(missing_summary)

# Is missingness linked to the risk level? (chi-square test, p > 0.05 = no link)
cat("\n=== IS MISSINGNESS LINKED TO RISK LEVEL? ===\n")
for (col in missing_summary$column) {
  test <- chisq.test(table(is.na(df[[col]]), df$diabetes_risk))
  cat(col, ": p-value =", round(test$p.value, 3), "\n")
}

# Alcohol: share missing by gender
cat("\n=== ALCOHOL MISSING BY GENDER (%) ===\n")
df %>%
  group_by(gender) %>%
  summarise(pct_alcohol_missing = round(100 * mean(is.na(alcohol_consumption)), 1)) %>%
  print()

# 3. Class balance --------------------------------------------------------------
df <- df %>%
  mutate(diabetes_risk = factor(diabetes_risk, levels = c("Low", "Moderate", "High")))

cat("\n=== CLASS BALANCE ===\n")
df %>%
  count(diabetes_risk) %>%
  mutate(pct = round(100 * n / sum(n), 1)) %>%
  print()

p_balance <- ggplot(df, aes(x = diabetes_risk, fill = diabetes_risk)) +
  geom_bar() +
  labs(title = "Number of patients per risk level", x = "Risk level", y = "Patients") +
  theme_minimal() +
  theme(legend.position = "none")
ggsave("eda_class_balance.png", p_balance, width = 6, height = 4)

# 4. Risk by age group ----------------------------------------------------------
df <- df %>%
  mutate(age_group = cut(age, breaks = c(0, 29, 45, 60, Inf),
                         labels = c("<30", "30-45", "46-60", "60+")))

cat("\n=== RISK LEVEL BY AGE GROUP (% of each age group) ===\n")
df %>%
  count(age_group, diabetes_risk) %>%
  group_by(age_group) %>%
  mutate(pct = round(100 * n / sum(n), 1)) %>%
  select(-n) %>%
  pivot_wider(names_from = diabetes_risk, values_from = pct) %>%
  print()

p_age <- ggplot(df, aes(x = age_group, fill = diabetes_risk)) +
  geom_bar(position = "fill") +
  scale_y_continuous(labels = scales::percent) +
  labs(title = "Risk level by age group", x = "Age group", y = "Share of patients",
       fill = "Risk level") +
  theme_minimal()
ggsave("eda_risk_by_age_group.png", p_age, width = 6, height = 4)

# 5. Key clinical values by risk level ------------------------------------------
cat("\n=== AVERAGE CLINICAL VALUES BY RISK LEVEL ===\n")
df %>%
  group_by(diabetes_risk) %>%
  summarise(across(c(fasting_blood_sugar, hba1c_level, bmi, age), ~ round(mean(.), 1))) %>%
  print()

# 6. Correlation between numeric features ---------------------------------------
cor_matrix <- df %>%
  select(where(is.numeric), -patient_id) %>%
  cor()

cat("\n=== STRONGLY CORRELATED PAIRS (|r| > 0.7) ===\n")
cor_pairs <- as.data.frame(as.table(cor_matrix)) %>%
  filter(as.character(Var1) < as.character(Var2), abs(Freq) > 0.7) %>%
  rename(feature_1 = Var1, feature_2 = Var2, r = Freq) %>%
  mutate(r = round(r, 2))
print(cor_pairs)

p_cor <- as.data.frame(as.table(cor_matrix)) %>%
  ggplot(aes(x = Var1, y = Var2, fill = Freq)) +
  geom_tile() +
  geom_text(aes(label = round(Freq, 2)), size = 2.5) +
  scale_fill_gradient2(low = "steelblue", mid = "white", high = "firebrick",
                       limits = c(-1, 1)) +
  labs(title = "Correlation between numeric features", x = NULL, y = NULL, fill = "r") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("eda_correlation_heatmap.png", p_cor, width = 8, height = 7)

cat("\nCharts saved: eda_class_balance.png, eda_risk_by_age_group.png,",
    "eda_correlation_heatmap.png\n")

