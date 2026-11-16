# PBPK-030 — Reproducible scientific report
# Run after installing OpenPBPK; mg, L, h.
# Reference adult human, illustrative compound; no clinical validation.
library(OpenPBPK)
model <- openpbpk_load_model("whole_body")
result <- openpbpk_simulate_oral(model)
# Source and serialized inputs are always generated. Rendering requires Pandoc.
report <- openpbpk_report(result,file=file.path(tempdir(),"PBPK-030.Rmd"))
stopifnot(file.exists(report))
print(report)
