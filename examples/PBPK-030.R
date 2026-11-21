# PBPK-030 — Reproducible scientific report
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("whole_body")
result <- openpbpk_simulate_oral(model)
# Source and serialized inputs are always generated. Rendering requires Pandoc.
report <- openpbpk_report(result,file=file.path(tempdir(),"PBPK-030.Rmd"))
stopifnot(file.exists(report))
print(report)
