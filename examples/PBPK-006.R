# PBPK-006 — Tissue partitioning
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("tissue_distribution")
model <- openpbpk_set_compound(model,K_muscle=3,K_adipose=10)
result <- openpbpk_simulate(model)
print(openpbpk_plot(result,tissues=c("C_muscle","C_adipose","C_plasma")))
