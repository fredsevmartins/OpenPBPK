# PBPK-028 — Monte Carlo simulation
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("population_pbpk")
result <- openpbpk_population(model,n=30,seed=28)
print(openpbpk_plot(result,type="distribution"))
