# PBPK-005 — Single versus multiple dosing
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("repeated_dosing")
single <- openpbpk_simulate(model,end=120)
multiple <- openpbpk_multiple_doses(model,n=5,end=120)
print(openpbpk_plot(openpbpk_compare(single=single,multiple=multiple)))
