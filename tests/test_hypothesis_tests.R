# test_hypothesis_tests.R
# Unit tests for hypothesis testing functions using testthat.

library(testthat)
library(dplyr)

source("../R/hypothesis_tests.R")

make_test_df <- function() {
  set.seed(1)
  data.frame(
    diabetes_status = factor(
      rep(c("No Diabetes", "Prediabetes", "Diabetes"), each = 50),
      levels = c("No Diabetes", "Prediabetes", "Diabetes")
    ),
    BMI = c(rnorm(50, mean = 24, sd = 2), rnorm(50, mean = 28, sd = 2), rnorm(50, mean = 32, sd = 2)),
    Age = c(rnorm(50, mean = 8, sd = 1), rnorm(50, mean = 9, sd = 1), rnorm(50, mean = 10, sd = 1)),
    HighBP = factor(
      c(sample(c("No", "Yes"), 50, prob = c(0.8, 0.2), replace = TRUE),
        sample(c("No", "Yes"), 50, prob = c(0.5, 0.5), replace = TRUE),
        sample(c("No", "Yes"), 50, prob = c(0.2, 0.8), replace = TRUE))
    )
  )
}

test_that("test_continuous_by_diabetes_status returns expected structure", {
  df <- make_test_df()
  result <- test_continuous_by_diabetes_status(df, "BMI")

  expect_true("model" %in% names(result))
  expect_true("group_stats" %in% names(result))
  expect_equal(nrow(result$group_stats), 3)
})

test_that("test_continuous_by_diabetes_status detects real group differences", {
  df <- make_test_df()
  result <- test_continuous_by_diabetes_status(df, "BMI")

  # BMI means were deliberately constructed to differ sharply across groups,
  # so the ANOVA p-value should be well below conventional significance levels
  p_value <- summary(result$model)[[1]][["Pr(>F)"]][1]
  expect_lt(p_value, 0.001)
})

test_that("test_categorical_by_diabetes_status returns a chi-squared test object", {
  df <- make_test_df()
  result <- test_categorical_by_diabetes_status(df, "HighBP")

  expect_s3_class(result, "htest")
  expect_true("p.value" %in% names(result))
})

test_that("test_categorical_by_diabetes_status detects real association", {
  df <- make_test_df()
  result <- test_categorical_by_diabetes_status(df, "HighBP")

  # HighBP prevalence was deliberately constructed to differ sharply across
  # groups (20% vs 50% vs 80%), so the association should be highly significant
  expect_lt(result$p.value, 0.001)
})
