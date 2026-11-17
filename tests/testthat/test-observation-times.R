test_that("observation-time predictions resolve rapid distribution on a coarse output grid", {
  coarse <- openpbpk_simulate_iv(whole, end=2, delta=1, dense=FALSE)
  times <- c(1/3, .01, .03, .01, 0)
  ref <- openpbpk_simulate_iv(whole, end=2, delta=.002, times=times, dense=FALSE)
  expected <- ref$data$C_plasma[match(times, ref$data$time)]
  observed <- data.frame(sample=seq_along(times), time=times, concentration=expected)
  comparison <- openpbpk_evaluate(coarse, observed)
  expect_identical(comparison$data$sample, observed$sample)
  expect_equal(comparison$data$predicted, expected, tolerance=1e-6)
  expect_lt(comparison$RMSE, 1e-5)
  expect_gt(abs(stats::approx(coarse$data$time, coarse$data$C_plasma, .01)$y - expected[2]), 10)
  expect_error(openpbpk_evaluate(coarse, transform(observed, time="1")), "finite numeric")
  expect_error(openpbpk_evaluate(coarse, transform(observed, dose_side=NA)), "dose_side")
})

test_that("paired IV bolus samples resolve the left and right plasma limits", {
  for (base in list(minimal, whole)) {
    m <- openpbpk_set_compound(base, BP=1.6)
    cfg <- list(model=m, end=3, delta=2, dense=FALSE, dose=40)
    single <- do.call(openpbpk_simulate_iv, cfg)
    repeated <- do.call(openpbpk_simulate_iv, c(cfg, list(interval=3, n=2)))
    p <- openpbpk_parameters(m)
    volume <- if (m$structure=="minimal") p$V_blood else p$V_ven
    peak_jump <- 40 / volume / 1.6
    trough <- tail(single$data$C_plasma, 1)
    paired <- data.frame(time=c(3, 0, 3, 0), dose_side=c("pre","pre","post","post"),
                         concentration=c(trough, 0, trough+peak_jump, peak_jump))
    expect_equal(openpbpk_evaluate(repeated, paired)$data$predicted, paired$concentration,
                 tolerance=1e-6)
    tissue <- openpbpk_evaluate(repeated, paired, "C_liver")$data$predicted
    expect_equal(tissue[1], tissue[3])
    expect_equal(openpbpk_evaluate(repeated, paired[1,c("time","concentration")])$data$predicted,
                 trough + peak_jump, tolerance=1e-6)
  }
})

test_that("infusions and oral doses preserve continuous plasma concentrations at an event", {
  for (route in c("oral","iv")) {
    s <- openpbpk_simulate(minimal, route=route, n=2, interval=2, end=4, dense=FALSE,
                           infusion=if (route=="iv") .5 else 0)
    observed <- data.frame(time=c(2,2), dose_side=c("post","pre"), concentration=c(0,0))
    p <- openpbpk_evaluate(s, observed)$data$predicted
    expect_equal(p[1], p[2])
  }
})
