# run_tests.R
# Runs the full testthat suite.
# Run with: Rscript tests/run_tests.R

library(testthat)

test_dir("tests", reporter = "summary")
