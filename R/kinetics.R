# Set optional pathways together so an incomplete pair is never activated.
openpbpk_set_kinetics <- function(model, kinetics) {
 if (!inherits(model,"openpbpk_model") || !is.list(kinetics)) stop("Invalid model or kinetics")
 groups <- list(c("Vmax","Km"),c("CLsec","Freabs"),c("Kgas","Ktrans"),
   c("Kdiss","S0","Vfluid","pHgas","pKaSol","species"),c("Fmet","MRatio","Vmet","CLmet"))
 keys <- setdiff(names(kinetics),"source")
 if (!length(keys) || anyDuplicated(names(kinetics)) || length(keys)+1 != length(kinetics) ||
     any(!keys %in% unlist(groups)) || !is.character(kinetics$source) ||
     length(kinetics$source)!=1 || is.na(kinetics$source) || !nzchar(trimws(kinetics$source)))
   stop("Provide supported kinetic pairs and their source")
 for (pair in groups) if (sum(pair %in% keys) %in% seq_len(length(pair)-1)) stop("Supply all of ",paste(pair,collapse=" and "))
 for (key in setdiff(keys,c("species","pKaSol"))) .scalar(kinetics[[key]],key,
    strict=!key %in% c("CLsec","Freabs","CLmet","pHgas"))
 if ("Fmet" %in% keys && kinetics$Fmet>1) stop("Fmet must be <= 1")
 if ("Kdiss" %in% keys) {
   if (!"Kgas" %in% keys) stop("Dissolution requires GI transit")
   if (!is.character(kinetics$species) || length(kinetics$species)!=1 ||
       !kinetics$species %in% c("acid","base")) stop("Select acid or base")
   .scalar(kinetics$pKaSol,"pKaSol",-5)
   if (kinetics$pKaSol>20 || kinetics$pHgas>14 || !is.finite(.capacity(kinetics)))
     stop("Check gastric pH, pKa and capacity")
 }
 if ("Freabs" %in% keys && kinetics$Freabs>1) stop("Freabs must be <= 1")
 model$kinetics <- kinetics
 model
}

.capacity <- function(k) {
 exponent <- (k$pHgas-k$pKaSol)*if(k$species=="acid") 1 else -1
 k$S0*k$Vfluid*(1+10^exponent)
}
