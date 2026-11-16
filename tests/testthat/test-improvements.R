test_that("ODE AUC is independent of coarse output and NCA discrepancy is exposed", {
 for(m in list(minimal,whole)) {
  coarse<-openpbpk_simulate(m,delta=.1,dense=FALSE)
  fine<-openpbpk_simulate(m,delta=.001,dense=FALSE)
  a<-openpbpk_metrics(coarse);b<-openpbpk_metrics(fine)
  expect_equal(a$AUC,b$AUC,tolerance=1e-6)
  expect_false(a$nca_converged);expect_true(b$nca_converged)
  expect_warning(openpbpk_metrics(coarse,warn=TRUE),"not converged")
  expect_error(openpbpk_metrics(coarse,"Mass"),"concentration")
  expect_error(openpbpk_evaluate(coarse,data.frame(time=1,concentration=1),"DEPOT"),"concentration")
  dense<-openpbpk_simulate(m,delta=.1)
  expect_lt(openpbpk_metrics(dense)$relative_discrepancy,.01)
  expect_true(all(openpbpk_validate(dense)$passed))
  expect_equal(dense$variables$unit[dense$variables$variable=="AUC_PLASMA"],"mg*h/L")
 }
})

test_that("inactive partitions are rejected and evidence remains per parameter", {
 expect_error(openpbpk_set_compound(minimal,K_brain=3),"inactive")
 expect_error(openpbpk_sensitivity(minimal,parameters="K_brain"),"Inactive")
 md<-openpbpk_provenance(whole)
 m<-openpbpk_set_compound(whole,CLint=20,classification="observed",provenance="Test source",uncertainty_cv=c(CLint=.2))
 after<-openpbpk_provenance(m)
 expect_identical(md[md$parameter=="fu",],after[after$parameter=="fu",])
 expect_equal(after$source[after$parameter=="CLint"],"Test source")
 expect_equal(after$uncertainty_cv[after$parameter=="CLint"],.2)
 expect_equal(after$classification[after$parameter=="CLint"],"observed")
 sim<-openpbpk_simulate(m,end=2)
 expect_identical(openpbpk_provenance(m),openpbpk_provenance(sim$model))
 expect_false(openpbpk_provenance(minimal)$active[openpbpk_provenance(minimal)$parameter=="K_brain"])
 expect_true("assumed illustrative"%in%openpbpk_provenance(whole,"physiology")$classification)
 expect_equal(nrow(openpbpk_list_structures()),2)
 expect_equal(sum(openpbpk_list_models()$kind=="workflow alias"),10)
 protocol<-openpbpk_protocol(dose=50,route="oral",n=2,interval=8)
 expect_equal(openpbpk_run(minimal,protocol,end=24)$data,openpbpk_simulate_oral(minimal,dose=50,n=2,interval=8,end=24)$data)
})

test_that("whole-body network reference agrees for all amount states and plasma exposure", {
 skip_if_not_installed("deSolve")
 m<-openpbpk_set_compound(whole,BP=1.6,fa=.7,fg=.8,K_brain=2,CLrenal=3)
 for(route in c("iv","oral")) {
  s<-openpbpk_simulate(m,route=route,end=24,delta=.2)
  ref<-whole_reference(m,s$data$time,route)
  for(n in setdiff(names(ref),"time")) expect_equal(ref[[n]],s$data[[toupper(n)]],tolerance=1e-5)
 }
})

test_that("correlated populations have bounded marginals and preserve RNG", {
 set.seed(42);old<-.Random.seed
 v<-c(body_weight=.2,CLint=.3,fu=.2)
 corr<-diag(3);corr[1,2]<-corr[2,1]<-.7
 pop<-openpbpk_population(whole,n=60,variability=v,correlation=corr,seed=13,end=1,delta=.5)
 expect_identical(.Random.seed,old)
 expect_true(all(pop$parameters$body_weight>=40 & pop$parameters$body_weight<=200))
 expect_true(all(pop$parameters$fu>0 & pop$parameters$fu<=1))
 expect_gt(stats::cor(log(pop$parameters$body_weight),log(pop$parameters$CLint)),.4)
 again<-openpbpk_population(whole,n=60,variability=v,correlation=corr,seed=13,end=1,delta=.5)
 expect_identical(pop$data,again$data)
 expect_error(openpbpk_population(minimal,n=2,variability=c(K_brain=.1)),"Inactive")
 expect_error(openpbpk_population(whole,n=2,variability=v,correlation=matrix(1,3,3)),"positive definite")
 u<-openpbpk_uncertainty(minimal,n_outer=2,n_inner=3,seed=4,end=1)
 expect_equal(length(unique(u$data$uncertainty_draw)),2)
 expect_equal(nrow(u$outer_parameters),2)
 expect_equal(nrow(u$parameters),6)
 expect_identical(.Random.seed,old)
})

test_that("Sobol uses package estimators and reports unmodified indices", {
 skip_if_not_installed("sensitivity")
 set.seed(31);old<-.Random.seed
 s<-openpbpk_sensitivity(minimal,method="sobol",n=32,nboot=0,end=8)
 expect_equal(nrow(s),2)
 expect_true(all(is.finite(s$sensitivity)))
 expect_true(all(is.finite(s$total_order)))
 expect_equal(s$total_order,attr(s,"estimates")$total$original)
 expect_identical(.Random.seed,old)
 expect_s3_class(openpbpk_plot(s),"ggplot")
 expect_error(openpbpk_sensitivity(minimal,parameters="ka"),"route='oral'")
})

test_that("nested uncertainty plots preserve the outer grouping", {
 u<-openpbpk_uncertainty(minimal,n_outer=2,n_inner=2,end=1)
 expect_s3_class(openpbpk_plot(u),"ggplot")
})

test_that("physiology evidence only labels transformed parameters as estimated", {
 m<-openpbpk_set_physiology(whole,gfr_scale=.5)
 p<-openpbpk_provenance(m,"physiology")
 expect_equal(p$classification[p$parameter=="gfr"],"estimated")
 expect_equal(p$classification[p$parameter=="hematocrit"],"literature-derived")
 expect_equal(p$classification[p$parameter=="V_liver"],"literature-derived")
 expect_equal(p$classification[p$parameter=="blood_arterial_fraction"],"assumed illustrative")
})
