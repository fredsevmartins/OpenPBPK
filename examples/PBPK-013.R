# PBPK-013 — Renal clearance
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("renal_clearance")
model <- openpbpk_set_compound(model,CLint=0,filtration=1,CLrenal=0)
result <- openpbpk_simulate(model)
stopifnot(tail(result$data$ELIM_R,1)>0,tail(result$data$ELIM_H,1)==0)
print(openpbpk_plot(result))
