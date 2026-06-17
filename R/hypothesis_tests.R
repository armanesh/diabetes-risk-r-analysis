# hypothesis_tests.R
# Formal statistical hypothesis testing comparing health indicators across
# diabetes status groups. This is the part of the analysis that's distinctly
# *statistical* rather than purely predictive — testing whether observed
# differences are likely real or could plausibly arise from sampling noise.

library(dplyr)

#' Compare a continuous variable across diabetes status groups
#'
#' Runs a one-way ANOVA (parametric) when the variable is reasonably normal
#' and group sizes are large (which BRFSS survey data generally satisfies),
#' and reports both the F-test result and group-wise summary statistics.
#'
#' @param df Data frame containing the variable and diabetes_status
#' @param variable Name of the continuous variable to test (as a string)
#' @return A list with the aov model object and a summary table
test_continuous_by_diabetes_status <- function(df, variable) {
  formula_str <- paste(variable, "~ diabetes_status")
  model <- aov(as.formula(formula_str), data = df)
  test_summary <- summary(model)

  group_stats <- df %>%
    group_by(diabetes_status) %>%
    summarise(
      mean = mean(.data[[variable]], na.rm = TRUE),
      sd = sd(.data[[variable]], na.rm = TRUE),
      n = n(),
      .groups = "drop"
    )

  cat(sprintf("\n=== ANOVA: %s by diabetes status ===\n", variable))
  print(test_summary)
  cat("\nGroup summary statistics:\n")
  print(group_stats)

  list(model = model, summary = test_summary, group_stats = group_stats)
}

#' Test association between a categorical variable and diabetes status
#'
#' Uses a chi-squared test of independence — the standard approach for
#' testing whether two categorical variables are associated, e.g. "is
#' smoking status associated with diabetes status, or are they independent?"
#'
#' @param df Data frame containing both variables
#' @param variable Name of the categorical variable to test (as a string)
#' @return The chi-squared test result object
test_categorical_by_diabetes_status <- function(df, variable) {
  contingency_table <- table(df[[variable]], df$diabetes_status)
  test_result <- chisq.test(contingency_table)

  cat(sprintf("\n=== Chi-squared test: %s vs diabetes status ===\n", variable))
  print(contingency_table)
  cat(sprintf(
    "\nChi-squared = %.2f, df = %d, p-value = %.4g\n",
    test_result$statistic, test_result$parameter, test_result$p.value
  ))

  test_result
}

#' Run the standard battery of tests used in this analysis
#'
#' @param df Preprocessed data frame
#' @return A named list of test results for each variable tested
run_hypothesis_test_battery <- function(df) {
  results <- list(
    bmi = test_continuous_by_diabetes_status(df, "BMI"),
    age = test_continuous_by_diabetes_status(df, "Age"),
    high_bp = test_categorical_by_diabetes_status(df, "HighBP"),
    smoker = test_categorical_by_diabetes_status(df, "Smoker"),
    phys_activity = test_categorical_by_diabetes_status(df, "PhysActivity")
  )
  return(results)
}
