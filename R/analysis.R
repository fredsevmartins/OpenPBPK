# Keep random draws reproducible without changing the caller's RNG state.
.rng_restore <- function() {
 old <- if(exists(".Random.seed",.GlobalEnv)) get(".Random.seed",.GlobalEnv) else NULL
 function() {
  if(is.null(old)) { if(exists(".Random.seed",.GlobalEnv)) rm(".Random.seed",envir=.GlobalEnv) }
  else assign(".Random.seed",old,.GlobalEnv)
 }
}

.draw_parameters <- function(model, n, cvs, correlation=NULL) {
 if(!is.numeric(cvs) || !length(cvs) || is.null(names(cvs)) || anyDuplicated(names(cvs)) ||
    any(!is.finite(cvs)) || any(cvs<0)) stop("Use unique named nonnegative coefficients of variation")
 supported <- c("body_weight","flow_scale",intersect(names(model$compound),.active_compound(model)))
 if(any(!names(cvs)%in%supported)) stop("Inactive or unsupported population parameter")
 center <- c(body_weight=model$physiology$body_weight,flow_scale=1,unlist(model$compound[intersect(names(cvs),names(model$compound))]))[names(cvs)]
 if(any(center<=0 & cvs>0)) stop("Lognormal variability needs positive reference parameters")
 k<-length(cvs)
 if(is.null(correlation)) correlation<-diag(k)
 if(!is.matrix(correlation) || !identical(dim(correlation),c(k,k)) || any(!is.finite(correlation))) stop("Correlation matrix dimensions must match variability parameters")
 if(!is.null(rownames(correlation))) {
  if(!setequal(rownames(correlation),names(cvs)) || !setequal(colnames(correlation),names(cvs))) stop("Correlation names must match variability parameters")
  correlation<-correlation[names(cvs),names(cvs),drop=FALSE]
 }
 if(max(abs(correlation-t(correlation)))>1e-10 || any(abs(diag(correlation)-1)>1e-10)) stop("Correlation must be symmetric with unit diagonal")
 factor<-tryCatch(chol(correlation),error=function(e) stop("Correlation must be positive definite"))
 z<-matrix(stats::rnorm(n*k),ncol=k)%*%factor
 ans<-matrix(0,nrow=n,ncol=k,dimnames=list(NULL,names(cvs)))
 for(j in seq_len(k)) {
  if(cvs[j]==0) {ans[,j]<-center[j];next}
  sdlog<-sqrt(log1p(cvs[j]^2));meanlog<-log(center[j])-sdlog^2/2
  limits<-if(names(cvs)[j]=="body_weight") c(40,200) else if(names(cvs)[j]%in%c("fu","fa","fg","filtration")) c(0,1) else c(0,Inf)
  probs<-stats::plnorm(limits,meanlog,sdlog)
  u<-probs[1]+diff(probs)*stats::pnorm(z[,j])
  ans[,j]<-stats::qlnorm(pmin(1-.Machine$double.eps,pmax(.Machine$double.eps,u)),meanlog,sdlog)
 }
 list(values=ans,correlation=correlation)
}
.apply_draw <- function(model, draw, source) {
 if("body_weight"%in%names(draw)) model<-openpbpk_set_physiology(model,body_weight=draw[["body_weight"]])
 if("flow_scale"%in%names(draw)) model<-openpbpk_set_physiology(model,flow_scale=draw[["flow_scale"]])
 compound<-as.list(draw[intersect(names(draw),names(model$compound))])
 if(length(compound)) model<-do.call(openpbpk_set_compound,c(list(model=model,provenance=source,classification="estimated"),compound))
 model
}

#' Simulate adult populations with parameter-specific correlated variability
#' @export
openpbpk_population <- function(model, n=20L, seed=1L, cv=0.2, variability=NULL,
 correlation=NULL, distribution_source="Illustrative user-assumed variability; not fitted demographics", ...) {
 .scalar(n,"n",1);if(n!=as.integer(n)) stop("n must be integer")
 if(is.null(variability)) {.scalar(cv,"cv");variability<-c(body_weight=cv,flow_scale=cv,CLint=cv)}
 restore<-.rng_restore();on.exit(restore());set.seed(seed)
 draws<-.draw_parameters(model,n,variability,correlation)
 profiles<-vector("list",n)
 for(i in seq_len(n)) {
  m<-.apply_draw(model,draws$values[i,],distribution_source)
  d<-openpbpk_simulate(m,...)$data;d$individual<-i;profiles[[i]]<-d
 }
 structure(list(data=do.call(rbind,profiles),parameters=data.frame(individual=seq_len(n),draws$values),
  seed=seed,model=model,variability=variability,correlation=draws$correlation,
  assumptions=paste(distribution_source,"Gaussian copula correlation is on latent normal scale; lognormal marginals; weight truncated to 40-200 kg and fractions to (0,1). Reference means are before truncation.")),class="openpbpk_population")
}

