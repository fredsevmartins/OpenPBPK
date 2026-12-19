# Internal input checking is deliberately strict: unknown parameters are errors.
.scalar <- function(x, name, lower = 0, strict = FALSE) {
  if (!is.numeric(x) || length(x) != 1L || !is.finite(x) ||
      if (strict) x <= lower else x < lower) stop(name, " is out of range", call. = FALSE)
  invisible(x)
}
.model_cache <- new.env(parent=emptyenv())
.registry <- c(minimal_pbpk="minimal", whole_body="whole", intravenous="whole",
 oral="whole", hepatic_clearance="whole", renal_clearance="whole",
 tissue_distribution="whole", repeated_dosing="whole", population_pbpk="whole",
 physiological_scenarios="whole", sensitivity_analysis="whole", prediction_evaluation="whole")

#' List executable models and workflow configurations
#' @export
openpbpk_list_models <- function() {
  data.frame(model=names(.registry), engine="mrgsolve", structure=unname(.registry),
             kind=ifelse(names(.registry)%in%c("minimal_pbpk","whole_body"),"ODE structure","workflow alias"),
             status="Numerically verified educational model; no clinical validation")
}

#' Read the sourced adult reference physiology
#' @export
openpbpk_physiology <- function() {
  t <- utils::read.csv(system.file("physiology", "httk-human-tissues.csv", package="OpenPBPK"))
  s <- utils::read.csv(system.file("physiology", "httk-human-system.csv", package="OpenPBPK"))
  get <- function(n) s$Human[s$Parameter == n]
  bw <- get("Average BW"); scale <- bw^0.75 * 60/1000
  v <- setNames(t$value[t$variable == "Vol (L/kg)"],t$Tissue[t$variable == "Vol (L/kg)"]) * bw
  q <- setNames(t$value[t$variable == "Flow (mL/min/kg^(3/4))"], t$Tissue[t$variable == "Flow (mL/min/kg^(3/4))"]) * scale
  blood <- get("Plasma Volume")*bw/1000/(1-get("Hematocrit"))
  organs <- c("liver","kidney","muscle","adipose","brain","gut","lung")
  vols <- c(v[organs], rest=sum(v[!names(v) %in% organs]))
  # Liver source is TOTAL hepatic flow; gut returns via the portal vein.
  flows <- c(hepatic_artery=unname(q["liver"]-q["gut"]), q[c("kidney","muscle","adipose","brain","gut")])
  co <- get("Cardiac Output")*scale
  flows <- c(flows, rest=co-sum(flows))
  list(body_weight=bw, hematocrit=get("Hematocrit"), cardiac_output=co,
       blood_volume=blood, volumes=vols, flows=flows, gfr=get("GFR")*scale,
       blood_arterial_fraction=0.25,
       source="httk 2.7.4; Davies & Morris 1993; ILSI-RSI 1994",
       applicability="Reference adult human, 70 kg; not pediatric",
       assumptions="Blood split 25% arterial/75% venous is illustrative; pulmonary flow equals cardiac output")
}

#' Create an explicitly illustrative compound
#' @export
openpbpk_compound <- function() {
 list(name="Illustrative compound", molecular_weight=300, logP=2, pKa=7,
      fu=0.1, BP=1, K_liver=2, K_kidney=2, K_muscle=1, K_adipose=5,
      K_brain=1, K_gut=1, K_lung=1, K_rest=1, CLint=10,
      CLrenal=0, filtration=1, ka=1, fa=1, fg=1, solubility=NA_real_,
      provenance="All values assumed illustrative; not measured or validated")
}

#' Load and compile a PBPK model
#' @export
openpbpk_load_model <- function(name="minimal_pbpk") {
 if (!name %in% names(.registry)) stop("Unknown model: ", name)
 key <- unname(.registry[name])
 if(!exists(key,.model_cache,inherits=FALSE)) .model_cache[[key]] <- mrgsolve::mread(paste0(key,"_pbpk"),
      project=system.file("models",package="OpenPBPK"), soloc=tempdir(), quiet=TRUE)
 compound <- openpbpk_compound()
 structure(list(name=name, structure=key, engine=.model_cache[[key]],
   physiology=openpbpk_physiology(), compound=compound,
   parameter_metadata=.compound_metadata(compound)), class="openpbpk_model")
}

