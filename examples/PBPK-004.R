# PBPK-004 — Oral administration
# Run after installing OpenPBPK; mg, L, h.
# Compare the built-in illustrative compound with a second hypothetical input set.
library(OpenPBPK)

model <- openpbpk_load_model("whole_body")
custom <- openpbpk_set_compound(
  model, name = "Hypothetical oral compound", molecular_weight = 350,
  fu = 0.15, BP = 0.9, CLint = 18, K_liver = 2.5,
  ka = 0.6, fa = 0.75, fg = 0.9,
  classification = "assumed illustrative",
  provenance = "Hypothetical values for PBPK-004"
)

# Molecular weight is recorded in g/mol. ka (1/h), fa and fg drive oral input.
dose_mg <- 100
result <- openpbpk_simulate_oral(model, dose = dose_mg)
custom_result <- openpbpk_simulate_oral(custom, dose = dose_mg)
inputs <- openpbpk_provenance(custom)
print(inputs[inputs$parameter %in% c("molecular_weight", "ka", "fa", "fg"), ])
print(openpbpk_plot(openpbpk_compare(default = result, custom = custom_result)))
