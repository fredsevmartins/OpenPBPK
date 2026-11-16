# PBPK-026 — Local sensitivity analysis
# Run after installing OpenPBPK; mg, L, h.
# Reference adult human, illustrative compound; no clinical validation.
library(OpenPBPK)
model <- openpbpk_load_model("sensitivity_analysis")
result <- openpbpk_sensitivity(model,parameters=c("CLint","fu","K_adipose"),fraction=.05)
print(result)
print(openpbpk_plot(result))
