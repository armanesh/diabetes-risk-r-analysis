# modeling.R
# Classification modeling: predicting diabetes status from health indicators.
# Uses multinomial logistic regression as the primary model, since the
# outcome has three ordered-but-not-strictly-ordinal categories (no diabetes,
# prediabetes, diabetes) and logistic regression keeps coefficients directly
# interpretable as odds ratios — important in a health context where
# explaining *why* a model flags risk matters as much as the prediction itself.

library(nnet)
library(caret)
library(dplyr)

MODEL_FEATURES <- c(
  "HighBP", "HighChol", "BMI", "Smoker", "PhysActivity",
  "Fruits", "Veggies", "HvyAlcoholConsump", "Age", "Sex", "DiffWalk"
)

#' Split data into stratified train/test sets
#'
#' @param df Preprocessed data frame
#' @param target Name of the target column
#' @param train_frac Fraction of data to use for training
#' @return A list with train and test data frames
train_test_split <- function(df, target = "diabetes_status", train_frac = 0.8) {
  set.seed(42)
  train_index <- createDataPartition(df[[target]], p = train_frac, list = FALSE)

  train_df <- df[train_index, ]
  test_df <- df[-train_index, ]

  cat(sprintf("Train: %s rows | Test: %s rows\n", nrow(train_df), nrow(test_df)))
  list(train = train_df, test = test_df)
}

#' Fit a multinomial logistic regression model
#'
#' @param train_df Training data frame
#' @param features Character vector of predictor column names
#' @param target Name of the target column
#' @return A fitted multinom model object
fit_multinomial_model <- function(train_df, features = MODEL_FEATURES, target = "diabetes_status") {
  formula_str <- paste(target, "~", paste(features, collapse = " + "))
  model <- multinom(as.formula(formula_str), data = train_df, trace = FALSE)
  cat("\nModel fitted. Summary:\n")
  print(summary(model))
  return(model)
}

#' Extract odds ratios from a fitted multinomial model
#'
#' Exponentiating coefficients converts them from the log-odds scale into
#' odds ratios, which is how these results would actually be reported and
#' interpreted in a public health context (e.g. "high blood pressure is
#' associated with X times higher odds of diabetes").
#'
#' @param model A fitted multinom model
#' @return A data frame of odds ratios per predictor and outcome level
get_odds_ratios <- function(model) {
  coefs <- coef(model)
  odds_ratios <- exp(coefs)
  return(as.data.frame(odds_ratios))
}

#' Predict on held-out test data and report confusion matrix + accuracy
#'
#' @param model Fitted multinom model
#' @param test_df Test data frame
#' @param target Name of the target column
#' @return A caret confusionMatrix object
evaluate_model <- function(model, test_df, target = "diabetes_status") {
  predictions <- predict(model, newdata = test_df)
  cm <- confusionMatrix(predictions, test_df[[target]])

  cat("\n=== Confusion Matrix ===\n")
  print(cm$table)
  cat(sprintf("\nOverall Accuracy: %.4f\n", cm$overall["Accuracy"]))

  return(cm)
}
