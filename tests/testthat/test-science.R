test_that("source physiology and flow routing are internally consistent", {
 p <- openpbpk_physiology()
 expect_equal(p$body_weight,70)
 expect_equal(sum(p$flows),p$cardiac_output)
 expect_true(all(p$volumes>0)); expect_true(all(p$flows>0))
 expect_equal(p$volumes[["liver"]],70*.02448)
 expect_equal(p$blood_volume,70*42.86/1000/(1-.44))
 for(m in list(minimal,whole)) {
   pars <- openpbpk_parameters(m)
   expect_equal(sum(unlist(pars[grep("^V_",names(pars))])),sum(p$volumes)+p$blood_volume)
 }
})

test_that("all configurations compile and share documented structures", {
 r <- openpbpk_list_models(); expect_equal(nrow(r),12)
 for(n in r$model) expect_s3_class(openpbpk_load_model(n),"openpbpk_model")
})

test_that("mass and positivity hold across routes, BP and dosing schedules", {
 for(m in list(minimal,whole)) for(bp in c(.6,1,2)) {
   m <- openpbpk_set_compound(m,BP=bp,fa=.7,fg=.8)
   for(route in c("iv","oral")) {
    s <- openpbpk_simulate(m,route=route,n=3,interval=8,end=24,delta=.25)
    expect_true(all(openpbpk_validate(s)$passed))
   }
   s <- openpbpk_simulate_iv(m,infusion=3,n=3,interval=8,end=24)
   expect_true(all(openpbpk_validate(s)$passed))
 }
})

test_that("solver refinement and dose proportionality hold", {
 for(m in list(minimal,whole)) {
  a <- openpbpk_simulate(m,end=24); b <- openpbpk_simulate(m,end=24,rtol=1e-10,atol=1e-12)
  expect_equal(a$data$C_plasma,b$data$C_plasma,tolerance=1e-6)
  c <- openpbpk_simulate(m,dose=200,end=24)
  expect_equal(c$data$C_plasma,2*a$data$C_plasma,tolerance=1e-6)
 }
})

test_that("closed system reaches the analytical partition equilibrium", {
 for(m in list(minimal,whole)) {
  m <- openpbpk_set_compound(m,CLint=0,CLrenal=0,filtration=0,BP=1.7)
  s <- openpbpk_simulate(m,end=1000,delta=10)
  pars <- openpbpk_parameters(m)
  tissues <- sub("^K_","",grep("^K_",names(pars),value=TRUE))
  effective <- m$physiology$blood_volume*m$compound$BP + sum(vapply(tissues,function(t) pars[[paste0("V_",t)]]*pars[[paste0("K_",t)]],numeric(1)))
  expect_equal(tail(s$data$C_plasma,1),100/effective,tolerance=1e-6)
  expect_true(all(openpbpk_validate(s)$passed))
 }
})

test_that("deSolve independently reproduces minimal amount equations", {
 skip_if_not_installed("deSolve")
 m <- openpbpk_set_compound(minimal,BP=1.5,fa=.8,fg=.9)
 p <- openpbpk_parameters(m)
 rhs <- function(t,a,p) {
  cb <- a[1]/p$V_blood
  ct <- a[2:4]/c(p$V_liver,p$V_kidney,p$V_rest)
  flux <- c(p$Q_liver,p$Q_kidney,p$Q_rest)*(cb-ct*p$BP/c(p$K_liver,p$K_kidney,p$K_rest))
  h <- p$fu*p$CLint*ct[1]/p$K_liver
  r <- (p$fu*p$GFR+p$CLrenal)*ct[2]/p$K_kidney
  absorb <- p$ka*a[5]*p$fa*p$fg
  list(c(-sum(flux),flux[1]+absorb-h,flux[2]-r,flux[3],-p$ka*a[5],h,r,p$ka*a[5]*(1-p$fa*p$fg)))
 }
 for(route in c("iv","oral")) {
  s <- openpbpk_simulate(m,route=route,end=24,delta=.25)
  y <- c(if(route=="iv") 100 else 0,0,0,0,if(route=="oral") 100 else 0,0,0,0)
  ref <- deSolve::ode(y,times=s$data$time,func=rhs,parms=p,rtol=1e-10,atol=1e-12)
  expect_equal(as.numeric(ref[,2]/p$V_blood/p$BP),s$data$C_plasma,tolerance=1e-6)
 }
})

test_that("analytical well-stirred AUC and oral first pass agree", {
 for(m in list(minimal,whole)) {
  m <- openpbpk_set_compound(m,CLint=100,fu=.5,BP=1.3,fa=.8,fg=.7)
  p <- openpbpk_parameters(m)
  qh <- if(m$structure=="minimal") p$Q_liver else p$Q_hepatic_artery+p$Q_gut
  qk <- p$Q_kidney; h <- p$fu*p$CLint; r <- p$fu*p$GFR+p$CLrenal
  eh <- h/(qh*p$BP+h); clr <- qk*r/(qk*p$BP+r)
  # Fine output near the bolus is necessary for trapezoidal quadrature.
  iv <- openpbpk_simulate_iv(m,end=240,delta=.005)
  oral <- openpbpk_simulate_oral(m,end=240,delta=.005)
  ai <- OpenPBPK:::.auc(iv$data$time,iv$data$C_plasma)
  ao <- OpenPBPK:::.auc(oral$data$time,oral$data$C_plasma)
  expect_equal(ai,100/(p$BP*(qh*eh+clr)),tolerance=.002)
  expect_equal(ao/ai,p$fa*p$fg*(1-eh),tolerance=.002)
 }
})

test_that("zero dosing retains zero initial amounts and invalid physiology is rejected", {
 for(m in list(minimal,whole)) {
  s <- openpbpk_simulate(m,dose=0,end=1)
  expect_true(all(s$data$Mass==0))
  expect_true(all(s$data$C_plasma==0))
 }
 bad <- whole; bad$physiology$flows[1] <- -1
 expect_error(openpbpk_simulate(bad),"Invalid physiology")
 bad <- whole; bad$physiology$flows[1] <- 1
 expect_error(openpbpk_simulate(bad),"flow balance")
})

test_that("standalone mrgsolve defaults match sourced API parameters", {
 for(m in list(minimal,whole)) {
  expected <- openpbpk_parameters(m)
  defaults <- mrgsolve::param(m$engine)
  for(n in names(expected)) expect_equal(defaults[[n]],expected[[n]],tolerance=1e-12)
 }
})