#' Separate parameter uncertainty from interindividual variability
#' @export
openpbpk_uncertainty <- function(model, n_outer=5L, n_inner=20L, seed=1L,
 uncertainty_cv=c(CLint=0.2), variability=c(body_weight=0.2,flow_scale=0.2,CLint=0.2),
 correlation=NULL, distribution_source="Illustrative uncertainty and variability; no fitted distributions", ...) {
 .scalar(n_outer,"n_outer",1);.scalar(n_inner,"n_inner",1)
 if(n_outer!=as.integer(n_outer)||n_inner!=as.integer(n_inner)) stop("Sample sizes must be integers")
 if(any(names(uncertainty_cv)%in%c("body_weight","flow_scale"))) stop("Outer uncertainty currently supports compound parameters")
 restore<-.rng_restore();on.exit(restore());set.seed(seed)
 outer<-.draw_parameters(model,n_outer,uncertainty_cv)$values
 seeds<-sample.int(.Machine$integer.max,n_outer)
 profiles<-parameters<-vector("list",n_outer)
 for(i in seq_len(n_outer)) {
  m<-.apply_draw(model,outer[i,],distribution_source)
  pop<-openpbpk_population(m,n=n_inner,seed=seeds[i],variability=variability,
    correlation=correlation,distribution_source=distribution_source,...)
  pop$data$uncertainty_draw<-i;pop$parameters$uncertainty_draw<-i
  profiles[[i]]<-pop$data;parameters[[i]]<-pop$parameters
 }
 structure(list(data=do.call(rbind,profiles),parameters=do.call(rbind,parameters),
  outer_parameters=data.frame(uncertainty_draw=seq_len(n_outer),outer),
  seed=seed,assumptions=distribution_source,model=model),class="openpbpk_uncertainty")
}

#' Local elasticity, global screening, or Sobol variance decomposition of AUC
#' @export
openpbpk_sensitivity <- function(model, parameters=c("CLint","fu"), method=c("local","global","sobol"),
 fraction=0.1, n=128L, seed=1L, bounds=NULL, nboot=100L, ...) {
 method<-match.arg(method);.scalar(fraction,"fraction",strict=TRUE)
 if(fraction>=1) stop("fraction must be <1")
 if(!length(parameters)||anyDuplicated(parameters)||any(!parameters%in%intersect(.active_compound(model),names(model$compound)))) stop("Inactive or unsupported sensitivity parameter")
 simulation<-list(...)
 if(any(parameters%in%c("ka","fa","fg")) && (is.null(simulation$route)||simulation$route!="oral")) stop("Absorption sensitivity requires route='oral'")
 base<-unlist(model$compound[parameters]);if(any(base<=0)) stop("Sensitivity requires positive reference values")
 lo<-base*(1-fraction);hi<-base*(1+fraction)
 hi[parameters%in%c("fu","fa","fg","filtration")]<-pmin(hi[parameters%in%c("fu","fa","fg","filtration")],1)
 if(!is.null(bounds)) {
  if(!is.list(bounds)||!setequal(names(bounds),parameters)||any(lengths(bounds)!=2L)) stop("bounds must name each parameter with c(lower,upper)")
  lo<-vapply(bounds[parameters],function(x) x[1],numeric(1));hi<-vapply(bounds[parameters],function(x) x[2],numeric(1))
 }
 if(any(!is.finite(c(lo,hi)))||any(lo<0)||any(hi<=lo)) stop("Invalid sensitivity bounds")
 if(any(hi[parameters%in%c("fu","fa","fg","filtration")]>1)) stop("Fraction bounds exceed one")
 score<-function(v) {
  m<-do.call(openpbpk_set_compound,c(list(model=model,classification="estimated",provenance="Sensitivity design"),as.list(stats::setNames(v,parameters))))
  s<-do.call(openpbpk_simulate,c(list(model=m),simulation))
  tail(s$data$AUC_PLASMA,1)
 }
 if(method=="local") {
  y0<-score(base);if(y0<=0) stop("Exposure must be positive")
  ans<-do.call(rbind,lapply(seq_along(base),function(i) {
   low<-high<-base;low[i]<-lo[i];high[i]<-hi[i]
   data.frame(parameter=parameters[i],sensitivity=(score(high)-score(low))/(hi[i]-lo[i])*base[i]/y0,
     method="Finite difference elasticity of ODE-integrated AUC")
  }))
 } else {
  .scalar(n,"n",4);if(n!=as.integer(n)) stop("n must be integer")
  restore<-.rng_restore();on.exit(restore());set.seed(seed)
  transform<-function(x) sweep(sweep(x,2,hi-lo,"*"),2,lo,"+")
  if(method=="global") {
   if(!requireNamespace("lhs",quietly=TRUE)) stop("Install lhs")
   x<-transform(lhs::randomLHS(n,length(base)));y<-apply(x,1,score)
   if(!is.finite(stats::sd(y))||stats::sd(y)==0) stop("Exposure has zero design variance")
   ans<-data.frame(parameter=parameters,sensitivity=vapply(seq_along(base),function(i) stats::cor(x[,i],y,method="spearman"),numeric(1)),
     method="Global Latin hypercube Spearman screening")
   colnames(x)<-parameters;attr(ans,"design")<-data.frame(x,AUC=y)
  } else {
   if(!requireNamespace("sensitivity",quietly=TRUE)) stop("Install sensitivity for Sobol analysis")
   if(length(base)<2) stop("Sobol analysis requires at least two parameters")
   .scalar(nboot,"nboot");if(nboot!=as.integer(nboot)) stop("nboot must be integer")
   # sobolSalt constructs and evaluates its own pick-freeze design and bootstrap.
   x1<-transform(matrix(stats::runif(n*length(base)),ncol=length(base)))
   x2<-transform(matrix(stats::runif(n*length(base)),ncol=length(base)))
   fit<-sensitivity::sobolSalt(model=function(x) apply(x,1,score),X1=x1,X2=x2,scheme="A",nboot=nboot)
   ans<-data.frame(parameter=parameters,sensitivity=fit$S$original,total_order=fit$T$original,
      method="Sobol first and total order; independent uniform bounds")
   attr(ans,"estimates")<-list(first=fit$S,total=fit$T)
   attr(ans,"design")<-data.frame(fit$X,AUC=fit$y)
  }
 }
 attr(ans,"model")<-model$name;attr(ans,"bounds")<-data.frame(parameter=parameters,lower=lo,upper=hi)
 ans
}
