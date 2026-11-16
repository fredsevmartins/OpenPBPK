# PBPK-018 — Body-weight scaling
# Run after installing OpenPBPK; mg, L, h.
# Reference adult human, illustrative compound; no clinical validation.
library(OpenPBPK)
model <- openpbpk_load_model("physiological_scenarios")
a <- openpbpk_simulate(model)
b <- openpbpk_simulate(openpbpk_set_physiology(model,body_weight=100))
print(openpbpk_plot(openpbpk_compare(adult70kg=a,adult100kg=b)))