#' Set compound parameters with provenance
#' @export
openpbpk_set_compound <- function(model, ..., provenance="User supplied; evidence not independently verified",
 classification=c("assumed illustrative","observed","literature-derived","estimated"), uncertainty_cv=NULL) {
 classification <- match.arg(classification)
 x <- list(...)
 if (is.null(names(x)) && length(x)) stop("Use named parameters")
 if (any(!names(x) %in% setdiff(names(model$compound),"provenance"))) stop("Unknown compound parameter")
 if(any(grepl("^K_",names(x)) & !names(x)%in%.active_compound(model))) stop("Partition parameter inactive in selected model")
 if(length(x) && (any(names(x)=="") || anyDuplicated(names(x)))) stop("Use unique named parameters")
 c <- utils::modifyList(model$compound,x)
 for (n in setdiff(names(c),c("name","provenance","solubility","logP","pKa"))) .scalar(c[[n]],n)
 for (n in c("logP","pKa")) if(!is.numeric(c[[n]]) || length(c[[n]])!=1 || !is.finite(c[[n]])) stop("Finite metadata required")
 for (n in c("fu","fa","fg","filtration")) if (c[[n]]>1) stop(n," must be <=1")
 for (n in c("BP",grep("^K_",names(c),value=TRUE),"molecular_weight")) .scalar(c[[n]],n,strict=TRUE)
 if (!is.na(c$solubility)) .scalar(c$solubility,"solubility",strict=TRUE)
 if(length(x)) c$provenance <- provenance
 md <- model$parameter_metadata
 if(is.null(md)) md <- .compound_metadata(model$compound)
 changed <- intersect(names(x),md$parameter)
 idx <- match(changed,md$parameter)
 md$value[idx] <- vapply(c[changed],as.numeric,numeric(1))
 md$classification[idx] <- classification; md$source[idx] <- provenance
 md$uncertainty_cv[idx] <- NA_real_
 if(!is.null(uncertainty_cv)) {
   if(is.null(names(uncertainty_cv)) || any(!names(uncertainty_cv)%in%changed) ||
      any(!is.finite(uncertainty_cv)) || any(uncertainty_cv<0)) stop("uncertainty_cv must name changed parameters and be nonnegative")
   md$uncertainty_cv[match(names(uncertainty_cv),md$parameter)] <- uncertainty_cv
 }
 model$parameter_metadata <- md; model$compound <- c; model
}

#' Set explicit adult physiology scenarios
#' @export
openpbpk_set_physiology <- function(model, body_weight=NULL, flow_scale=1, gfr_scale=1) {
 .scalar(flow_scale,"flow_scale",strict=TRUE); .scalar(gfr_scale,"gfr_scale")
 p <- model$physiology
 transformed <- p$transformed_parameters
 if (!is.null(body_weight)) {
   .scalar(body_weight,"body_weight",strict=TRUE)
   if (body_weight < 40 || body_weight > 200) stop("Adult scaling supported only for 40-200 kg")
   ratio <- body_weight/p$body_weight
   if(ratio!=1) transformed <- union(transformed,c("body_weight","blood_volume","cardiac_output","gfr",paste0("V_",names(p$volumes)),paste0("Q_",names(p$flows))))
   p$volumes <- p$volumes*ratio; p$blood_volume <- p$blood_volume*ratio
   p$flows <- p$flows*ratio^0.75; p$cardiac_output <- p$cardiac_output*ratio^0.75
   p$gfr <- p$gfr*ratio^0.75; p$body_weight <- body_weight
 }
 p$flows <- p$flows*flow_scale; p$cardiac_output <- p$cardiac_output*flow_scale
 p$gfr <- p$gfr*gfr_scale
 if(flow_scale!=1) transformed <- union(transformed,c("cardiac_output",paste0("Q_",names(p$flows))))
 if(gfr_scale!=1) transformed <- union(transformed,"gfr")
 p$transformed_parameters <- transformed
 p$scenario <- utils::modifyList(if(is.null(p$scenario)) list() else p$scenario,
   list(body_weight=p$body_weight,flow_scale=flow_scale,gfr_scale=gfr_scale))
 p$assumptions <- paste(p$assumptions,"Adult volume-linear and flow-allometric scenario scaling; not disease validation")
 model$physiology <- p; model
}

#' Inspect model parameters and units
#' @export
openpbpk_parameters <- function(model) {
 p <- model$physiology; c <- model$compound
 if(model$structure == "minimal") {
   v <- c(blood=p$blood_volume, liver=p$volumes["liver"], kidney=p$volumes["kidney"],
          rest=sum(p$volumes[!names(p$volumes)%in%c("liver","kidney")]))
   names(v) <- c("blood","liver","kidney","rest")
   q <- c(liver=sum(p$flows[c("hepatic_artery","gut")]),kidney=p$flows["kidney"])
   names(q) <- c("liver","kidney"); q <- c(q,rest=p$cardiac_output-sum(q))
 } else {
   v <- c(art=p$blood_volume*p$blood_arterial_fraction,
          ven=p$blood_volume*(1-p$blood_arterial_fraction),p$volumes)
   q <- c(CO=p$cardiac_output,p$flows)
 }
 ans <- c(setNames(as.list(v),paste0("V_",names(v))),setNames(as.list(q),paste0("Q_",names(q))),
    c[c("fu","BP","CLint","CLrenal","ka","fa","fg")],
    list(GFR=p$gfr*c$filtration), c[grep("^K_",names(c),value=TRUE)])
 if (!is.null(model$kinetics)) {
   k <- openpbpk_set_kinetics(model,model$kinetics)$kinetics
   if (!is.null(k$Kdiss)) ans$Dcap <- .capacity(k)
   ans <- c(ans,k[setdiff(names(k),"source")])
 }
 ans[names(ans) %in% names(mrgsolve::param(model$engine))]
}

