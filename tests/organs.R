# mrgsolve launches R CMD SHLIB from a different working directory.
if (identical(Sys.getenv("R_TESTS"), "startup.Rs")) Sys.unsetenv("R_TESTS")
library(OpenPBPK)
near <- function(x,y) stopifnot(isTRUE(all.equal(unname(x),unname(y),tolerance=1e-7)))
reject <- function(x) stopifnot(inherits(try(x,silent=TRUE),"try-error"))
for (kind in c("whole_body","minimal_pbpk")) {
  m <- openpbpk_load_model(kind)
  minimal <- kind=="minimal_pbpk"
  b <- openpbpk_set_physiology(m,body_weight=84,flow_scale=1.1)
  q <- if (minimal) c(liver=93,kidney=77) else c(hepatic_artery=20,gut=73,kidney=77)
  x <- openpbpk_set_organs(b,c(liver=2,kidney=.35),q,"Illustrative test")
  p <- x$physiology
  near(sum(p$volumes),sum(b$physiology$volumes))
  near(sum(p$flows),p$cardiac_output)
  near(sum(p$flows[c("hepatic_artery","gut")]),93)
  near(p$flows["kidney"],77)
  near(p$gfr,b$physiology$gfr)
  near(openpbpk_parameters(x)$V_liver,2)
  near(openpbpk_ivive(x,"microsomes",1,1,1)$liver_g,2100)
  if (minimal) {
    near(openpbpk_parameters(x)$Q_rest,p$cardiac_output-170)
    near(p$volumes["muscle"]/p$volumes["lung"],b$physiology$volumes["muscle"]/b$physiology$volumes["lung"])
  }
  x <- openpbpk_set_compound(x,CLint=0,filtration=0,K_kidney=3)
  expected <- openpbpk_vss(openpbpk_set_compound(b,K_kidney=3)) +
    (2-b$physiology$volumes["liver"]) + 2*(.35-b$physiology$volumes["kidney"])
  near(openpbpk_vss(x),expected)
  sim <- openpbpk_simulate(x,dose=100,route="iv",end=480,delta=1)
  stopifnot(all(openpbpk_validate(sim)$passed))
  near(tail(sim$data$C_plasma,1),100/expected)
  path <- tempfile()
  openpbpk_write_scenario(sim,path)
  restored <- openpbpk_read_scenario(path)
  near(restored$data$C_plasma,sim$data$C_plasma)
  md <- openpbpk_provenance(restored$model,"physiology")
  stopifnot(grepl("Illustrative test",md$source[md$parameter=="V_liver"]))
  reject(openpbpk_set_organs(m,c(liver=100),source="test"))
  reject(openpbpk_set_organs(m,c(liver=-1),source="test"))
  reject(openpbpk_set_organs(m,flows_L_h=c(kidney=400),source="test"))
  reject(openpbpk_set_organs(m,flows_L_h=c(lung=30),source="test"))
  reject(openpbpk_set_organs(m,c(rest=1),source="test"))
  reject(openpbpk_set_organs(m,c(liver=2,liver=3),source="test"))
  reject(openpbpk_set_organs(m,c(liver=2),source=" "))
}
