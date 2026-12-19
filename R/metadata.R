.active_compound <- function(model) c(names(mrgsolve::param(model$engine)),"filtration")
.concentration <- function(result, compartment) {
 if(!is.character(compartment) || length(compartment)!=1L ||
    !compartment%in%grep("^C_",names(result$data),value=TRUE))
   stop("Select a concentration variable (C_plasma or C_tissue); amounts and AUC are not concentrations")
 invisible(compartment)
}
.variable_metadata <- function(nms) {
 quantity <- ifelse(nms=="time","time",ifelse(grepl("^C_",nms),"concentration",
  ifelse(grepl("^AUC_",nms),"exposure",ifelse(nms=="ID","identifier","amount"))))
 unit <- c(time="h",concentration="mg/L",exposure="mg*h/L",identifier="1",amount="mg")
 data.frame(variable=nms,quantity=quantity,unit=unname(unit[quantity]))
}
.compound_metadata <- function(compound) {
 n <- names(compound)[vapply(compound,is.numeric,logical(1))]
 u <- rep("1",length(n));names(u)<-n
 u[intersect(c("CLint","CLrenal"),n)] <- "L/h"
 u[intersect("ka",n)] <- "1/h";u[intersect("molecular_weight",n)] <- "g/mol"
 u[intersect("solubility",n)] <- "mg/L"
 data.frame(parameter=n,value=unlist(compound[n]),unit=unname(u),
  classification="assumed illustrative",source="OpenPBPK illustrative defaults; no experimental measurement",
  uncertainty_cv=NA_real_,row.names=NULL)
}

#' Inspect per-parameter values, units, evidence and uncertainty
#' @export
openpbpk_provenance <- function(model, scope=c("compound","physiology")) {
 scope <- match.arg(scope)
 if(scope=="compound") {
  md <- model$parameter_metadata
  md$active <- md$parameter%in%.active_compound(model)
  return(md)
 }
 p <- model$physiology
 values <- c(body_weight=p$body_weight,hematocrit=p$hematocrit,cardiac_output=p$cardiac_output,
   blood_volume=p$blood_volume,gfr=p$gfr,blood_arterial_fraction=p$blood_arterial_fraction,
   stats::setNames(p$volumes,paste0("V_",names(p$volumes))),stats::setNames(p$flows,paste0("Q_",names(p$flows))))
 units <- ifelse(grepl("^V_|blood_volume",names(values)),"L",ifelse(grepl("^Q_|cardiac_output|gfr",names(values)),"L/h",ifelse(names(values)=="body_weight","kg","1")))
 assumption <- names(values)=="blood_arterial_fraction"
 sources <- ifelse(assumption,"Illustrative arterial blood allocation",paste(p$source,p$assumptions))
 for (edit in p$scenario$organ_edits) {
   idx <- names(values) %in% unlist(edit$affected)
   sources[idx] <- paste("Organ scenario including residual redistribution",edit$source,p$assumptions)
 }
 data.frame(parameter=names(values),value=unname(values),unit=units,
   classification=ifelse(assumption,"assumed illustrative",ifelse(names(values)%in%p$transformed_parameters,"estimated","literature-derived")),
   source=sources,
   uncertainty_cv=NA_real_,active=TRUE)
}

#' List model structures separately from workflow aliases
#' @export
openpbpk_list_structures <- function() {
 data.frame(structure=c("minimal","whole"),model=c("minimal_pbpk","whole_body"),
   compartments=c(4L,10L),engine="mrgsolve")
}

#' Create a reusable dosing protocol independent of a model
#' @export
openpbpk_protocol <- function(dose=100, route=c("iv","oral"), n=1L, interval=24, infusion=0) {
 route <- match.arg(route)
 .scalar(dose,"dose");.scalar(n,"n",1);.scalar(interval,"interval",strict=TRUE);.scalar(infusion,"infusion")
 if(n!=as.integer(n)) stop("n must be integer")
 if(route=="oral" && infusion>0) stop("Oral infusion is unsupported")
 if(n>1 && infusion>interval) stop("Overlapping infusions are unsupported")
 structure(list(dose=dose,route=route,n=n,interval=interval,infusion=infusion),class="openpbpk_protocol")
}

#' Execute a dosing protocol with either model structure
#' @export
openpbpk_run <- function(model, protocol, ...) {
 if(!inherits(protocol,"openpbpk_protocol")) stop("Use openpbpk_protocol()")
 do.call(openpbpk_simulate,c(list(model=model),unclass(protocol),list(...)))
}
