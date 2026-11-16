# PBPK-020 — Virtual adult population
# Run after installing OpenPBPK; mg, L, h.
# Reference adult human, illustrative compound; no clinical validation.
library(OpenPBPK)
model <- openpbpk_load_model("population_pbpk")
result <- openpbpk_population(model,n=30,seed=20)
print(openpbpk_plot(result))
