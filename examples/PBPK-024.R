# PBPK-024 — Cmax prediction
# Run after installing OpenPBPK; mg, L, h.
# Reference adult human, illustrative compound; no clinical validation.
library(OpenPBPK)
model <- openpbpk_load_model("oral")
result <- openpbpk_simulate_oral(model,delta=.01)
print(openpbpk_metrics(result))
