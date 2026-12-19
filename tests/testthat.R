# mrgsolve launches R CMD SHLIB from a different working directory.
if (identical(Sys.getenv("R_TESTS"), "startup.Rs")) Sys.unsetenv("R_TESTS")
library(testthat)
library(OpenPBPK)
test_check("OpenPBPK")
