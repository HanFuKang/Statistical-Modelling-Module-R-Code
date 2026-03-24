# Oscar Best Picture Winner Prediction

> **Module: Statistical Modelling**  
> Logistic regression analysis predicting Academy Award Best Picture winners  
> using historical Oscar nomination and awards data (up to and including 2024).

---

## Overview

This project builds a logistic regression model to predict the probability that
a Best Picture nominee will win the Oscar. The workflow covers full model
fitting, AIC-based stepwise variable selection, ROC/AUC evaluation, and
out-of-sample probability prediction for the 2024 nominees.

---

## Requirements

```r
install.packages(c("pROC", "nnet"))
```

| Package | Purpose |
|---------|---------|
| `pROC` | ROC curve construction, AUC computation, optimal threshold selection |
| `nnet` | Multinomial logistic support (loaded for completeness) |

---

## Data

Place `oscars.csv` in your working directory before running the script.

| Column | Description |
|--------|-------------|
| `Year` | Ceremony year |
| `Name` | Film title |
| `Pic` | Picture identifier |
| `Ch` | Oscar outcome: `1` = winner, `0` = nominee |
| `Nom` | Number of nominations |
| `Dir`, `Edi`, `Dan`, ... | Guild / precursor award indicators |
| `PGA`, `DGA`, `NSFC`, `WR` | Producers / Directors / Critics guild wins |
| `Romance`, `SciFi`, ... | Genre dummies |
| `PG`, `PG13`, `R`, ... | MPAA rating dummies |
| `Days` | Days between wide release and ceremony |
| `Ebert`, `NYFCC`, `LAFCA`, ... | Critic award indicators |

Training set: all rows where `Year != 2024` (604 observations).  
Test set: 10 rows where `Year == 2024`.

---

## Script Structure

```
oscar_prediction.R
│
├── Data Preparation
│   ├── Load oscars.csv
│   ├── Split train (Year ≠ 2024) / test (Year = 2024)
│   ├── Encode binary target: oscar_winner = 1 if Ch == 1
│   └── Drop Ch, Year, Name, Pic
│
├── Task 1 — Full Model
│   ├── glm(oscar_winner ~ ., family = binomial)
│   ├── Extract significant predictors (p < 0.05)
│   └── 95% CI for Dir coefficient
│
├── Task 2 — Stepwise Selection
│   ├── step(..., direction = "both", trace = 0)
│   ├── Compare AIC: full (388.01) vs stepwise (313.92)
│   └── Final predictors: Dir, Edi, Dan, Gdr, Gd, PGA, DGA,
│       Romance, SciFi, Days, PG, PG13, R, NSFC, WR
│
└── Task 3 — Evaluation & Prediction
    ├── ROC curve + AUC (0.9257)
    ├── Optimal threshold via Youden's J (0.180)
    ├── Confusion matrix + sensitivity (0.802)
    └── Predict 2024 nominees → normalised win probabilities
```

---

## Key Results

### Task 1 — Significant predictors in the full model

| Predictor | Estimate | Interpretation |
|-----------|----------|----------------|
| `Dir` | +1.780 | Director guild award nomination |
| `Edi` | +1.207 | Editors guild award nomination |
| `Gdr` | +1.305 | Golden Globe drama win |
| `PGA` | +3.571 ⭐ | Producers guild award win |
| `R` | −1.438 | R-rated film |
| `NSFC` | +1.880 | National Society of Film Critics award |

95% CI for `Dir`: **[0.485, 3.245]**

### Task 2 — Stepwise model (AIC = 313.92 vs 388.01 for full)

The stepwise procedure via bidirectional AIC selection retains 15 predictors,
reducing the AIC by ~74 points while improving model parsimony.

### Task 3 — Model performance on training data

| Metric | Value |
|--------|-------|
| AUC | **0.9257** |
| Optimal threshold | 0.180 |
| Sensitivity (true winner detection) | **0.802** |

### 2024 Predictions (standardised probabilities)

| Film | Standardised Probability |
|------|------------------------|
| **Anora** | **86.8%** |
| Nickel Boys | 4.7% |
| Emilia Pérez | 2.0% |
| Wicked | 1.9% |
| The Brutalist | 1.3% |
| A Complete Unknown | 1.3% |
| Conclave | 1.1% |
| I'm Still Here | 0.7% |
| The Substance | 0.1% |
| Dune: Part Two | 0.1% |

---

## Usage

```r
# Set working directory to the folder containing oscars.csv
setwd("path/to/your/folder")

# Run the full analysis
source("oscar_prediction.R")
```

---

## Notes

- The `Animation` and `Docu` genre dummies produced near-perfect separation
  (very large standard errors ~3956), which is expected with rare binary
  predictors and a moderately sized dataset.
- The `U` and `Anf` rating/indicator categories show similar quasi-separation.
  This does not invalidate the model but is worth noting for interpretation.
- Sensitivity of 0.80 means the model correctly identifies ~80% of actual
  winners at the chosen threshold.
