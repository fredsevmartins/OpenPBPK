# PBPK-010 — Perfusion-limited distribution
# Run after installing OpenPBPK; mg, L, h.
# Reference adult human, illustrative compound; no clinical validation.
library(OpenPBPK)
model <- openpbpk_load_model("whole_body")
result <- openpbpk_simulate(openpbpk_set_physiology(model,flow_scale=.5))
print(openpbpk_plot(result,tissues=c("C_muscle","C_brain","C_liver")))
