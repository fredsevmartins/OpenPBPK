.auc <- function(t,c) sum(diff(t)*(head(c,-1)+tail(c,-1))/2)

#' Exposure metrics using PKNCA
#' @export
openpbpk_metrics <- function(result, compartment="C_plasma") {
 if(!requireNamespace("PKNCA",quietly=TRUE)) stop("Install PKNCA")
 d <- result$data
 if(!compartment %in% names(d)) stop("Unknown concentration")
 data.frame(compartment=compartment, AUC=as.numeric(PKNCA::pk.calc.auc(d[[compartment]],d$time, interval=range(d$time),options=list(auc.method="linear"))),
  Cmax=as.numeric(PKNCA::pk.calc.cmax(d[[compartment]])),
  Tmax=d$time[which.max(d[[compartment]])], units="mg*h/L; mg/L; h")
}

#' Simulate a reproducible illustrative adult virtual population
#' @export
openpbpk_population <- function(model, n=20L, seed=1L, cv=0.2, ...) {
 .scalar(n,"n",1); if(n!=as.integer(n)) stop("n must be integer")
 .scalar(cv,"cv",strict=TRUE)
 old <- if(exists(".Random.seed",.GlobalEnv)) get(".Random.seed",.GlobalEnv) else NULL
 on.exit(if(is.null(old)) {if(exists(".Random.seed",.GlobalEnv)) rm(".Random.seed",envir=.GlobalEnv)} else assign(".Random.seed",old,.GlobalEnv))
 set.seed(seed)
 sdlog <- sqrt(log1p(cv^2))
 draws <- matrix(stats::rlnorm(n*3,-sdlog^2/2,sdlog),ncol=3)
 # Sample weight from its explicitly truncated adult distribution.
 bounds <- stats::plnorm(c(40,200)/model$physiology$body_weight,-sdlog^2/2,sdlog)
 draws[,1] <- stats::qlnorm(stats::runif(n,bounds[1],bounds[2]),-sdlog^2/2,sdlog)
 profiles <- vector("list",n); parameters <- vector("list",n)
 for(i in seq_len(n)) {
   bw <- model$physiology$body_weight*draws[i,1]
   if(bw<40 || bw>200) stop("Population draw outside adult 40-200 kg; reduce cv")
   m <- openpbpk_set_physiology(model,body_weight=bw,flow_scale=draws[i,2])
   m <- openpbpk_set_compound(m,CLint=model$compound$CLint*draws[i,3],provenance="Illustrative independent lognormal variability")
   d <- openpbpk_simulate(m,...)$data; d$individual <- i; profiles[[i]] <- d
   parameters[[i]] <- data.frame(individual=i,body_weight=bw,flow_scale=draws[i,2],CLint=m$compound$CLint)
 }
 structure(list(data=do.call(rbind,profiles),parameters=do.call(rbind,parameters),seed=seed,
   model=model,assumptions="Independent lognormal adult variability; weight truncated to 40-200 kg; CV user-assumed, no demographic validation"),class="openpbpk_population")
}

#' Local or global sensitivity of plasma exposure
#' @export
openpbpk_sensitivity <- function(model, parameters=c("CLint","fu"), method=c("local","global"),
 fraction=0.1, n=32L, seed=1L, ...) {
 method <- match.arg(method); .scalar(fraction,"fraction",strict=TRUE)
 if(fraction>=1) stop("fraction must be <1")
 if(any(!parameters %in% c("CLint","CLrenal","fu","BP","ka",grep("^K_",names(model$compound),value=TRUE)))) stop("Unsupported sensitivity parameter")
 base <- unlist(model$compound[parameters]); if(any(base<=0)) stop("Sensitivity requires positive reference values")
 score <- function(v) {
   args <- c(list(model=model),as.list(stats::setNames(v,parameters)))
   m <- do.call(openpbpk_set_compound,args)
   d <- openpbpk_simulate(m,...)$data; .auc(d$time,d$C_plasma)
 }
 if(method=="local") {
   y0 <- score(base)
   if(y0<=0) stop("Exposure must be positive")
   return(do.call(rbind,lapply(seq_along(base),function(i) {
     lo <- hi <- base; lo[i] <- base[i]*(1-fraction); hi[i] <- base[i]*(1+fraction)
     data.frame(parameter=parameters[i],sensitivity=(score(hi)-score(lo))/(2*fraction*y0),method="Central finite difference elasticity of AUC")
   })))
 }
 if(!requireNamespace("lhs",quietly=TRUE)) stop("Install lhs")
 .scalar(n,"n",4); if(n!=as.integer(n)) stop("n must be integer")
 old <- if(exists(".Random.seed",.GlobalEnv)) get(".Random.seed",.GlobalEnv) else NULL
 on.exit(if(is.null(old)) {if(exists(".Random.seed",.GlobalEnv)) rm(".Random.seed",envir=.GlobalEnv)} else assign(".Random.seed",old,.GlobalEnv))
 set.seed(seed)
 x <- lhs::randomLHS(n,length(base)); x <- sweep(1-fraction+2*fraction*x,2,base,"*")
 y <- apply(x,1,score)
 ans <- data.frame(parameter=parameters,sensitivity=vapply(seq_along(base),function(i) stats::cor(x[,i],y,method="spearman"),numeric(1)),
  method="Global Latin hypercube Spearman screening (not variance decomposition)")
 attr(ans,"design") <- data.frame(x,AUC=y); ans
}

