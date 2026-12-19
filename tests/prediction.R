# mrgsolve launches R CMD SHLIB from a different working directory.
if (identical(Sys.getenv("R_TESTS"), "startup.Rs")) Sys.unsetenv("R_TESTS")
library(OpenPBPK)
near <- function(a,b) stopifnot(isTRUE(all.equal(unname(a),unname(b),tolerance=1e-7)))
whole <- openpbpk_load_model("whole_body")
small <- openpbpk_load_model("minimal_pbpk")
# Analytical liver check, uncharged, P=1, membrane affinity=1, fu=1.
free <- openpbpk_set_compound(whole,fu=1)
k <- openpbpk_predict_kp(free,"neutral",0,MA=1)
near(k$kp$poulin[1],(.751+.0348+.0252)/(.945+.0035+.00225))
near(k$kp$berezhkovskiy[1],k$kp$poulin[1])
near(k$kp$rodgers[1],.481+.161+.0135+.0238)
near(k$kp$schmitt[1],.23*(1-.06951*.63)+.77*(.7244+.09231*1.00001+(.163+.0221)*.1833))
for (assay in c("microsomes","hepatocytes")) {
  s <- openpbpk_ivive(whole,assay,10,40,.5)
  near(s$liver_g,1799.28)
  near(s$CLint_L_h,86.36544)
}
stopifnot(inherits(try(openpbpk_predict_kp(whole,"acid",1),silent=TRUE),"try-error"),
          inherits(try(openpbpk_ivive(small,"microsomes",1,1,0),silent=TRUE),"try-error"))
for (type in c("acid","base")) {
  a <- openpbpk_predict_kp(whole,type,2,7.4)
  b <- openpbpk_predict_kp(small,type,2,7.4)
  near(a$neutral_fraction_7_4,.5)
  near(unlist(a$Vss_L),unlist(b$Vss_L))
}
for (m in list(whole,small)) {
  m <- openpbpk_set_compound(m,filtration=0,CLint=0,BP=1.1)
  a <- openpbpk_predict_kp(m,"acid",1,5)
  for (key in names(a$Vss_L)) {
    params <- setNames(as.list(a$kp[[key]]),paste0("K_",a$kp$tissue))
    model <- do.call(openpbpk_set_compound,c(list(m),params))
    near(openpbpk_vss(model),a$Vss_L[[key]])
    sim <- openpbpk_simulate(model,dose=100,route="iv",end=240,delta=1)
    stopifnot(all(openpbpk_validate(sim)$passed))
    near(tail(sim$data$C_plasma,1),100/a$Vss_L[[key]])
  }
}
