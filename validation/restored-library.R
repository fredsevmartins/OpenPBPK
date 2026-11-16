# Run after renv::restore into a fresh library. Linux CI uses no cache.
lib<-Sys.getenv("OPENPBPK_RESTORED_LIBRARY",file.path(Sys.getenv("RUNNER_TEMP"),"restored-library"))
stopifnot(dir.exists(lib))
.libPaths(c(lib,.libPaths()))
lock<-jsonlite::read_json("renv.lock",simplifyVector=FALSE)
stopifnot(as.character(getRversion())==lock$R$Version)
for(n in names(lock$Packages)) {
 # renv correctly reuses matching recommended packages supplied by R itself.
 locations<-c(lib,file.path(R.home(),"library"))
 installed<-utils::packageVersion(n,lib.loc=locations)
 if(installed!=package_version(lock$Packages[[n]]$Version))
  stop("Restored version mismatch for ",n,": ",installed," versus ",lock$Packages[[n]]$Version)
}
status<-system2(file.path(R.home("bin"),"R"),c("CMD","INSTALL",paste0("--library=",shQuote(lib)),"."))
stopifnot(status==0)
library(OpenPBPK,lib.loc=lib)
s<-openpbpk_simulate(openpbpk_load_model())
stopifnot(all(openpbpk_validate(s)$passed))
stopifnot(nrow(openpbpk_benchmark()$metrics)==2)
cat("Pinned versions, installed package, compilation and published case verified in restored library\n")
