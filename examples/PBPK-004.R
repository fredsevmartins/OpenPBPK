# PBPK-004 — Oral administration
# Run after installing OpenPBPK; mg, L, h.
# Reference adult human, illustrative compound; no clinical validation.
library(OpenPBPK)
model <- openpbpk_load_model("oral")
result <- openpbpk_simulate_oral(model)
print(openpbpk_plot(result))
