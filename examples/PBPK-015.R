# PBPK-015 — Clearance sensitivity
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("hepatic_clearance")
result <- openpbpk_sensitivity(model,parameters=c("CLint","fu"))
print(result)
print(openpbpk_plot(result))
