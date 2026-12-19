# Replace effective volumes and systemic flows only after adult scaling.
# Retain the full physiology vector so IVIVE, Kp pooling and replay agree.
openpbpk_set_organs <- function(model, volumes_L=NULL, flows_L_h=NULL, source) {
  if (!inherits(model,"openpbpk_model")) stop("Supply an OpenPBPK model")
  if (!is.character(source) || length(source)!=1L || is.na(source) || !nzchar(trimws(source)))
    stop("Provide the source or hypothesis for organ edits")
  if (!length(volumes_L) && !length(flows_L_h)) stop("No organ changes supplied")
  p <- model$physiology
  minimal <- model$structure=="minimal"
  check <- function(x,allowed) {
    if (is.null(x)) return(invisible(NULL))
    if (!is.numeric(x) || !is.null(dim(x)) || !length(x) || is.null(names(x)) ||
        anyDuplicated(names(x)) || !all(names(x) %in% allowed) ||
        any(!is.finite(x)) || any(x<=0))
      stop("Use unique named positive values for active independent organs")
  }
  check(volumes_L, if(minimal) c("liver","kidney") else setdiff(names(p$volumes),"rest"))
  check(flows_L_h, if(minimal) c("liver","kidney") else setdiff(names(p$flows),"rest"))

  allocate <- function(x, keys, amount, unit) {
    if (!is.finite(amount) || amount<=0 || sum(x[keys])<=0)
      stop("Insufficient residual capacity in ",unit)
    x[keys] <- amount*(x[keys]/sum(x[keys]))
    x
  }
  # Preserve the relative shares of tissues pooled by the minimal structure.
  adjust <- function(x, edits, total, pooled, unit) {
    if (!length(edits)) return(x)
    if (minimal && unit=="L/h" && "liver" %in% names(edits)) {
      x <- allocate(x,c("hepatic_artery","gut"),edits[["liver"]],unit)
      edits <- edits[names(edits)!="liver"]
    }
    x[names(edits)] <- edits
    rest <- if (minimal) setdiff(names(x),pooled) else "rest"
    amount <- total - sum(x[!names(x) %in% rest])
    allocate(x,rest,amount,unit)
  }
  v <- adjust(p$volumes,volumes_L,sum(p$volumes),c("liver","kidney"),"L")
  q <- adjust(p$flows,flows_L_h,p$cardiac_output,c("hepatic_artery","gut","kidney"),"L/h")
  touched <- c(paste0("V_",names(v)),paste0("Q_",names(q)))[c(v!=p$volumes,q!=p$flows)]
  # Explicit values equal to reference still have a user-supplied origin.
  direct <- c(paste0("V_",names(v))[names(v) %in% names(volumes_L)],
              paste0("Q_",names(q))[names(q) %in% names(flows_L_h)])
  if (minimal && "liver" %in% names(flows_L_h)) direct <- c(direct,"Q_hepatic_artery","Q_gut")
  changed <- union(touched,direct)
  p$transformed_parameters <- union(p$transformed_parameters,changed)
  p$volumes <- v
  p$flows <- q
  p$scenario$organ_edits[[paste0("edit_",length(p$scenario$organ_edits)+1L)]] <- list(
    volumes_L=as.list(volumes_L),flows_L_h=as.list(flows_L_h),source=trimws(source),
    affected=as.list(changed))
  p$assumptions <- paste(p$assumptions,"Organ scenario: residual effective volume and systemic flow assigned to rest.")
  model$physiology <- p
  model
}
