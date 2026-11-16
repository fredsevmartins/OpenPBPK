test_that("target workflow and inspection work", {
 s <- openpbpk_simulate(minimal)
 expect_s3_class(s,"openpbpk_result")
 expect_s3_class(openpbpk_plot(s),"ggplot")
 expect_s3_class(openpbpk_plot(s,tissues=c("C_liver","C_kidney"),log=TRUE),"ggplot")
 expect_s3_class(openpbpk_plot(s,tissues=c("C_liver","C_kidney"),type="exposure"),"ggplot")
 expect_true(all(openpbpk_validate(openpbpk_multiple_doses(minimal,n=3,end=72))$passed))
 expect_equal(openpbpk_compound()$provenance,"All values assumed illustrative; not measured or validated")
 expect_error(openpbpk_load_model("bad"),"Unknown")
 expect_error(openpbpk_set_compound(minimal,fu=2))
 expect_error(openpbpk_set_compound(minimal,typo=1))
 expect_error(openpbpk_set_compound(minimal,BP=0))
 expect_error(openpbpk_set_physiology(minimal,body_weight=10))
 expect_error(openpbpk_simulate(minimal,dose=-1))
 expect_error(openpbpk_simulate(minimal,n=1.5))
 expect_error(openpbpk_simulate_oral(minimal,infusion=1))
 expect_error(openpbpk_simulate_iv(minimal,n=2,interval=1,infusion=2))
 expect_error(openpbpk_simulate(minimal,n=4,end=1))
 expect_error(openpbpk_plot(s,tissues="not_a_tissue"))
})

test_that("scenario scaling preserves reference identities", {
 m <- openpbpk_set_physiology(whole,body_weight=100,flow_scale=.8,gfr_scale=.5)
 expect_equal(sum(m$physiology$flows),m$physiology$cardiac_output)
 expect_true(all(openpbpk_validate(openpbpk_simulate(m))$passed))
 a <- openpbpk_simulate(whole); b <- openpbpk_simulate(m)
 z <- openpbpk_compare(reference=a,scenario=b)
 expect_equal(unique(z$scenario),c("reference","scenario"))
 expect_s3_class(openpbpk_plot(z),"ggplot")
})

test_that("populations and sensitivity are reproducible and restore RNG", {
 set.seed(99); old <- .Random.seed
 a <- openpbpk_population(minimal,n=4,seed=9,end=8)
 expect_identical(.Random.seed,old)
 b <- openpbpk_population(minimal,n=4,seed=9,end=8)
 expect_identical(a$data,b$data)
 expect_s3_class(openpbpk_plot(a),"ggplot")
 expect_s3_class(openpbpk_plot(a,type="distribution"),"ggplot")
 l <- openpbpk_sensitivity(minimal,end=24)
 expect_equal(nrow(l),2); expect_true(all(l$sensitivity<0))
 expect_s3_class(openpbpk_plot(l),"ggplot")
 if(requireNamespace("lhs",quietly=TRUE)) {
   g <- openpbpk_sensitivity(minimal,method="global",n=8,end=8)
   expect_equal(nrow(g),2); expect_equal(nrow(attr(g,"design")),8)
 }
})

test_that("evaluation, NCA and reports expose evidence status", {
 s <- openpbpk_simulate(minimal)
 observed <- data.frame(time=s$data$time[1:10],concentration=s$data$C_plasma[1:10])
 e <- openpbpk_evaluate(s,observed); expect_equal(e$RMSE,0)
 expect_s3_class(openpbpk_plot(e),"ggplot")
 expect_s3_class(openpbpk_plot(e,type="residual"),"ggplot")
 expect_error(openpbpk_evaluate(s,data.frame(time=1000,concentration=1)))
 if(requireNamespace("PKNCA",quietly=TRUE)) {
  z <- openpbpk_metrics(s)
  expect_gt(z$AUC,0); expect_equal(z$Cmax,max(s$data$C_plasma))
 }
 f <- file.path(tempdir(),"report.Rmd")
 expect_true(file.exists(openpbpk_report(s,file=f)))
 expect_true(file.exists(sub("Rmd$","rds",f)))
 expect_true(any(grepl("no experimental",readLines(f))))
})
