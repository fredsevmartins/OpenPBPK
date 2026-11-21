# PBPK-014 — Combined elimination
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("whole_body")
result <- openpbpk_simulate(model,end=240)
print(tail(result$data[c("time","ELIM_H","ELIM_R")]))
print(openpbpk_plot(result))
