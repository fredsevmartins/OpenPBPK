# PBPK-017 — Organ blood flow sensitivity
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("whole_body")
# Explicit redistribution: renal flow increases at the expense of rest.
p <- model$physiology
shift <- .1*p$flows[["kidney"]]
p$flows["kidney"] <- p$flows["kidney"]+shift
p$flows["rest"] <- p$flows["rest"]-shift
stopifnot(p$flows[["rest"]]>0)
model$physiology <- p
result <- openpbpk_simulate(model)
stopifnot(all(openpbpk_validate(result)$passed))
print(openpbpk_plot(result))