# Remove machine-precision rounding noise from calculated decimal times.
# Observation times supplied by callers are left intact.
.decimal_times <- function(times) {
 rounded <- signif(times, 15)
 close <- is.finite(times) & abs(times-rounded) <= .Machine$double.eps*abs(times)
 times[close] <- rounded[close]
 times
}

#' Simulate an amount-based PBPK model
#' @export
openpbpk_simulate <- function(model, dose=100, route=c("iv","oral"), end=48,
 delta=0.1, interval=24, n=1L, infusion=0, rtol=1e-8, atol=1e-10, times=NULL, dense=TRUE) {
 route <- match.arg(route)
 if(route=="iv" && !is.null(model$kinetics$Kgas)) stop("GI transit requires oral dosing")
 for (nm in c("dose","infusion")) .scalar(get(nm),nm)
 for (nm in c("end","delta","interval","rtol","atol")) .scalar(get(nm),nm,strict=TRUE)
 .scalar(n,"n",1); if (n!=as.integer(n)) stop("n must be an integer")
 event_times <- (seq_len(n)-1)*interval
 if (interval == signif(interval,15)) event_times <- .decimal_times(event_times)
 if (event_times[n] > end) stop("Last dose exceeds simulation end")
 if (route=="oral" && infusion>0) stop("Oral infusion is unsupported")
 if (infusion>interval && n>1) stop("Overlapping infusions are unsupported")
 p <- model$physiology
 if(any(!is.finite(c(p$volumes,p$flows,p$blood_volume,p$gfr,p$cardiac_output))) ||
    any(p$volumes<=0) || any(p$flows<0) || p$blood_volume<=0 || p$gfr<0 ||
    abs(sum(p$flows)-p$cardiac_output)>1e-8*max(1,p$cardiac_output))
   stop("Invalid physiology or inconsistent systemic flow balance")
 if(!is.finite(p$blood_arterial_fraction) || p$blood_arterial_fraction<=0 || p$blood_arterial_fraction>=1)
   stop("Blood arterial fraction must be between zero and one")
 model <- openpbpk_set_compound(model,provenance=model$compound$provenance)
 pars <- openpbpk_parameters(model)
 engine <- mrgsolve::param(model$engine,pars)
 engine <- mrgsolve::update(engine,rtol=rtol,atol=atol)
 cmt <- if (route=="oral") "DEPOT" else if (model$structure=="minimal") "BLOOD" else "VEN"
 ev <- mrgsolve::ev(time=event_times, amt=dose, cmt=cmt,
                    rate=if(infusion>0) dose/infusion else 0)
 if(!is.null(times) && (!is.numeric(times) || any(!is.finite(times)) || any(times<0 | times>end))) stop("times must be finite within simulation interval")
 if(!is.logical(dense) || length(dense)!=1 || is.na(dense)) stop("dense must be TRUE or FALSE")
 infusion_ends <- if(infusion>0) event_times+infusion else numeric()
 if(interval == signif(interval,15) && infusion == signif(infusion,15))
   infusion_ends <- .decimal_times(infusion_ends)
 extra <- c(0,end,times,event_times,infusion_ends)
 if(dense) {
   # Dense output resolves fast blood mixing; integration remains adaptive LSODA.
   offsets <- exp(seq(log(1e-5),log(min(1,interval/2)),length.out=80))
   extra <- c(extra,as.vector(outer(event_times,offsets,"+")),
       event_times-1e-8,infusion_ends-1e-8)
 }
 grid <- seq(0,end,by=delta)
 if(delta == signif(delta,15)) grid <- .decimal_times(grid)
 grid <- c(grid,extra)
 grid <- sort(unique(grid[grid>=0 & grid<=end]))
 # Explicit doses precede coincident observations, including at the horizon.
 out <- mrgsolve::mrgsim_df(engine, events=ev, tgrid=grid, recsort=3, obsonly=TRUE)
 # mrgsolve may report the same integration time for adjacent observations
 # within machine precision. Keep the requested observation labels in order.
 if(nrow(out)!=length(grid)) stop("Simulation output does not match the observation grid")
 out$time <- grid
 structure(list(data=out,model=model,dosing=list(dose=dose,route=route,interval=interval,n=n,
   infusion=infusion,end=end,delta=delta,times=times,dense=dense),dosing_times=event_times,
   solver=list(rtol=rtol,atol=atol),
   units=list(time="h",amount="mg",concentration="mg/L",exposure="mg*h/L"),
   variables=.variable_metadata(names(out)),
   versions=unlist(.scenario_versions())),class="openpbpk_result")
}

#' Simulate IV bolus or constant-rate infusion
#' @export
openpbpk_simulate_iv <- function(model, dose=100, infusion=0, ...) openpbpk_simulate(model,dose,"iv",infusion=infusion,...)
#' Simulate first-order oral absorption
#' @export
openpbpk_simulate_oral <- function(model, dose=100, ...) openpbpk_simulate(model,dose,"oral",...)
#' Simulate repeated administrations
#' @export
openpbpk_multiple_doses <- function(model, dose=100, n=5L, interval=24, end=n*interval, ...) openpbpk_simulate(model,dose,n=n,interval=interval,end=end,...)
