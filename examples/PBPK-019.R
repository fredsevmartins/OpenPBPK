# PBPK-019 — Physiological variability
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("population_pbpk")
result <- openpbpk_population(model,n=12,seed=19)
print(result$parameters)
print(openpbpk_plot(result))
