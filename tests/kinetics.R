# mrgsolve launches R CMD SHLIB from a different working directory.
if (identical(Sys.getenv("R_TESTS"), "startup.Rs")) Sys.unsetenv("R_TESTS")
library(OpenPBPK)
for (name in c("whole_body","minimal_pbpk")) {
 m <- openpbpk_load_model(name)
 k <- list(source="Synthetic verification",Vmax=3,Km=0.1,CLsec=5,Freabs=0.4,Kgas=2,Ktrans=1)
 x <- openpbpk_set_kinetics(openpbpk_set_compound(m,CLint=0,CLrenal=0,ka=1,fa=1,fg=1),k)
 r <- openpbpk_simulate_oral(x,end=24,delta=0.002)
 d <- r$data
 stopifnot(all(openpbpk_validate(r)$passed))
 # Equal gastric and intestinal disappearance rates give an exact Erlang cascade.
 for(i in 1:3) stopifnot(max(abs(d[[paste0("GI",i)]] - 200*exp(-2*d$time)*d$time^i/factorial(i))) < 1e-5)
 stopifnot(abs(tail(d$LOSS,1)-100/8)<1e-5)
 # Independently integrate fluxes from concentrations, separate from solver states.
 integral <- function(y) sum(diff(d$time)*(head(y,-1)+tail(y,-1))/2)
 u <- x$compound$fu*d$C_liver/x$compound$K_liver
 v <- x$compound$fu*d$C_kidney/x$compound$K_kidney
 stopifnot(abs(integral(3*u/(.1+u))-tail(d$ELIM_H,1))<1e-4,
   abs(integral(v*(openpbpk_parameters(x)$GFR+5)*.6)-tail(d$ELIM_R,1))<1e-4)
 f <- tempfile()
 openpbpk_write_scenario(r,f)
 stopifnot(isTRUE(all.equal(openpbpk_read_scenario(f)$data,d,tolerance=1e-7)))
 for(bad in list(list(Km=1),list(CLsec=1,Freabs=2),list(Kgas=0,Ktrans=1)))
   stopifnot(inherits(try(openpbpk_set_kinetics(m,c(bad,list(source="test"))),silent=TRUE),"try-error"))
}

for (name in c("whole_body","minimal_pbpk")) {
 m <- openpbpk_load_model(name)
 k <- list(source="Synthetic benchmark",Kgas=1,Ktrans=1,Kdiss=1,S0=1000,Vfluid=1,
           pHgas=2,pKaSol=3,species="acid",Fmet=.4,MRatio=1.2,Vmet=8,CLmet=2)
 x <- openpbpk_set_kinetics(m,k)
 r <- openpbpk_simulate_oral(x,end=12,delta=.002)
 d <- r$data
 stopifnot(all(openpbpk_validate(r)$passed),abs(openpbpk_parameters(x)$Dcap-1100)<1e-6,
   max(abs(d$DEPOT-100*exp(-d$time)))<1e-5,
   max(abs(d$DISS-100*d$time*exp(-d$time)))<1e-5)
 # Integrating factor for the independent one-compartment product.
 formation <- .4*1.2*m$compound$CLint*m$compound$fu*d$C_liver/m$compound$K_liver
 weighted <- formation*exp(.25*d$time)
 exact <- c(0,cumsum(diff(d$time)*(head(weighted,-1)+tail(weighted,-1))/2))*exp(-.25*d$time)
 stopifnot(max(abs(exact-d$MET))<1e-5,max(abs(d$MET-8*d$C_metabolite))<1e-8)
 # Capacity-limited regime with constant excess solid.
 k$S0 <- 0.1
 k$species <- "base"
 y <- openpbpk_set_kinetics(m,k)
 limited <- openpbpk_simulate_oral(y,end=2)
 stopifnot(abs(openpbpk_parameters(y)$Dcap-1.1)<1e-8,
   max(abs(limited$data$DISS-.55*(1-exp(-2*limited$data$time))))<1e-6)
 multi <- openpbpk_simulate_oral(y,n=3,interval=4,end=12)
 stopifnot(all(openpbpk_validate(multi)$passed))
 file <- tempfile()
 openpbpk_write_scenario(multi,file)
 stopifnot(isTRUE(all.equal(multi$data,openpbpk_read_scenario(file)$data,tolerance=1e-6)))
}

for(name in c("minimal_pbpk","whole_body")) {
 m <- openpbpk_load_model(name)
 k <- list(source="Parallel product test",Fmet=.5,MRatio=1,Vmet=10,CLmet=2,
   Fmet2=.25,MRatio2=2,Vmet2=5,CLmet2=1,Fmet3=.25,MRatio3=.8,Vmet3=6,CLmet3=0)
 x <- openpbpk_set_kinetics(m,k)
 for(route in c("iv","oral")) {
   r <- openpbpk_simulate(x,route=route,n=2,interval=6,end=12)
   d <- r$data
   # Products 1 and 2 have equal mass formation and elimination constants.
   # Product 3 is retained, so its mass is known directly from the hepatic sink.
   stopifnot(all(openpbpk_validate(r)$passed),
     max(abs(d$C_metabolite2-2*d$C_metabolite))<1e-6,
     max(abs(d$C_metabolite3*6-.2*d$ELIM_H))<1e-6,
     max(abs(d$AUC_METABOLITE2-2*d$AUC_METABOLITE))<1e-6)
   file <- tempfile()
   openpbpk_write_scenario(r,file)
   stopifnot(isTRUE(all.equal(openpbpk_read_scenario(file)$data,d,tolerance=1e-6)))
 }
 for (bad in list(within(k,Fmet3<-.3),k[names(k)!="Vmet2"],k[!grepl("2$",names(k))]))
   stopifnot(inherits(try(openpbpk_set_kinetics(m,bad),silent=TRUE),"try-error"))
}
