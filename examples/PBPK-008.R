# PBPK-008 — Adipose distribution
# Run after installing OpenPBPK; mg, L, h.
# Reference adult human, illustrative compound; no clinical validation.
library(OpenPBPK)
model <- openpbpk_load_model("tissue_distribution")
base <- openpbpk_simulate(model)
model <- openpbpk_set_compound(model,K_adipose=5)
result <- openpbpk_simulate(model)
print(openpbpk_plot(result,tissues=c("C_plasma","C_adipose")))
print(openpbpk_metrics(result,"C_adipose"))
