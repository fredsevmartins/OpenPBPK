# PBPK-016 — Cardiac output sensitivity
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("whole_body")
a <- openpbpk_simulate(model)
b <- openpbpk_simulate(openpbpk_set_physiology(model,flow_scale=.7))
print(openpbpk_plot(openpbpk_compare(reference=a,reduced_flow=b)))
