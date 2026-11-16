# PBPK-023 — AUC prediction
# Run after installing OpenPBPK; mg, L, h.
# Reference adult human, illustrative compound; no clinical validation.
library(OpenPBPK)
model <- openpbpk_load_model("whole_body")
result <- openpbpk_simulate(model,end=240,delta=.02)
print(openpbpk_metrics(result))
print(openpbpk_plot(result,tissues=c("C_liver","C_kidney","C_plasma"),type="exposure"))
