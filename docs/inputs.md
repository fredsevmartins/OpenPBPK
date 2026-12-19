# Configure a compound and an adult population

[README](../README.md) · [Workflows](workflows.md) · [Worked examples](../examples/README.md) · [R API](api.md)

## Choose how to supply parameters

1. Set adult weight and global flow and filtration factors. Apply [absolute organ edits](../README.md#adult-organ-scenarios) next. Liver volume affects IVIVE, and tissue volumes affect equilibrium Vss.
2. Set the unbound plasma fraction `fu` and blood-to-plasma ratio `BP`. For [Kp prediction](../README.md#exploratory-kp-equilibrium-vss-and-ivive), supply logP and ionization (`neutral`, `acid` or `base`). Supply pKa for a monoprotic acid or base only. Choose one method and apply its tissue-to-plasma ratios. Repeat prediction if you change the underlying inputs.
3. For hepatic IVIVE, pair microsomal activity (µL/min/mg protein) with mg protein/g liver, or hepatocyte activity (µL/min per million cells) with millions of cells/g liver. Supply the incubation unbound fraction `fu_inc` once. Use 1 if activity is already corrected. The result is unbound intrinsic clearance in L/h.
4. Add [optional kinetic pathways](extended-kinetics.md#choose-the-pathways) together. Record the origin of inputs and identify synthetic assumptions. Check for overlap with linear clearance before simulating.

## Identify the compound

| Example | Compound and source |
| --- | --- |
| Numbered scripts and the CLI `illustrative` case | The built-in **Illustrative compound** starts at 300 g/mol, with `fu = 0.10`, `BP = 1` and `CLint = 10` L/h. Individual scripts may override parameters. |
| PBPK-004 oral comparison | The built-in compound and a second, explicitly hypothetical input set at 350 g/mol. |
| Published benchmark and CLI `theophylline` case | **Theophylline**, with observed concentrations, subject-specific weights and a frozen fitted parameter set. The fit uses apparent `CLint`, `ka` and a shared tissue Kp under study-specific assumptions. |

Call `openpbpk_compound()` to inspect the full built-in template. The
theophylline study and its fitted parameters are documented separately from
the illustrative defaults. [Theophylline data and assumptions](../inst/benchmarks/theophylline/README.md)

## Change compound inputs

Run `source("examples/PBPK-004.R")` to compare the default oral profile to
a second hypothetical compound. The example changes the molecular weight,
binding, clearance, liver partition and oral absorption inputs. This shorter
script shows the same configuration and how to inspect it.

```r
library(OpenPBPK)

model <- openpbpk_load_model("whole_body")
model <- openpbpk_set_compound(
  model,
  name = "Hypothetical oral compound", molecular_weight = 350,
  fu = 0.15, BP = 0.9, CLint = 18, K_liver = 2.5,
  ka = 0.6, fa = 0.75, fg = 0.9,
  classification = "assumed illustrative",
  provenance = "Hypothetical values for PBPK-004"
)
result <- openpbpk_simulate_oral(model, dose = 100, end = 24)
openpbpk_provenance(model)
openpbpk_metrics(result)
```

The setter updates the fields you supply. Review `openpbpk_provenance(model)`
for values, units and sources, and `openpbpk_parameters(model)` for effective
ODE inputs. For a new compound, review the inherited defaults and supply
sources for your measured, estimated or literature-derived parameters.

| Input | Unit | Role |
| --- | --- | --- |
| `molecular_weight` | g/mol | Compound metadata. Changing it alone leaves the simulated profile unchanged at a fixed dose in mg. |
| `logP`, `pKa`, `solubility` | Dimensionless for logP and pKa, mg/L for solubility | Metadata for documenting the input set |
| `fu`, `BP` | Fraction and blood-to-plasma ratio, respectively | Unbound plasma fraction and conversion between blood and plasma |
| `CLint`, `CLrenal` | L/h | Intrinsic hepatic clearance and additional intrinsic renal clearance |
| `K_liver`, `K_muscle` and other active `K_*` fields | Tissue-to-plasma ratio | Tissue partition coefficients. Available tissues depend on the model. |
| `ka`, `fa`, `fg` | 1/h for `ka`, fractions from 0 to 1 for `fa` and `fg` | First-order absorption rate, fraction absorbed and fraction escaping gut loss |

For a molar dose, convert to mg before passing it to OpenPBPK. For example,
200 µmol of a hypothetical 350 g/mol compound is `200 * 350 / 1000 = 70` mg.

### Set oral absorption inputs

The current models are perfusion-limited and have no direct tissue or
intestinal permeability input. A measured `Papp` or `Peff` in cm/s cannot
be passed as `ka`, `fa`, `fg` or Kp. When you have a separately justified
oral absorption scenario, vary effective `ka` and `fa` and document their
source. Use `fg` for gut loss. For example, compare `ka = 0.6` with
`ka = 0.3` 1/h at the same `fa` and `fg` to explore slower absorption as a
hypothesis. The package uses `ka × depot amount × fa × fg` as the input rate
into the liver. [Oral depot equations](equations.md)

## Change adult body weight

Use `body_weight` in **kg** for adult physiology. The supported range is
40–200 kg. The [body-weight example](examples/PBPK-018.md) compares 70 and
100 kg at a fixed 100 mg IV dose, isolating the change in physiology.
For a weight-based dose, compute mg per administration explicitly.

```r
adult_80 <- openpbpk_set_physiology(model, body_weight = 80)
dose_mg <- 1.5 * 80  # 1.5 mg/kg in this illustrative 80 kg scenario
weighted_result <- openpbpk_simulate_oral(adult_80, dose = dose_mg, end = 24)
```

## Configure a virtual adult population

Use `n` and `seed` for the population size and reproducibility. Supply
named coefficients of variation (CVs) as fractions. In this example,
`0.15` means a 15% CV for body weight. The baseline comes from the model
you pass in, and unlisted parameters stay fixed. The `dose` below is a
fixed mg amount for all simulated individuals.

```r
population <- openpbpk_population(
  adult_80,
  n = 30, seed = 20,
  variability = c(body_weight = 0.15, CLint = 0.25, fu = 0.10),
  distribution_source = "Hypothetical adult variability for the tutorial",
  route = "oral", dose = 100, end = 24
)
head(population$parameters)
openpbpk_plot(population)
```

Weights follow a lognormal distribution truncated to 40–200 kg. This
defines virtual adult variability around a chosen reference, with no
pediatric, disease-specific or demographic preset. The plot summarizes
the median and 5th–95th percentiles of the simulated profiles.
[Virtual population example](examples/PBPK-020.md) · [Correlated inputs example](../examples/correlated-uncertainty.R)

## Reuse the custom scenario

Compound and adult physiology inputs are set through the R API. The CLI
`illustrative` command starts with the package defaults and exposes regimen
and time options. To take a custom **single-adult** result back to the CLI,
write it with `openpbpk_write_scenario(weighted_result, "custom-adult.json")`
and pass that file to `replay` or `compare`.
[Replay and comparison workflows](workflows.md#replay-a-scenario)
