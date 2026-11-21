# PBPK-001 — Minimal PBPK model
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("minimal_pbpk")
result <- openpbpk_simulate(model)
stopifnot(all(openpbpk_validate(result)$passed))
print(openpbpk_plot(result))
