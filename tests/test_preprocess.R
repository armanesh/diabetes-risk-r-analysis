# test_preprocess.R
# Unit tests for preprocessing functions using testthat.
# Run with: testthat::test_dir("tests")

library(testthat)
library(dplyr)

source("../R/preprocess.R")

test_that("convert_binary_to_factor converts 0/1 to No/Yes", {
  df <- data.frame(HighBP = c(0, 1, 1, 0))
  result <- convert_binary_to_factor(df, cols = "HighBP")
  expect_equal(as.character(result$HighBP), c("No", "Yes", "Yes", "No"))
  expect_true(is.factor(result$HighBP))
})

test_that("add_bmi_category buckets correctly", {
  df <- data.frame(BMI = c(17, 22, 27, 35))
  result <- add_bmi_category(df)
  expect_equal(
    as.character(result$bmi_category),
    c("Underweight", "Normal", "Overweight", "Obese")
  )
})

test_that("add_bmi_category handles boundary values correctly", {
  df <- data.frame(BMI = c(18.5, 25, 30))
  result <- add_bmi_category(df)
  # 18.5 should be Normal (not Underweight, since condition is BMI < 18.5)
  # 25 should be Overweight (not Normal, since condition is BMI < 25)
  # 30 should be Obese (not Overweight, since condition is BMI < 30)
  expect_equal(
    as.character(result$bmi_category),
    c("Normal", "Overweight", "Obese")
  )
})

test_that("preprocess removes duplicate rows", {
  df <- data.frame(
    HighBP = c(0, 0, 1),
    HighChol = c(0, 0, 1),
    CholCheck = c(1, 1, 1),
    Smoker = c(0, 0, 1),
    Stroke = c(0, 0, 0),
    HeartDiseaseorAttack = c(0, 0, 0),
    PhysActivity = c(1, 1, 0),
    Fruits = c(1, 1, 0),
    Veggies = c(1, 1, 0),
    HvyAlcoholConsump = c(0, 0, 0),
    AnyHealthcare = c(1, 1, 1),
    NoDocbcCost = c(0, 0, 0),
    DiffWalk = c(0, 0, 1),
    Sex = c(1, 1, 0),
    BMI = c(25, 25, 30)
  )
  result <- preprocess(df)
  expect_equal(nrow(result), 2)  # the duplicate row should be removed
})
