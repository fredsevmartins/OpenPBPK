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