#' Compare predictions with observed data in h and mg/L
#' @export
openpbpk_evaluate <- function(result, observed, compartment="C_plasma") {
 if(!all(c("time","concentration")%in%names(observed))) stop("Observed data need time and concentration")
 if(!nrow(observed) || any(!is.finite(as.matrix(observed[c("time","concentration")])))) stop("Finite observed data required")
 if(any(observed$concentration<0)) stop("Negative observed concentration")
 if(!compartment%in%names(result$data)) stop("Unknown concentration")
 pred <- stats::approx(result$data$time,result$data[[compartment]],xout=observed$time,rule=1)$y
 if(anyNA(pred)) stop("Observed times outside simulation range")
 d <- data.frame(observed,predicted=pred,residual=observed$concentration-pred)
 structure(list(data=d,RMSE=sqrt(mean(d$residual^2)),bias=mean(d$residual),
  model=result$model$name,units="h and mg/L",status="Comparison only; evidence quality must be assessed separately"),class="openpbpk_evaluation")
}

#' Combine named model or scenario predictions
#' @export
openpbpk_compare <- function(...) {
 x <- list(...)
 if(!length(x) || any(!vapply(x,inherits,logical(1),"openpbpk_result"))) stop("Supply simulation results")
 labels <- names(x); if(is.null(labels)) labels <- paste0("scenario_",seq_along(x))
 do.call(rbind,lapply(seq_along(x),function(i) data.frame(time=x[[i]]$data$time,C_plasma=x[[i]]$data$C_plasma,scenario=labels[i])))
}

#' Plot concentrations, evaluations, sensitivities or population intervals
#' @export
openpbpk_plot <- function(result, tissues="C_plasma", log=FALSE,
 type=c("profile","exposure","residual","distribution")) {
 type <- match.arg(type)
 if(inherits(result,"openpbpk_result")) {
  if(any(!tissues %in% grep("^C_",names(result$data),value=TRUE))) stop("Unknown tissue concentration")
  d <- do.call(rbind,lapply(tissues,function(t) data.frame(time=result$data$time,concentration=result$data[[t]],tissue=t)))
  if(type=="exposure") {
   z <- do.call(rbind,lapply(tissues,function(t) data.frame(tissue=t,AUC=.auc(result$data$time,result$data[[t]]))))
   return(ggplot2::ggplot(z,ggplot2::aes(x=tissue,y=AUC))+ggplot2::geom_col()+ggplot2::labs(y="Exposure (mg h/L)",title=result$model$name)+ggplot2::theme_bw())
  }
  if(log) d <- d[d$concentration>0,,drop=FALSE]
  p <- ggplot2::ggplot(d,ggplot2::aes(x=time,y=concentration,colour=tissue))+ggplot2::geom_line()+
    ggplot2::labs(x="Time (h)",y="Concentration (mg/L)",title=result$model$name,
      caption="Perfusion-limited; illustrative compound; no clinical validation")
 } else if(inherits(result,"openpbpk_population")) {
  if(type=="distribution") {
   z <- stats::aggregate(C_plasma~individual,result$data,max)
   return(ggplot2::ggplot(z,ggplot2::aes(x=C_plasma))+ggplot2::geom_histogram(bins=15)+ggplot2::labs(x="Individual plasma Cmax (mg/L)",y="Count",title=result$model$name)+ggplot2::theme_bw())
  }
  qs <- stats::aggregate(C_plasma~time,result$data,function(x) stats::quantile(x,c(.05,.5,.95)))
  d <- data.frame(time=qs$time,lo=qs$C_plasma[,1],med=qs$C_plasma[,2],hi=qs$C_plasma[,3])
  if(log) d <- d[d$lo>0,,drop=FALSE]
  p <- ggplot2::ggplot(d,ggplot2::aes(x=time,y=med))+ggplot2::geom_ribbon(ggplot2::aes(ymin=lo,ymax=hi),alpha=.2)+ggplot2::geom_line()+ggplot2::labs(x="Time (h)",y="Venous plasma (mg/L)",title=result$model$name,caption="Median and 5th-95th percentiles; illustrative adult variability")
 } else if(inherits(result,"openpbpk_evaluation")) {
  if(type=="residual") return(ggplot2::ggplot(result$data,ggplot2::aes(x=time,y=residual))+ggplot2::geom_point()+ggplot2::geom_hline(yintercept=0)+ggplot2::labs(x="Time (h)",y="Observed - predicted (mg/L)",title=result$model)+ggplot2::theme_bw())
  return(ggplot2::ggplot(result$data,ggplot2::aes(x=predicted,y=concentration))+ggplot2::geom_point()+ggplot2::geom_abline(slope=1,intercept=0)+ggplot2::labs(x="Predicted (mg/L)",y="Observed (mg/L)",title=result$model)+ggplot2::theme_bw())
 } else if(is.data.frame(result) && "sensitivity"%in%names(result)) {
  return(ggplot2::ggplot(result,ggplot2::aes(x=reorder(parameter,sensitivity),y=sensitivity))+ggplot2::geom_col()+ggplot2::coord_flip()+ggplot2::labs(x="Parameter",y="Sensitivity (dimensionless)",title=unique(result$method))+ggplot2::theme_bw())
 } else if(is.data.frame(result) && "scenario"%in%names(result)) {
  p <- ggplot2::ggplot(result,ggplot2::aes(x=time,y=C_plasma,colour=scenario))+ggplot2::geom_line()+ggplot2::labs(x="Time (h)",y="Plasma (mg/L)",title="OpenPBPK scenario comparison")
 } else stop("Unsupported plot input")
 p <- p+ggplot2::theme_bw()
 if(log) p <- p+ggplot2::scale_y_log10()
 p
}

