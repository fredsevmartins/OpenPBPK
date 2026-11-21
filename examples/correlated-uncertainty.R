# Compound: OpenPBPK illustrative defaults. See docs/inputs.md.
library(OpenPBPK)
m <- openpbpk_load_model("whole_body")
v <- c(body_weight=.15,CLint=.25,fu=.1)
correlation <- diag(3)
correlation[1,2] <- correlation[2,1] <- .5
pop <- openpbpk_population(m,n=20,variability=v,correlation=correlation,seed=20)
print(openpbpk_plot(pop))
u <- openpbpk_uncertainty(m,n_outer=3,n_inner=5,seed=20)
print(openpbpk_plot(u))
