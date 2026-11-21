# Compound: OpenPBPK illustrative defaults. See docs/inputs.md.
library(OpenPBPK)
m <- openpbpk_load_model("whole_body")
coarse <- openpbpk_simulate_iv(m,delta=.1,dense=FALSE)
fine <- openpbpk_simulate_iv(m,delta=.001,dense=FALSE)
print(openpbpk_metrics(coarse))
print(openpbpk_metrics(fine))
stopifnot(abs(openpbpk_metrics(coarse)$AUC-openpbpk_metrics(fine)$AUC)<1e-4)
