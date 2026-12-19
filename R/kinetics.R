# Set optional pathways together so an incomplete pair is never activated.
openpbpk_set_kinetics <- function(model, kinetics) {
 if (!inherits(model,"openpbpk_model") || !is.list(kinetics)) stop("Invalid model or kinetics")
 product <- c("Fmet","MRatio","Vmet","CLmet")
 groups <- list(c("Vmax","Km"),c("CLsec","Freabs"),c("Kgas","Ktrans"),
   c("Kdiss","S0","Vfluid","pHgas","pKaSol","species"),product,paste0(product,2),paste0(product,3))
 keys <- setdiff(names(kinetics),"source")
 if (!length(keys) || anyDuplicated(names(kinetics)) || length(keys)+1 != length(kinetics) ||
     any(!keys %in% unlist(groups)) || !is.character(kinetics$source) ||
     length(kinetics$source)!=1 || is.na(kinetics$source) || !nzchar(trimws(kinetics$source)))
   stop("Provide supported kinetic pairs and their source")
 for (group in groups) {
   present <- group %in% keys
   if (any(present) && !all(present)) stop("Supply all of ",paste(group,collapse=" and "))
 }
 for (key in setdiff(keys,c("species","pKaSol"))) .scalar(kinetics[[key]],key,
    strict=!key %in% c("CLsec","Freabs","CLmet","CLmet2","CLmet3","pHgas"))
 if (("Fmet2" %in% keys && !"Fmet" %in% keys) ||
     ("Fmet3" %in% keys && !"Fmet2" %in% keys)) stop("Specify metabolites in sequence")
 if (sum(unlist(kinetics[intersect(keys,c("Fmet","Fmet2","Fmet3"))]))>1)
   stop("Total molar yield cannot exceed one")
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
