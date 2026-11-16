# PBPK-011 — Hepatic intrinsic clearance
# Run after installing OpenPBPK; mg, L, h.
# Reference adult human, illustrative compound; no clinical validation.
library(OpenPBPK)
model <- openpbpk_load_model("hepatic_clearance")
low <- openpbpk_simulate(openpbpk_set_compound(model,CLint=5))
high <- openpbpk_simulate(openpbpk_set_compound(model,CLint=100))
print(openpbpk_plot(openpbpk_compare(low=low,high=high)))
