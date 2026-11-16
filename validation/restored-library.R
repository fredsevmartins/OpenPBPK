# Run after renv::restore into a fresh library. Linux CI uses no cache.
lib<-Sys.getenv("OPENPBPK_RESTORED_LIBRARY",file.path(Sys.getenv("RUNNER_TEMP"),"restored-library"))
stopifnot(dir.exists(lib))
.libPaths(c(lib,.libPaths()))
lock<-jsonlite::read_json("renv.lock",simplifyVector=FALSE)
for(n in names(lock$Packages)) {
 installed<-utils::packageVersion(n,lib.loc=lib)
 stopifnot(as.character(installed)==lock$Packages[[n]]$Version)
}
status<-system2(file.path(R.home("bin"),"R"),c("CMD","INSTALL",paste0("--library=",shQuote(lib)),"."))
stopifnot(status==0)
library(OpenPBPK,lib.loc=lib)
s<-openpbpk_simulate(openpbpk_load_model())
stopifnot(all(openpbpk_validate(s)$passed))
stopifnot(nrow(openpbpk_benchmark()$metrics)==2)
cat("Pinned versions, installed package, compilation and published case verified in restored library\n")
