test_that("JSON replay restores effective inputs and parameter provenance", {
  model <- openpbpk_set_physiology(minimal, body_weight=85, flow_scale=1.1, gfr_scale=0.9)
  model <- openpbpk_set_physiology(model, flow_scale=0.95)
  model <- openpbpk_set_compound(model, BP=1.2, CLint=12, classification="estimated",
                                 provenance="Test source", uncertainty_cv=c(CLint=0.15))
  result <- openpbpk_simulate(model, route="oral", n=2, interval=1.25, end=3,
                              times=0.133, dense=FALSE, rtol=1e-9, atol=1e-11)
  file <- tempfile(fileext=".json")
  openpbpk_write_scenario(result, file, window=c(0.133,2.9))
  replay <- openpbpk_read_scenario(file)
  expect_equal(replay$data, result$data, tolerance=1e-10)
  expect_equal(replay$dosing, result$dosing)
  expect_equal(replay$solver, result$solver)
  expect_equal(replay$exposure_window,c(0.133,2.9))
  expect_equal(openpbpk_parameters(replay$model),openpbpk_parameters(result$model))
  expect_equal(openpbpk_provenance(replay$model),openpbpk_provenance(result$model))
  expect_equal(openpbpk_provenance(replay$model,"physiology"),openpbpk_provenance(result$model,"physiology"))
  expect_equal(jsonlite::read_json(file)$schema_version,1)
  writeLines(sub('"schema_version": 1', '"schema_version": 2', readLines(file)),file)
  expect_error(openpbpk_read_scenario(file),"Unsupported scenario schema_version")
})

test_that("off-grid exposure endpoints use integrated AUC and a shared time range", {
  result <- openpbpk_simulate(whole, route="oral", n=2, interval=1.25, end=3,
                              delta=0.5, dense=FALSE)
  window <- c(0.13,2.83)
  sampled <- openpbpk_simulate(whole, route="oral", n=2, interval=1.25, end=3,
                               delta=0.5, dense=FALSE, times=window)
  expected <- diff(sampled$data$AUC_PLASMA[match(window,sampled$data$time)])
  expect_equal(openpbpk_metrics(result, window=window)$AUC, expected, tolerance=1e-10)
  answer <- openpbpk_compare_metrics(list(original=result, sampled=sampled),window)
  expect_identical(answer$scenario,c("original","sampled"))
  expect_equal(answer$window_start_h,rep(window[1],2))
  expect_equal(answer$window_end_h,rep(window[2],2))
  expect_equal(answer$AUC,rep(expected,2),tolerance=1e-10)
  expect_error(openpbpk_compare_metrics(list(original=result),c(1,4)),"within the simulation")
})

test_that("window boundaries and NCA segments respect both sides of IV bolus", {
  for (model in list(minimal,whole)) {
    result <- openpbpk_simulate(model, route="iv", n=3, interval=1.25,
                                end=2.5, delta=0.1, dense=FALSE)
    # Start just before a bolus; the peak at the right endpoint must exclude it.
    narrow <- openpbpk_metrics(result, window=c(1.249999,1.25))
    paired <- openpbpk_evaluate(result, data.frame(time=c(1.249999,1.25,1.25),
             dose_side=c("post","pre","post"), concentration=0))$data$predicted
    expect_equal(narrow$Cmax,max(paired[1:2]),tolerance=1e-8)
    expect_lt(narrow$Cmax,paired[3])
    right <- openpbpk_metrics(result,window=c(1.25,1.250001))
    expect_equal(right$Cmax,paired[3],tolerance=1e-8)
    expect_identical(right$peak_side,"post")

    first <- openpbpk_metrics(result,window=c(0,1.25))
    second <- openpbpk_metrics(result,window=c(1.25,2.5))
    both <- openpbpk_metrics(result,window=c(0,2.5))
    expect_equal(both$AUC_ode,first$AUC_ode+second$AUC_ode,tolerance=1e-10)
    if (requireNamespace("PKNCA",quietly=TRUE))
      expect_equal(both$AUC_nca,first$AUC_nca+second$AUC_nca,tolerance=1e-10)
  }
})

test_that("default scenarios retain null sampling times and exact event-adjacent samples", {
  file <- tempfile(fileext=".json")
  default <- openpbpk_simulate(minimal, end=1)
  openpbpk_write_scenario(default,file)
  expect_null(openpbpk_read_scenario(file)$dosing$times)
  near <- openpbpk_simulate(minimal, route="iv", n=2, interval=0.3, end=1,
                            times=0.1+0.2, dense=FALSE)
  openpbpk_write_scenario(near,file)
  restored <- openpbpk_read_scenario(file)
  expect_identical(restored$dosing$times,near$dosing$times)
  expect_identical(restored$data$time,near$data$time)
})
