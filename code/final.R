# R Script: Medical Insurance Forecast by Linear Regression
# 計量經濟學期末報告 - 主分析腳本
# 請將工作目錄設為專案根目錄（即 final 資料夾）後執行

# Load necessary libraries
library(dplyr)
library(caret)
library(car)
library(ggplot2)
library(stats)
library(readxl)

# 路徑設定：以專案根目錄為基準
data_path <- file.path("data", "insurance.xlsx")
figures_dir <- "figures"
if (!dir.exists(figures_dir)) dir.create(figures_dir)

data <- read_excel(data_path)

# Rename columns for easier understanding
data <- data %>%
  rename(
    age = AGE_AT_END_REF_YR,
    sex = SEX_IDENT_CD,
    bmi = CLM_BMI_CD,
    children = KID_IDENT,
    smoker = SMOKE_IDENT_CD,
    region = REGION_CD,
    charges = CLM_PMT_AMT
  )

# Convert categorical variables to numeric
# Convert smoker and sex to binary variables
data <- data %>%
  mutate(
    smoker = ifelse(smoker == "yes", 1, 0),
    sex = ifelse(sex == "male", 1, 0)
  )

# Create separate binary columns for each region
data <- data %>%
  mutate(
    region_northwest = ifelse(region == "northwest", 1, 0),
    region_southeast = ifelse(region == "southeast", 1, 0),
    region_southwest = ifelse(region == "southwest", 1, 0)
  )

# Drop the original region column
data <- data %>% select(-c(region))

# Create separate binary columns for each number of children
data <- data %>%
  mutate(
    children_1 = ifelse(children == 1, 1, 0),
    children_2 = ifelse(children == 2, 1, 0),
    children_3 = ifelse(children == 3, 1, 0),
    children_4 = ifelse(children == 4, 1, 0),
    children_5 = ifelse(children == 5, 1, 0)
  )

# Drop the original children column
data <- data %>% select(-c(children))
data <- data %>% select(-c(BENE_ID))

# Normalize BMI and charges using Min-Max scaling
normalize <- function(x) {
  return((x - min(x)) / (max(x) - min(x)))
}
data$bmi <- normalize(data$bmi)
data$charges <- normalize(data$charges)

# Split data into training and testing sets
set.seed(123)
train_indices <- createDataPartition(data$charges, p = 0.7, list = FALSE)
train_data <- data[train_indices, ]
test_data <- data[-train_indices, ]

# Linear Regression Model
model <- lm(charges ~ ., data = train_data)
summary(model)

# Recursive Feature Elimination (RFE)
control <- rfeControl(functions = lmFuncs, method = "cv", number = 10)
predictors <- colnames(train_data)[!colnames(train_data) %in% "charges"]
set.seed(123)
rfe_results <- rfe(train_data[, predictors], train_data$charges, sizes = c(1:length(predictors)), rfeControl = control)
rfe_results

# Final model with selected features
selected_features <- predictors(rfe_results)
final_model <- lm(as.formula(paste("charges ~", paste(selected_features, collapse = "+"))), data = train_data)
summary(final_model)

### 定義函數以逐步刪除高p值或高VIF的變數
drop_high_p_vif <- function(model, train_data) {
  repeat {
    p_values <- summary(model)$coefficients[, 4]
    vif_values <- car::vif(model)

    # 確定需刪除的變數
    drop_vars <- names(p_values)[p_values > 0.05 | vif_values > 10]
    drop_vars <- drop_vars[!drop_vars %in% "(Intercept)"]

    # 若無需刪除的變數則停止
    if (length(drop_vars) == 0) break

    # 刪除變數並重新擬合模型
    train_data <- train_data %>% select(-all_of(drop_vars[1]))
    model <- lm(charges ~ ., data = train_data)
    print(summary(model))
  }
  return(model)
}

### 迭代優化模型
final_model2 <- drop_high_p_vif(model, train_data)

# Residual Analysis
residuals <- residuals(final_model)
p_residuals <- ggplot(data.frame(residuals), aes(x = residuals)) +
  geom_histogram(fill = "blue", bins = 30, alpha = 0.7) +
  theme_minimal() +
  labs(title = "Residuals Distribution", x = "Residuals", y = "Count")
ggsave(file.path(figures_dir, "residuals_distribution.png"), p_residuals, width = 6, height = 4, dpi = 150)
print(p_residuals)

# Predict on test data
test_data$predicted <- predict(final_model, newdata = test_data)

# Model Evaluation
r2 <- caret::R2(test_data$predicted, test_data$charges)
adj_r2 <- 1 - (1 - r2) * (nrow(test_data) - 1) / (nrow(test_data) - length(selected_features) - 1)
cat("R-squared:", r2, "\n")
cat("Adjusted R-squared:", adj_r2, "\n")

# Plot actual vs predicted
p_actual_pred <- ggplot(test_data, aes(x = charges, y = predicted)) +
  geom_point(color = "blue", alpha = 0.7) +
  geom_abline(intercept = 0, slope = 1, color = "red") +
  theme_minimal() +
  labs(title = "Actual vs Predicted Charges", x = "Actual Charges", y = "Predicted Charges")
ggsave(file.path(figures_dir, "actual_vs_predicted.png"), p_actual_pred, width = 6, height = 4, dpi = 150)
print(p_actual_pred)
