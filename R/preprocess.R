# preprocess.R
# Data cleaning and preparation for the diabetes health indicators analysis.

library(dplyr)

BINARY_COLS <- c(
  "HighBP", "HighChol", "CholCheck", "Smoker", "Stroke",
  "HeartDiseaseorAttack", "PhysActivity", "Fruits", "Veggies",
  "HvyAlcoholConsump", "AnyHealthcare", "NoDocbcCost",
  "DiffWalk", "Sex"
)

#' Convert 0/1 numeric indicator columns to labeled factors
#'
#' Binary survey indicators arrive as 0/1 numerics, which is fine for
#' modeling but unreadable in summary tables and plots. Converting to
#' Yes/No factors makes every downstream output self-documenting.
#'
#' @param df Data frame with binary indicator columns
#' @param cols Character vector of column names to convert
#' @return Data frame with specified columns converted to Yes/No factors
convert_binary_to_factor <- function(df, cols = BINARY_COLS) {
  df <- df %>%
    mutate(across(all_of(cols), ~ factor(.x, levels = c(0, 1), labels = c("No", "Yes"))))
  return(df)
}

#' Bucket continuous BMI into standard clinical categories
#'
#' @param df Data frame with a BMI column
#' @return Data frame with an added bmi_category factor
add_bmi_category <- function(df) {
  df <- df %>%
    mutate(
      bmi_category = case_when(
        BMI < 18.5 ~ "Underweight",
        BMI < 25 ~ "Normal",
        BMI < 30 ~ "Overweight",
        TRUE ~ "Obese"
      ),
      bmi_category = factor(
        bmi_category,
        levels = c("Underweight", "Normal", "Overweight", "Obese")
      )
    )
  return(df)
}

#' Full preprocessing pipeline
#'
#' @param df Raw data frame (after recode_target has been applied)
#' @return Cleaned, fully-typed data frame ready for analysis
preprocess <- function(df) {
  df <- df %>%
    distinct() %>%  # BRFSS data can contain duplicate survey responses
    convert_binary_to_factor() %>%
    add_bmi_category()

  cat(sprintf("After preprocessing: %s rows\n", nrow(df)))
  return(df)
}
