# PBPK-029 — Model comparison
# Run after installing OpenPBPK; mg, L, h.
# Reference adult human, illustrative compound; no clinical validation.
library(OpenPBPK)
minimal <- openpbpk_simulate(openpbpk_load_model("minimal_pbpk"))
whole <- openpbpk_simulate(openpbpk_load_model("whole_body"))
print(openpbpk_plot(openpbpk_compare(minimal=minimal,whole_body=whole)))
