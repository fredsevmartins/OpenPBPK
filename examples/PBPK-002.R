# PBPK-002 — Whole-body IV bolus
# Run after installing OpenPBPK; mg, L, h.
# Reference adult human, illustrative compound; no clinical validation.
library(OpenPBPK)
model <- openpbpk_load_model("whole_body")
result <- openpbpk_simulate_iv(model)
print(openpbpk_plot(result))
