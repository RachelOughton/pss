Sys.setenv("R_TESTS" = "")
library(testthat)
library(pss)

testthat::test_check("pss")
