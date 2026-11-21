# PBPK-027 — Global sensitivity analysis
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("sensitivity_analysis")
# Global LHS rank-correlation screening, not Sobol indices.
result <- openpbpk_sensitivity(model,method="global",n=32,seed=27,parameters=c("CLint","fu","K_adipose"))
print(result)
print(openpbpk_plot(result))
