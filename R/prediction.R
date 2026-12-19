# Human reference composition and conventions in inst/physiology/README.md.
.phys_table <- function(file) {
  utils::read.csv(system.file("physiology", file, package="OpenPBPK"))
}

openpbpk_vss <- function(model) {
  p <- openpbpk_parameters(model)
  keys <- grep("^K_", names(p), value=TRUE)
  model$physiology$blood_volume * p$BP +
    sum(unlist(p[keys]) * unlist(p[sub("^K_", "V_", keys)]))
}

openpbpk_ivive <- function(model, assay, activity, scale, fu_inc) {
  stopifnot(length(assay)==1, assay %in% c("microsomes","hepatocytes"))
  .scalar(activity,"activity")
  .scalar(scale,"scale",strict=TRUE)
  .scalar(fu_inc,"fu_inc",strict=TRUE)
  if (fu_inc > 1) stop("fu_inc must be <=1")
  t <- .phys_table("httk-human-tissues.csv")
  density <- t$value[t$Tissue=="liver" & t$variable=="Density (g/cm^3)"]
  mass <- unname(model$physiology$volumes["liver"]) * 1000 * density
  clearance <- activity * scale * mass * 60 / 1e6 / fu_inc
  stopifnot(length(clearance)==1, is.finite(clearance))
  list(assay=assay, liver_g=mass, CLint_L_h=clearance)
}

openpbpk_predict_kp <- function(model, ionization, logP, pKa=NULL, MA=NULL) {
  stopifnot(length(ionization)==1, ionization %in% c("neutral","acid","base"))
  .scalar(logP,"logP",-10)
  if (logP>10) stop("logP exceeds supported range")
  if (ionization!="neutral") {
    .scalar(pKa,"pKa",-5)
    if (pKa>20) stop("pKa exceeds supported range")
  } else if (!is.null(pKa)) stop("Neutral compounds do not use pKa")
  if (is.null(MA)) MA <- 10^(1.294 + 0.304*logP)
  .scalar(MA,"MA",strict=TRUE)
  fu <- model$compound$fu
  bp <- model$compound$BP
  hct <- model$physiology$hematocrit
  if (fu<=0 || bp < 1-hct) stop("Require positive fu and nonnegative blood cell concentration")
  odds <- function(ph) switch(ionization, neutral=0, acid=10^(ph-pKa), base=10^(pKa-ph))
  y <- odds(7.4)
  pow <- 10^logP
  oil <- 10^(1.115*logP - 1.35)
  d <- .phys_table("partition.csv")
  organs <- tolower(d$organ)
  organs[organs=="fat"] <- "adipose"
  organs[organs=="smallintestine"] <- "gut"
  fat <- organs=="adipose"
  lipid <- function(p,nl,pl) p*nl + (0.3*p+0.7)*pl

  # Poulin-Theil and Berezhkovskiy differ in which terms are binding corrected.
  p <- ifelse(fat,oil/(1+y),pow)
  ft <- 1/(1+(1/fu-1)*d$albumin_pt)
  lt <- lipid(p,d$lipid_pt,d$pl_pt)
  lp <- lipid(p,0.0035,0.00225)
  pt <- (lt+d$water_pt)/(lp+0.945)*fu/ft
  bz <- (lt+d$water_pt/ft)/(lp+0.945/fu)

  # Rodgers-Rowland. Infer acidic phospholipid affinity from RBC partition.
  x <- odds(7)
  if (ionization=="base" && pKa>=7) {
    z <- odds(7.22)
    rbc <- (bp-1+hct)/(fu*hct)
    residual <- rbc*(1+y) - (1+z)*0.63 - lipid(pow,0.0012,0.0033)
    binding <- max(0,residual)/(0.57*z)*d$ap*x/(1+y)
  } else {
    residual <- 1/fu - 1 - lipid(pow,0.0032,0.0021)/(1+y)
    binding <- max(0,residual) * if (ionization=="neutral") d$lipoprotein else d$albumin
  }
  rr <- fu*(d$ew + ((1+x)*d$iw + lipid(ifelse(fat,oil,pow),d$lipid,d$pl))/(1+y) + binding)

  # Uncalibrated Schmitt with httk ionization and membrane affinity conventions.
  t <- .phys_table("httk-human-tissues.csv")
  get <- function(key) {
    a <- t[t$variable==key,]
    a$value[match(organs,a$Tissue)]
  }
  cell <- get("Fcell")/(get("Fcell")+get("Fint"))
  charged <- odds(get("pH"))
  relative <- function(r) (1+0.001*r)/(1+r)
  acid_pl <- MA*(1+switch(ionization,neutral=0,base=20,acid=0.05)*charged)/(1+charged)
  kc <- get("FWc") + get("FPc")*(0.163+0.0221*MA) +
    get("FLc")*(pow*relative(charged)*get("Fn_Lc") + MA*get("Fn_PLc") + acid_pl*get("Fa_PLc"))
  sys <- .phys_table("httk-human-system.csv")
  water <- 1-sys$Human[sys$Parameter=="Plasma Protein Volume Fraction"]
  ki <- water + 0.37*(1/fu-water)
  sch <- fu*((1-cell)*ki + cell*kc*relative(y)/relative(charged))

  # First pool organs absent from whole body, then collapse to minimal.
  v <- model$physiology$volumes
  omitted <- !organs %in% names(v)
  weights <- get("Vol (L/kg)")[omitted]
  pool <- function(k) {
    names(k) <- organs
    k["rest"] <- stats::weighted.mean(k[omitted],weights)
    k <- k[names(v)]
    if (model$structure=="minimal") {
      rest <- !names(v) %in% c("liver","kidney")
      k <- c(k[!rest],rest=stats::weighted.mean(k[rest],v[rest]))
    }
    k
  }
  ks <- sapply(list(poulin=pt,berezhkovskiy=bz,rodgers=rr,schmitt=sch),pool)
  stopifnot(all(is.finite(ks)),all(ks>0))
  volumes <- openpbpk_parameters(model)[paste0("V_",rownames(ks))]
  vss <- model$physiology$blood_volume*bp + colSums(ks*unlist(volumes))
  list(kp=data.frame(tissue=rownames(ks),ks,row.names=NULL), Vss_L=as.list(vss),
       neutral_fraction_7_4=1/(1+y), logD_7_4=logP+log10(relative(y)), MA=MA,
       rodgers_binding_clipped=residual<0)
}
