# Diabetes Risk Analysis (R)

A statistical analysis and predictive modeling project in R, examining how lifestyle and clinical factors relate to diabetes risk using real public health survey data. Combines formal hypothesis testing, an interpretable multinomial logistic regression model, and a full R Markdown report — the kind of statistically rigorous workflow R is specifically suited for.

---

## Problem

Diabetes risk factors like BMI, blood pressure, and physical activity are well established in clinical literature, but a portfolio project gets more out of working data than just citing that literature: this project formally tests whether those associations hold in a large, real survey dataset, then builds a model that quantifies their effect sizes as interpretable odds ratios.

**Dataset:** [Diabetes Health Indicators Dataset — Kaggle](https://www.kaggle.com/datasets/alexteboul/diabetes-health-indicators-dataset)
253,680 survey responses from the CDC's Behavioral Risk Factor Surveillance System (BRFSS), with demographic, lifestyle, and clinical indicator variables and a three-class diabetes status outcome (no diabetes / prediabetes / diabetes).

---

## What This Project Does

**1. Hypothesis testing** — formally tests whether BMI and age differ significantly across diabetes status groups (one-way ANOVA), and whether high blood pressure, smoking, and physical activity are statistically associated with diabetes status (chi-squared tests of independence). This answers "is this association likely real" before any modeling happens.

**2. Predictive modeling** — fits a multinomial logistic regression to predict diabetes status from established risk factors, chosen specifically because its coefficients convert directly into odds ratios (e.g. "high blood pressure is associated with X times higher odds of diabetes, holding other factors constant") — interpretability that matters in a health context as much as raw accuracy.

**3. Reporting** — a full R Markdown report (`reports/analysis_report.Rmd`) that knits the entire analysis — code, statistical output, and visualizations — into a single readable HTML document, the standard way statistical findings are communicated in R-based workflows.

---

## Project Structure

```
diabetes-risk-r-analysis/
├── data/
│   └── raw/                          # diabetes_data.csv (not committed, download from Kaggle)
├── R/
│   ├── load_data.R                   # Data loading + target recoding
│   ├── preprocess.R                  # Binary factor conversion, BMI categorization
│   ├── hypothesis_tests.R            # ANOVA + chi-squared test functions
│   ├── modeling.R                    # Multinomial logistic regression + evaluation
│   └── visualize.R                   # ggplot2 visualization functions
├── reports/
│   └── analysis_report.Rmd           # Full knitted analysis report
├── tests/
│   ├── test_preprocess.R             # testthat unit tests
│   ├── test_hypothesis_tests.R       # testthat unit tests, including statistical correctness checks
│   └── run_tests.R
├── outputs/figures/
├── run_analysis.R                    # End-to-end pipeline script
├── install_packages.R
└── DESCRIPTION
```

---

## Setup

```bash
git clone https://github.com/armanesh/diabetes-risk-r-analysis.git
cd diabetes-risk-r-analysis
Rscript install_packages.R
```

**Get the data:**
1. Download from [Kaggle](https://www.kaggle.com/datasets/alexteboul/diabetes-health-indicators-dataset) (the `diabetes_012_health_indicators_BRFSS2015.csv` file)
2. Save it as `data/raw/diabetes_data.csv`

---

## Run the Analysis

```bash
Rscript run_analysis.R
```

This runs the full pipeline: loads and cleans the data, generates exploratory visualizations, runs the hypothesis test battery, fits the multinomial model, extracts odds ratios, and evaluates on a held-out test set.

To generate the full knitted report:

```r
rmarkdown::render("reports/analysis_report.Rmd")
```

---

## Run Tests

```bash
Rscript tests/run_tests.R
```

Tests cover both preprocessing correctness and the statistical functions themselves — including checks that the ANOVA and chi-squared tests correctly detect group differences that were deliberately built into synthetic test data, which is the right way to validate a statistical test function (not just "does it run," but "does it give the statistically correct answer on data where the true answer is known").

---

## Key Design Choices

**Hypothesis testing as a distinct step, not skipped in favor of modeling:** It's tempting to jump straight to a predictive model, but a model can fit a pattern that isn't statistically distinguishable from noise. Running ANOVA and chi-squared tests first establishes which associations are well-supported by the data before they're built into a model others might rely on.

**Multinomial logistic regression over a black-box classifier:** A tree-based or boosted model would likely score marginally higher on raw accuracy, but logistic regression's coefficients convert directly into odds ratios — a directly interpretable, clinically meaningful quantity that matters more in a health context than a small accuracy gain from a model nobody can explain.

**R Markdown for reporting, not just a script:** R Markdown is the standard way statistical analyses are communicated in R-centric workflows (academia, biostatistics, pharma) — knitting code, statistical output, and prose into one reproducible document is itself a relevant skill to demonstrate, distinct from a Python notebook.

---

## Limitations

BRFSS is a self-reported telephone survey, which carries known biases (recall bias, underreporting of risk behaviors). This analysis does not apply BRFSS's survey weighting, so results describe patterns in this specific sample rather than calibrated population-level estimates — appropriate for a portfolio/methodology demonstration, not for clinical or public health decision-making as-is.

---

## Author

**Ali Rahbarimanesh** — Data Scientist & AI Engineer
[LinkedIn](https://linkedin.com/in/armanesh) · [GitHub](https://github.com/armanesh)
