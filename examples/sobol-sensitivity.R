# Compound: OpenPBPK illustrative defaults. See docs/inputs.md.
library(OpenPBPK)
m <- openpbpk_load_model("whole_body")
# Independent uniform input bounds; small demonstration, not final index precision.
s <- openpbpk_sensitivity(m,method="sobol",n=128,nboot=100,seed=20)
print(s)
print(attr(s,"estimates"))
print(openpbpk_plot(s))
