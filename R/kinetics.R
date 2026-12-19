# Set optional pathways together so an incomplete pair is never activated.
openpbpk_set_kinetics <- function(model, kinetics) {
 if (!inherits(model,"openpbpk_model") || !is.list(kinetics)) stop("Invalid model or kinetics")
 groups <- list(c("Vmax","Km"),c("CLsec","Freabs"),c("Kgas","Ktrans"))
 keys <- setdiff(names(kinetics),"source")
 if (!length(keys) || anyDuplicated(names(kinetics)) || length(keys)+1 != length(kinetics) ||
     any(!keys %in% unlist(groups)) || !is.character(kinetics$source) ||
     length(kinetics$source)!=1 || is.na(kinetics$source) || !nzchar(trimws(kinetics$source)))
   stop("Provide supported kinetic pairs and their source")
 for (pair in groups) if (sum(pair %in% keys)==1) stop("Supply both ",paste(pair,collapse=" and "))
 for (key in keys) .scalar(kinetics[[key]],key,strict=!key %in% c("CLsec","Freabs"))
 if ("Freabs" %in% keys && kinetics$Freabs>1) stop("Freabs must be <= 1")
 model$kinetics <- kinetics
 model
}
