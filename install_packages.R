# install_packages.R
# Installs all packages required to run this project.
# Run with: Rscript install_packages.R

required_packages <- c(
  "dplyr", "readr", "ggplot2", "nnet", "caret",
  "knitr", "rmarkdown", "testthat"
)

installed <- rownames(installed.packages())
to_install <- setdiff(required_packages, installed)

if (length(to_install) > 0) {
  install.packages(to_install, repos = "https://cran.r-project.org")
} else {
  cat("All required packages already installed.\n")
}
