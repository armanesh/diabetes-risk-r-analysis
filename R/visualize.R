# visualize.R
# Visualization functions used throughout the analysis, built with ggplot2.

library(ggplot2)
library(dplyr)

#' Plot diabetes status distribution
#'
#' @param df Data frame containing diabetes_status
#' @param save Whether to save the plot to outputs/figures/
plot_diabetes_distribution <- function(df, save = TRUE) {
  p <- df %>%
    count(diabetes_status) %>%
    ggplot(aes(x = diabetes_status, y = n, fill = diabetes_status)) +
    geom_col() +
    labs(title = "Distribution of Diabetes Status", x = NULL, y = "Count") +
    theme_minimal() +
    theme(legend.position = "none")

  if (save) {
    ggsave("outputs/figures/diabetes_distribution.png", p, width = 7, height = 5)
  }
  return(p)
}

#' Plot BMI distribution by diabetes status
#'
#' @param df Data frame containing BMI and diabetes_status
#' @param save Whether to save the plot to outputs/figures/
plot_bmi_by_status <- function(df, save = TRUE) {
  p <- df %>%
    ggplot(aes(x = diabetes_status, y = BMI, fill = diabetes_status)) +
    geom_boxplot() +
    labs(title = "BMI by Diabetes Status", x = NULL, y = "BMI") +
    theme_minimal() +
    theme(legend.position = "none")

  if (save) {
    ggsave("outputs/figures/bmi_by_status.png", p, width = 7, height = 5)
  }
  return(p)
}

#' Plot proportion with high blood pressure by diabetes status
#'
#' @param df Data frame containing HighBP and diabetes_status
#' @param save Whether to save the plot to outputs/figures/
plot_highbp_proportion <- function(df, save = TRUE) {
  p <- df %>%
    group_by(diabetes_status) %>%
    summarise(pct_high_bp = mean(HighBP == "Yes") * 100, .groups = "drop") %>%
    ggplot(aes(x = diabetes_status, y = pct_high_bp, fill = diabetes_status)) +
    geom_col() +
    labs(title = "Proportion with High Blood Pressure by Diabetes Status",
         x = NULL, y = "% with High Blood Pressure") +
    theme_minimal() +
    theme(legend.position = "none")

  if (save) {
    ggsave("outputs/figures/highbp_proportion.png", p, width = 7, height = 5)
  }
  return(p)
}

#' Plot odds ratios from the fitted model as a forest-style plot
#'
#' @param odds_ratio_df Data frame of odds ratios, as returned by get_odds_ratios()
#' @param outcome_level Which outcome row to plot (e.g. "Diabetes")
#' @param save Whether to save the plot to outputs/figures/
plot_odds_ratios <- function(odds_ratio_df, outcome_level = "Diabetes", save = TRUE) {
  or_row <- odds_ratio_df[outcome_level, , drop = FALSE]
  or_long <- data.frame(
    predictor = colnames(or_row),
    odds_ratio = as.numeric(or_row[1, ])
  )
  or_long <- or_long[or_long$predictor != "(Intercept)", ]

  p <- or_long %>%
    ggplot(aes(x = reorder(predictor, odds_ratio), y = odds_ratio)) +
    geom_point(size = 3, color = "steelblue") +
    geom_hline(yintercept = 1, linetype = "dashed", color = "gray40") +
    coord_flip() +
    labs(title = paste("Odds Ratios for", outcome_level), x = NULL, y = "Odds Ratio") +
    theme_minimal()

  if (save) {
    ggsave("outputs/figures/odds_ratios.png", p, width = 8, height = 6)
  }
  return(p)
}
