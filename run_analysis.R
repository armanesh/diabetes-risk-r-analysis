# run_analysis.R
# End-to-end pipeline: load -> preprocess -> hypothesis tests -> model -> evaluate.
# Run with: Rscript run_analysis.R

source("R/load_data.R")
source("R/preprocess.R")
source("R/hypothesis_tests.R")
source("R/modeling.R")
source("R/visualize.R")

main <- function() {
  cat("=== Diabetes Risk Analysis Pipeline ===\n\n")

  # 1. Load and prepare data
  raw_df <- load_raw_data()
  df <- recode_target(raw_df)
  df <- preprocess(df)

  # 2. Visualizations
  cat("\n--- Generating visualizations ---\n")
  plot_diabetes_distribution(df)
  plot_bmi_by_status(df)
  plot_highbp_proportion(df)

  # 3. Hypothesis testing
  cat("\n--- Running hypothesis tests ---\n")
  test_results <- run_hypothesis_test_battery(df)

  # 4. Modeling
  cat("\n--- Training multinomial logistic regression ---\n")
  split <- train_test_split(df)
  model <- fit_multinomial_model(split$train)

  odds_ratios <- get_odds_ratios(model)
  cat("\n--- Odds Ratios ---\n")
  print(odds_ratios)
  plot_odds_ratios(odds_ratios, outcome_level = "Diabetes")

  # 5. Evaluation
  cat("\n--- Evaluating on test set ---\n")
  cm <- evaluate_model(model, split$test)

  cat("\nPipeline complete. Figures saved to outputs/figures/.\n")
}

main()
