# PBPK-025 — Predicted versus observed
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("prediction_evaluation")
result <- openpbpk_simulate_oral(model)
# SYNTHETIC observations for workflow verification, not experimental evidence.
i <- seq(11,nrow(result$data),by=30)
observed <- data.frame(time=result$data$time[i],concentration=result$data$C_plasma[i]*1.05)
evaluation <- openpbpk_evaluate(result,observed)
print(evaluation$RMSE)
print(openpbpk_plot(evaluation))
print(openpbpk_plot(evaluation,type="residual"))
