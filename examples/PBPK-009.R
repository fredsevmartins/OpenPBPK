# PBPK-009 — Brain distribution
# Run after installing OpenPBPK; mg, L, h.
# Reference adult human, illustrative compound; no clinical validation.
library(OpenPBPK)
model <- openpbpk_load_model("tissue_distribution")
base <- openpbpk_simulate(model)
model <- openpbpk_set_compound(model,K_brain=5)
result <- openpbpk_simulate(model)
print(openpbpk_plot(result,tissues=c("C_plasma","C_brain")))
print(openpbpk_metrics(result,"C_brain"))
