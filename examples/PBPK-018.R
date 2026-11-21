# PBPK-018 — Body-weight scaling
# Compound: OpenPBPK illustrative defaults. See docs/inputs.md.
library(OpenPBPK)

model <- openpbpk_load_model("physiological_scenarios")
# Change weight_kg to explore another adult within 40–200 kg.
weight_kg <- 100
scaled <- openpbpk_set_physiology(model, body_weight = weight_kg)

# A fixed dose in mg isolates the change in physiology.
dose_mg <- 100
a <- openpbpk_simulate_iv(model, dose = dose_mg)
b <- openpbpk_simulate_iv(scaled, dose = dose_mg)
print(openpbpk_plot(openpbpk_compare(reference = a, scaled = b)))