#' Check amount accounting and nonnegative states
#' @export
openpbpk_validate <- function(result, tolerance=1e-5) {
 .scalar(tolerance,"tolerance",strict=TRUE)
 d <- result$data; cfg <- result$dosing
 input <- vapply(d$time,function(t) {
   times <- seq(0,by=cfg$interval,length.out=cfg$n)
   if(cfg$infusion>0) sum(pmin(pmax((t-times)/cfg$infusion,0),1))*cfg$dose
   else sum(times<=t+1e-9)*cfg$dose
 },numeric(1))
 states <- intersect(c("BLOOD","ART","VEN","LUNG","LIVER","KIDNEY","MUSCLE","ADIPOSE","BRAIN","GUT","REST","DEPOT","ELIM_H","ELIM_R","LOSS"),names(d))
 err <- max(abs(d$Mass-input))
 p <- result$model$physiology
 flowerr <- abs(sum(p$flows)-p$cardiac_output)
 data.frame(check=c("mass_balance_mg","nonnegative_amount_mg","flow_balance_L_h"),
  error=c(err,max(0,-min(as.matrix(d[states]))),flowerr),
  passed=c(err<=tolerance*max(1,max(input)),min(as.matrix(d[states]))>=-tolerance,flowerr<tolerance))
}

#' Write a reproducible scientific report and optional rendered document
#' @export
openpbpk_report <- function(result, file="openpbpk-report.Rmd", format=c("source","html","pdf")) {
 format <- match.arg(format)
 if(tolower(tools::file_ext(file))!="rmd") stop("file must have .Rmd extension")
 dir.create(dirname(file),recursive=TRUE,showWarnings=FALSE)
 payload <- paste0(tools::file_path_sans_ext(basename(file)),".rds")
 saveRDS(result,file.path(dirname(file),payload))
 jsonlite::write_json(list(model=result$model$name, dosing=result$dosing, solver=result$solver,
   physiology=result$model$physiology, compound=result$model$compound, versions=result$versions),
   file.path(dirname(file),paste0(tools::file_path_sans_ext(basename(file)),".json")),
   pretty=TRUE,auto_unbox=TRUE,na="null")
 equations <- readLines(system.file("templates","equations.md",package="OpenPBPK"),warn=FALSE)
 lines <- c("---","title: 'OpenPBPK scientific report'",paste0("output: ",if(format=="pdf") "pdf_document" else "html_document"),"---","",
  "```{r setup, include=FALSE}","library(OpenPBPK)",paste0("result <- readRDS(",deparse(payload),")"),"```","",
  "## Model and assumptions","```{r}","result$model$name","result$model$physiology","result$model$compound","```",
  "## Equations",equations,"## Dosing and numerical methods","```{r}","result$dosing","result$solver","result$versions","```",
  "## Results","```{r}","head(result$data)","openpbpk_plot(result)","```",
  "## Numerical verification","```{r}","openpbpk_validate(result)","```",
  "## Limitations","Reference adult physiology and hypothetical compound; no experimental or clinical validation.",
  "Solubility, ionization and lipophilicity are metadata, not automatic mechanistic predictions.",
  "## Software environment","```{r}","sessionInfo()","```")
 writeLines(lines,file)
 if(format!="source") {
  if(!requireNamespace("rmarkdown",quietly=TRUE)) stop("Install rmarkdown; source and RDS were saved")
  return(rmarkdown::render(file,quiet=TRUE,envir=new.env(parent=globalenv())))
 }
 invisible(normalizePath(file))
}
