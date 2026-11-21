# PBPK-012 — Hepatic extraction ratio
# Run after installing OpenPBPK; mg, L, h.
# Compound: OpenPBPK illustrative defaults unless overridden below. See docs/inputs.md.
library(OpenPBPK)
model <- openpbpk_load_model("hepatic_clearance")
p <- openpbpk_parameters(model)
Qh <- p$Q_hepatic_artery+p$Q_gut
CLint <- c(1,10,100,1000)
print(data.frame(CLint=CLint,extraction=p$fu*CLint/(Qh*p$BP+p$fu*CLint)))
result <- openpbpk_simulate_oral(model)
print(openpbpk_plot(result))
