# Run from a checkout: Rscript validation/local.R [--output=/absolute/empty/path]
# This script uses the local R installation. It never invokes GitHub Actions.
main <- function() {
 args <- commandArgs(trailingOnly=TRUE)
 script <- sub("^--file=", "", grep("^--file=", commandArgs(), value=TRUE))
 if(length(script)!=1L) stop("Run with Rscript validation/local.R")
 root <- dirname(dirname(normalizePath(script,mustWork=TRUE)))
 desc <- read.dcf(file.path(root,"DESCRIPTION"))
 package <- desc[1,"Package"]; version <- desc[1,"Version"]
 if(any(!grepl("^--output=",args)) || length(args)>1L) stop("Only --output=PATH is supported")
 output <- if(length(args)) sub("^--output=","",args) else
  file.path(root,"validation","local-results",paste0(format(Sys.time(),"%Y%m%d-%H%M%S"),"-",Sys.getpid()))
 if(dir.exists(output) && length(list.files(output,all.files=TRUE,no..=TRUE))) stop("Output directory must be empty")
 dir.create(output,recursive=TRUE,showWarnings=FALSE)
 output <- normalizePath(output,mustWork=TRUE)
 required <- c("mrgsolve","ggplot2","jsonlite","testthat","deSolve","PKNCA","lhs","sensitivity","rmarkdown","knitr")
 missing <- required[!vapply(required,requireNamespace,logical(1),quietly=TRUE)]
 if(length(missing)) stop("Install local prerequisites first: ",paste(missing,collapse=", "))
 lib <- file.path(output,"library"); dir.create(lib)
 old_wd <- getwd(); on.exit(setwd(old_wd),add=TRUE)
 old_libs <- Sys.getenv("R_LIBS",unset=NA_character_)
 on.exit(if(is.na(old_libs)) Sys.unsetenv("R_LIBS") else Sys.setenv(R_LIBS=old_libs),add=TRUE)
 Sys.setenv(R_LIBS=paste(c(lib,.libPaths()),collapse=.Platform$path.sep),
   OPENPBPK_LOCAL_ROOT=root,OPENPBPK_LOCAL_OUTPUT=output,OPENPBPK_LOCAL_LIBRARY=lib)
 setwd(output)
 r <- file.path(R.home("bin"),if(.Platform$OS.type=="windows") "R.exe" else "R")
 rscript <- file.path(R.home("bin"),if(.Platform$OS.type=="windows") "Rscript.exe" else "Rscript")
 stage <- function(name,command,arguments) {
  cat("Running",name,"...\n")
  log <- file.path(output,paste0(name,".log"))
  status <- system2(command,arguments,stdout=log,stderr=log)
  if(status!=0) stop(name," failed; see ",log)
 }
 stage("build",r,c("CMD","build",shQuote(root)))
 archive <- file.path(output,paste0(package,"_",version,".tar.gz"))
 stopifnot(file.exists(archive))
 stage("install",r,c("CMD","INSTALL",paste0("--library=",shQuote(lib)),shQuote(archive)))
 runner <- file.path(output,"run-scientific-checks.R")
 writeLines(c(
  '.libPaths(c(Sys.getenv("OPENPBPK_LOCAL_LIBRARY"),.libPaths()))',
  'library(OpenPBPK,lib.loc=Sys.getenv("OPENPBPK_LOCAL_LIBRARY"))',
  'root <- Sys.getenv("OPENPBPK_LOCAL_ROOT"); out <- Sys.getenv("OPENPBPK_LOCAL_OUTPUT")',
  'stopifnot(normalizePath(find.package("OpenPBPK"))==normalizePath(file.path(Sys.getenv("OPENPBPK_LOCAL_LIBRARY"),"OpenPBPK")))',
  'setwd(root)',
  'tests <- testthat::test_dir("tests/testthat",reporter="summary")',
  'd <- as.data.frame(tests)',
  'counts <- list(passed=sum(d$passed),failed=sum(d$failed),warnings=sum(d$warning),skipped=sum(d$skipped))',
  'stopifnot(counts$failed==0,counts$warnings==0,counts$skipped==0)',
  'source("validation/run.R")',
  'source("validation/examples.R")',
  'source("validation/extended.R")',
  'b <- openpbpk_benchmark()',
  'write.csv(b$metrics,file.path(out,"benchmark-metrics.csv"),row.names=FALSE)',
  'jsonlite::write_json(counts,file.path(out,"tests.json"),auto_unbox=TRUE,pretty=TRUE)',
  'capture.output(sessionInfo(),file=file.path(out,"sessionInfo.txt"))'
 ),runner)
 stage("scientific",rscript,shQuote(runner))
 stage("package-check",r,c("CMD","check","--no-manual",shQuote(archive)))
 check <- readLines(file.path(output,paste0(package,".Rcheck"),"00check.log"),warn=FALSE)
 if(!any(grepl("^Status: OK$",trimws(check)))) stop("Package check is not Status OK; inspect logs")
 counts <- jsonlite::read_json(file.path(output,"tests.json"),simplifyVector=TRUE)
 summary <- list(package=package,version=version,R=as.character(getRversion()),
  platform=R.version$platform,tests=counts,examples=35L,package_check="OK",
  github_actions_used=FALSE,archive=basename(archive))
 # Keep hashes independent of shell commands and relative to the checkout.
 files <- c("DESCRIPTION",file.path("R",list.files(file.path(root,"R"),pattern="[.]R$")),
            file.path("inst","models",list.files(file.path(root,"inst","models"),pattern="[.]cpp$")))
 summary$source_hashes <- as.list(stats::setNames(unname(tools::md5sum(file.path(root,files))),files))
 jsonlite::write_json(summary,file.path(output,"summary.json"),auto_unbox=TRUE,pretty=TRUE)
 cat("Local verification passed:",counts$passed,"assertions; 35 examples; R CMD check OK\n")
 cat("No GitHub Actions were invoked. Results:",output,"\n")
 invisible(output)
}
main()
