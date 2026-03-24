# =============================================================================
# Oscar Best Picture Winner Prediction
# Statistical Modelling — Logistic Regression with Stepwise Selection
# =============================================================================

# --- Dependencies ------------------------------------------------------------
library(pROC)
library(nnet)


# =============================================================================
# DATA PREPARATION
# =============================================================================

# Load raw data
oscars <- read.csv("oscars.csv", header = TRUE)

# Training set: all years except 2024
train_data <- subset(oscars, Year != 2024)

# Encode target: 1 = winner, 0 = not winner
train_data$oscar_winner <- ifelse(train_data$Ch == 1, 1, 0)

# Drop non-predictive columns
train_data <- subset(train_data, select = -c(Ch, Year, Name, Pic))


# =============================================================================
# TASK 1 — Full Logistic Regression Model
# =============================================================================

# Fit full model with all predictors
full_model <- glm(oscar_winner ~ ., data = train_data, family = binomial)
print(summary(full_model))

# Extract statistically significant coefficients (p < 0.05)
significant_coef <- names(which(coef(summary(full_model))[, 4] < 0.05))
print(significant_coef)
# Result: "(Intercept)" "Dir" "Edi" "Gdr" "PGA" "R" "NSFC"

# 95% confidence interval for the 'Dir' coefficient (Director guild award)
conf_int <- confint(full_model, "Dir")
print(conf_int)
# Result: 2.5% = 0.485, 97.5% = 3.245


# =============================================================================
# TASK 2 — Stepwise Variable Selection (AIC-based, bidirectional)
# =============================================================================

step_model <- step(
  glm(oscar_winner ~ ., data = train_data, family = binomial),
  scope     = formula(full_model),
  direction = "both",
  trace     = 0
)

# Variables retained after stepwise selection
print(names(coef(step_model)))
# Result: Dir, Edi, Dan, Gdr, Gd, PGA, DGA, Romance, SciFi,
#         Days, PG, PG13, R, NSFC, WR

# AIC comparison: stepwise model is substantially better
print(c(AIC(full_model), AIC(step_model)))
# Result: full = 388.01, step = 313.92

print(summary(step_model))


# =============================================================================
# TASK 3 — Model Evaluation and 2024 Predictions
# =============================================================================

# --- ROC curve and AUC -------------------------------------------------------
pred_prob <- predict(step_model, type = "response")
roc_crv   <- roc(train_data$oscar_winner, pred_prob)

plot(roc_crv,
     print.auc = TRUE,
     main      = "ROC Curve of the Stepwise Logistic Model")

# AUC
print(auc(roc_crv))
# Result: 0.9257

# --- Optimal threshold (Youden's J) ------------------------------------------
optimal_threshold <- coords(roc_crv, "best", ret = "threshold")$threshold
print(optimal_threshold)
# Result: 0.1799

# --- Confusion matrix and sensitivity ----------------------------------------
pred_class <- ifelse(pred_prob > optimal_threshold, 1, 0)

confusion_matrix <- table(
  "TrueValue"  = train_data$oscar_winner,
  "Prediction" = pred_class
)
print(confusion_matrix)

sensitivity <- confusion_matrix[2, 2] / sum(confusion_matrix[2, ])
print(sensitivity)
# Result: 0.8021  (true positive rate for winners)

# --- Predict 2024 nominees ---------------------------------------------------
Original_data <- read.csv("oscars.csv", header = TRUE)

data_2024 <- subset(
  Original_data,
  Year == 2024,
  select = -c(Ch, Year, Name, Pic)
)

# Raw predicted probabilities
pred_prob_2024 <- predict(step_model, newdata = data_2024, type = "response")

# Normalise so probabilities sum to 1 across the 10 nominees
pred_final_prob_2024 <- pred_prob_2024 / sum(pred_prob_2024)

# Final results table
result_dataframe <- data.frame(
  "Picture Name"            = subset(Original_data, Year == 2024)$Name,
  "Original Probability"    = pred_prob_2024,
  "Standardized Probability" = pred_final_prob_2024
)

print(result_dataframe)
# Top prediction: Anora (86.8% standardised probability)
