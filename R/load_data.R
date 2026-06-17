# load_data.R
# Data loading utilities for the Diabetes Health Indicators dataset.
# Source: https://www.kaggle.com/datasets/alexteboul/diabetes-health-indicators-dataset
# Underlying survey: CDC Behavioral Risk Factor Surveillance System (BRFSS)

library(readr)
library(dplyr)

#' Load the raw diabetes health indicators dataset
#'
#' @param path Path to the CSV file, defaults to data/raw/diabetes_data.csv
#' @return A tibble with the raw survey data
load_raw_data <- function(path = "data/raw/diabetes_data.csv") {
  df <- read_csv(path, show_col_types = FALSE)
  cat(sprintf("Loaded %s rows, %s columns\n", nrow(df), ncol(df)))
  return(df)
}

#' Recode the target variable into a readable factor
#'
#' The raw Diabetes_012 column is coded 0 = no diabetes, 1 = prediabetes,
#' 2 = diabetes. Recoding to a labeled factor makes every downstream
#' table, plot, and model summary self-explanatory without a data dictionary.
#'
#' @param df Data frame containing a Diabetes_012 column
#' @return Data frame with an added diabetes_status factor column
recode_target <- function(df) {
  df <- df %>%
    mutate(
      diabetes_status = factor(
        Diabetes_012,
        levels = c(0, 1, 2),
        labels = c("No Diabetes", "Prediabetes", "Diabetes")
      )
    )
  return(df)
}
