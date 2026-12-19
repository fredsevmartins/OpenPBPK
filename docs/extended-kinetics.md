# Simulate parallel hepatic metabolites

[README](../README.md) · [Inputs](inputs.md) · [Equations](equations.md) · [Output columns](outputs.md#optional-states-in-r)

This example uses OpenPBPK 0.7.0 to follow a parent compound and three products over 24 hours. The values are synthetic. The same pathway groups work in `whole_body` and `minimal_pbpk`. The first reports venous plasma and the second reports mixed plasma.

## Choose the pathways

Pass one named list to `openpbpk_set_kinetics()`. Include a nonempty `source` and every field of each selected group. Each call replaces the previous list. Keep all groups you wish to retain.

| Mechanism | Required inputs | Interpretation |
| --- | --- | --- |
| Saturable hepatic metabolism | `Vmax` (mg/h), `Km` (mg/L) | Acts on unbound plasma-equivalent concentration in the liver. Set linear CLint to zero if this is the only hepatic pathway. |
| Renal handling | `CLsec` (L/h), `Freabs` (0–1) | Reabsorption applies to filtered and secreted drug. Keep the independent CLrenal term at zero if it covers the same removal. |
| Oral transit | `Kgas`, `Ktrans` (1/h) | Gastric emptying feeds three serial segments. Uptake at ka competes with transit in each segment. |
| Gastric dissolution | `Kdiss` (1/h), `S0` (mg/L), `Vfluid` (L), `pHgas`, `pKaSol`, `species` | Requires oral transit. Choose `acid` or `base`. Only dissolved material empties. Fluid volume and pH are fixed. |
| Circulating product | `Fmet`, `MRatio`, `Vmet` (L), `CLmet` (L/h) | Molar yield, product-to-parent molar mass ratio, distribution volume and clearance. Each product has one circulating compartment. |

Use the original four product keys for one metabolite. Add all four keys with suffix 2 for a second product, then suffix 3 for a third. The sum of yields cannot exceed one. Any remainder represents untracked hepatic loss. All products form directly from the parent. The model excludes sequential conversion, product distribution across tissues and feedback on the parent.

## Run the example

The assumed monoprotic base has a gastric capacity of 0.1 L × 10 mg/L × (1 + 10^(3 − 2)) = 11 mg. This limits the dissolved amount at a given time. More solid can dissolve as the stomach empties.

```r
library(OpenPBPK)
model <- openpbpk_load_model("whole_body")
pathways <- list(
  source = "Synthetic example for teaching",
  Kgas = 1, Ktrans = 1,
  Kdiss = 1, S0 = 10, Vfluid = 0.1, pHgas = 2, pKaSol = 3, species = "base",
  Fmet  = 0.50, MRatio  = 1.0, Vmet  = 10, CLmet  = 2,
  Fmet2 = 0.25, MRatio2 = 2.0, Vmet2 =  5, CLmet2 = 1,
  Fmet3 = 0.25, MRatio3 = 0.8, Vmet3 =  6, CLmet3 = 0
)
model <- openpbpk_set_kinetics(model, pathways)
run <- openpbpk_simulate_oral(model, dose = 100, end = 24, delta = 0.05)
stopifnot(all(openpbpk_validate(run)$passed))
curves <- c("C_plasma", "C_metabolite", "C_metabolite2", "C_metabolite3")
exposure <- do.call(rbind, lapply(curves, function(key) {
  openpbpk_metrics(run, compartment = key, window = c(0, 24))
}))
print(exposure[, c("compartment", "AUC", "Cmax", "Tmax")])
```

Expected values rounded for display with OpenPBPK 0.7.0 and mrgsolve 2.0.1 follow.

| Curve | AUC (mg·h/L) | Sampled Cmax (mg/L) | Tmax (h) |
| --- | ---: | ---: | ---: |
| Parent plasma | 9.8807 | 0.6356 | 18.50 |
| Product 1 | 1.9630 | 0.1458 | 21.85 |
| Product 2 | 3.9260 | 0.2916 | 21.85 |
| Product 3 | 3.3327 | 0.3577 | 24.00 |

Products 1 and 2 receive equal mass input because the molar yield multiplied by the mass ratio equals 0.5 for each. Both elimination rate constants are 0.2/h. The second volume is half the first, so the second concentration and AUC are twice the first. Product 3 has zero clearance. Its maximum at the last sample indicates accumulation through the end of the window. It does not establish a later peak time.

## Verify and replay

Run this block in the same R session. The first check tests the concentration ratio. The second expresses the retained mass of product 3 in parent equivalents. Its cleared mass is zero in this example. For nonzero clearance, include the corresponding `MET_OUT` amount before dividing by the molar mass ratio.

```r
d <- run$data
stopifnot(
  max(abs(d$C_metabolite2 - 2 * d$C_metabolite)) < 1e-6,
  max(abs((d$MET3 + d$MET_OUT3) / pathways$MRatio3 -
          pathways$Fmet3 * d$ELIM_H)) < 1e-6
)
path <- tempfile(fileext = ".json")
openpbpk_write_scenario(run, path, window = c(0, 24))
replayed <- openpbpk_read_scenario(path)
stopifnot(isTRUE(all.equal(run$data, replayed$data, tolerance = 1e-6)))
```

The [kinetics tests](../tests/kinetics.R) also exercise repeated dosing, both routes, invalid groups and both model structures. These checks establish numerical consistency for the tested cases. The [theophylline benchmark](../inst/benchmarks/theophylline/README.md) evaluates parent concentrations within a single study and provides no experimental validation of these metabolites.
