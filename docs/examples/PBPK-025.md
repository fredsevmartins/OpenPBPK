# PBPK-025: Predicted versus observed

Run `source("examples/PBPK-025.R")` from the repository after installation.

Purpose: demonstrate predicted versus observed using the documented perfusion-limited equations.

Inputs: reference 70 kg adult physiology and hypothetical compound, dose in mg, time in h, concentration in mg/L. Scenario changes appear explicitly in the script.

Output: the script prints concentration plots, exposure metrics, or workflow-specific results. It runs independently, with no earlier example required.

Interpretation: numerical demonstrations do not establish experimental or clinical predictive validity. See [equations](../equations.md) and the script for model assumptions.

For a trough and a post-bolus observation recorded at the same visit time, provide the sampling order alongside each concentration. This example uses illustrative concentrations in mg/L. The sample at 4.015 h falls between the regular hourly outputs.

```r
library(OpenPBPK)
model <- openpbpk_load_model("whole_body")
result <- openpbpk_simulate_iv(model, dose=100, interval=4, n=2,
                              end=8, delta=1, dense=FALSE)
samples <- data.frame(time=c(4, 4, 4.015), concentration=c(1, 26, 8),
                      dose_side=c("pre", "post", "post"))
openpbpk_evaluate(result, samples)$data
```

Use the sample collection record to assign the side at a bolus. A rounded timestamp alone cannot establish whether the sample preceded the dose.
