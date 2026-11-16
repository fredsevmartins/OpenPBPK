.theoph_model <- function(base, coefficients, weight) {
 m<-openpbpk_set_physiology(base,body_weight=weight)
 m<-openpbpk_set_compound(m,name="Theophylline benchmark",fu=1,BP=1,fa=1,fg=1,
  filtration=0,CLrenal=0,provenance="Benchmark simplifying assumptions, not measured theophylline parameters")
 k<-grep("^K_",names(openpbpk_parameters(m)),value=TRUE)
 values<-c(list(CLint=coefficients[["CLint"]]*(weight/70)^.75,ka=coefficients[["ka"]]),
           stats::setNames(rep(list(coefficients[["K_shared"]]),length(k)),k))
 do.call(openpbpk_set_compound,c(list(model=m,classification="estimated",
  provenance="Estimated from Theoph calibration subjects 2,3,4,5,6,8; common Kp and apparent intrinsic clearance"),values))
}

#' Reproduce a published theophylline case with held-out subjects
#' @export
openpbpk_benchmark <- function(case="theophylline", refit=FALSE, output_dir=NULL) {
 if(!identical(case,"theophylline")) stop("Available benchmark: theophylline")
 path<-system.file("benchmarks","theophylline",package="OpenPBPK")
 observed<-utils::read.csv(file.path(path,"observed.csv"),colClasses=c(Subject="character"))
 # Nonzero predose concentrations violate the zero-initial-state benchmark.
 excluded<-c("1","7","10");train<-c("2","3","4","5","6","8");test<-c("9","11","12")
 eligible<-observed[!observed$Subject%in%excluded,]
 base<-openpbpk_load_model("whole_body")
 predict_subjects<-function(coefficients,subjects) {
  do.call(rbind,lapply(subjects,function(id) {
   d<-eligible[eligible$Subject==id,]
   m<-.theoph_model(base,coefficients,d$Wt[1])
   s<-openpbpk_simulate_oral(m,dose=d$Dose[1]*d$Wt[1],end=max(d$Time),
      delta=max(d$Time),times=d$Time,dense=FALSE)
   data.frame(subject=id,time=d$Time,concentration=d$conc,
      predicted=stats::approx(s$data$time,s$data$C_plasma,xout=d$Time)$y)
  }))
 }
 optimization<-NULL
 if(isTRUE(refit)) {
  objective<-function(logtheta) {
   theta<-stats::setNames(exp(logtheta),c("CLint","ka","K_shared"))
   d<-predict_subjects(theta,train)
   mean((d$concentration-d$predicted)^2)
  }
  fit<-stats::optim(log(c(CLint=3,ka=1.5,K_shared=.5)),objective,method="L-BFGS-B",
     lower=log(c(.01,.05,.05)),upper=log(c(100,10,5)),control=list(maxit=200,factr=1e7))
  if(fit$convergence!=0) stop("Benchmark calibration did not converge: ",fit$message)
  coefficients<-stats::setNames(exp(fit$par),c("CLint","ka","K_shared"))
  optimization<-list(convergence=fit$convergence,objective=fit$value,method="stats::optim L-BFGS-B")
 } else {
  file<-file.path(path,"reference-fit.json")
  if(!file.exists(file)) stop("No frozen reference fit; use refit=TRUE")
  reference<-jsonlite::read_json(file,simplifyVector=TRUE)
  coefficients<-unlist(reference$coefficients)
 }
 predictions<-predict_subjects(coefficients,c(train,test))
 predictions$split<-ifelse(predictions$subject%in%train,"calibration","held-out within-study")
 predictions$residual<-predictions$concentration-predictions$predicted
 metrics<-do.call(rbind,lapply(unique(predictions$split),function(split) {
  d<-predictions[predictions$split==split,];positive<-d$concentration>0 & d$predicted>0
  data.frame(split=split,n_subjects=length(unique(d$subject)),n_observations=nrow(d),
    RMSE=sqrt(mean(d$residual^2)),bias=mean(d$residual),
    AAFE=exp(mean(abs(log(d$predicted[positive]/d$concentration[positive])))))
 }))
 limitations<-paste("Within-study held-out assessment, not external validation.",
   "Subjects 1,7,10 excluded for nonzero predose concentration; zero initial amounts assumed.",
   "Observed serum concentrations treated as plasma; adult physiology assumed because age is unavailable.",
   "fu=BP=fa=fg=1, no renal clearance; common tissue Kp; CLint scaled as weight^0.75.",
   "Fitted clearance and partition parameters are apparent, not independently measured or tissue-validated.",
   "Do not interpret this case as general clinical predictive validation.")
 result<-structure(list(case=case,coefficients=coefficients,data=predictions,metrics=metrics,
  calibration_subjects=train,held_out_subjects=test,excluded_subjects=excluded,
  optimization=optimization,limitations=limitations,
  source="datasets::Theoph (R 4.5.0); Boeckmann, Sheiner & Beal (1994), NONMEM Users Guide Part V; study by Robert Upton"),
  class="openpbpk_benchmark")
 if(!is.null(output_dir)) {
  dir.create(output_dir,recursive=TRUE,showWarnings=FALSE)
  utils::write.csv(predictions,file.path(output_dir,"predictions.csv"),row.names=FALSE)
  utils::write.csv(metrics,file.path(output_dir,"metrics.csv"),row.names=FALSE)
  payload<-result[c("coefficients","calibration_subjects","held_out_subjects","excluded_subjects","optimization","limitations","source")]
  payload$coefficients<-as.list(coefficients)
  jsonlite::write_json(payload,
    file.path(output_dir,"reference-fit.json"),auto_unbox=TRUE,pretty=TRUE,digits=16)
 }
 result
}
