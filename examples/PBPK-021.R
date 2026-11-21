# PBPK-021 — Plasma concentration prediction
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("prediction_evaluation")
result <- openpbpk_simulate_oral(model)
print(result$data[c("time","C_plasma")][1:10,])
print(openpbpk_plot(result,log=TRUE))
