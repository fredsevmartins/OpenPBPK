library(OpenPBPK)
dir.create("validation/evidence",showWarnings=FALSE)
packages <- c("mrgsolve","deSolve","PKNCA","ggplot2","dplyr","tidyr","sensitivity","lhs","testthat","jsonlite","units","rmarkdown","renv","httk")
audit <- do.call(rbind,lapply(packages,function(p) {
 if(!requireNamespace(p,quietly=TRUE)) return(data.frame(package=p,version=NA,license=NA,status="Not installed; not required for implemented workflows"))
 d <- utils::packageDescription(p)
 data.frame(package=p,version=d$Version,license=d$License,status="Installed")
}))
utils::write.csv(audit,"validation/evidence/dependencies.csv",row.names=FALSE)
capture.output(sessionInfo(),file="validation/evidence/sessionInfo.txt")
rows <- list();traces <- list()
for(n in c("minimal_pbpk","whole_body")) {
 m <- openpbpk_load_model(n)
 for(route in c("iv","oral")) {
  s <- openpbpk_simulate(m,route=route)
  check <- openpbpk_validate(s);check$model <- n;check$route <- route
  rows[[paste(n,route)]] <- check
  z <- s$data[c("time","C_plasma","C_liver","C_kidney","Mass")]
  z$model <- n;z$route <- route;traces[[paste(n,route)]] <- z
 }
}
utils::write.csv(do.call(rbind,rows),"validation/evidence/accounting.csv",row.names=FALSE)
utils::write.csv(do.call(rbind,traces),"inst/extdata/reference-traces.csv",row.names=FALSE)
# These traces are reproducibility artifacts, not independent experimental observations.
