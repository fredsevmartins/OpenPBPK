# PBPK-020 — Virtual adult population
# Compound: OpenPBPK illustrative defaults. See docs/inputs.md.
library(OpenPBPK)

model <- openpbpk_set_physiology(openpbpk_load_model("whole_body"), body_weight = 80)
# CVs are fractions. Unlisted parameters stay fixed.
variability <- c(body_weight = 0.15, CLint = 0.25, fu = 0.10)
result <- openpbpk_population(
  model, n = 30, seed = 20, variability = variability,
  distribution_source = "Illustrative adult variability for PBPK-020",
  route = "oral", dose = 100
)
print(head(result$parameters))
print(openpbpk_plot(result))
