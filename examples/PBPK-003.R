# PBPK-003 — Whole-body IV infusion
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("intravenous")
result <- openpbpk_simulate_iv(model, infusion=2)
stopifnot(all(openpbpk_validate(result)$passed))
print(openpbpk_plot(result))
