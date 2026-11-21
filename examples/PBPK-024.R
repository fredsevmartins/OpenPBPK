# PBPK-024 — Cmax prediction
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("oral")
result <- openpbpk_simulate_oral(model,delta=.01)
print(openpbpk_metrics(result))
