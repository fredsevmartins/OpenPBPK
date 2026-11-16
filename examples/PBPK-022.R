# PBPK-022 — Tissue concentration prediction
# Run after installing OpenPBPK; mg, L, h.
# Reference adult human, illustrative compound; no clinical validation.
library(OpenPBPK)
model <- openpbpk_load_model("tissue_distribution")
result <- openpbpk_simulate(model)
print(openpbpk_plot(result,tissues=c("C_liver","C_kidney","C_brain")))
