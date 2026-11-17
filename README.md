# OpenPBPK

Open-source PBPK modeling and simulation in R, powered by **mrgsolve**.

OpenPBPK provides two executable ODE structures and twelve named model/workflow configurations. It supports IV bolus, infusion, first-order oral absorption, repeated dosing, adult physiology scenarios, tissue profiles, virtual populations, sensitivity screening, NCA, prediction evaluation, and reproducible reports.

```r
install.packages(c("mrgsolve", "ggplot2", "jsonlite"))
# From a repository checkout, using an R installation with a C++ compiler:
# R CMD INSTALL .
library(OpenPBPK)
model <- openpbpk_load_model("minimal_pbpk")
result <- openpbpk_simulate(model, dose = 100, route = "iv", end = 48)
openpbpk_plot(result)
openpbpk_validate(result)
```

Install optional workflow packages with `install.packages(c("PKNCA", "deSolve", "lhs", "sensitivity", "rmarkdown", "knitr", "testthat", "renv"))`. Model compilation requires a working C++ toolchain (Rtools on Windows, command-line tools on macOS, r-base-dev, build-essential and gfortran on Linux). Reports need Pandoc; PDF additionally needs LaTeX. No compiled model binaries are shipped.

## Version 0.2 improvements

ODE-integrated exposure, NCA convergence diagnostics, concentration-only metrics, parameter-specific evidence, correlated populations, nested uncertainty, Sobol analysis, an independent whole-body deSolve reference and a published theophylline benchmark. See [details and limitations](docs/improvements-0.2.md).

```r
openpbpk_metrics(result) # ODE AUC; optional independent PKNCA diagnostic
openpbpk_provenance(model)
protocol <- openpbpk_protocol(dose=100, route="oral", n=3, interval=8)
oral <- openpbpk_run(model, protocol, end=24)
benchmark <- openpbpk_benchmark()
benchmark$metrics
```

## Scientific scope

The **minimal** model contains blood, liver, kidney, and remaining tissue. The **whole-body** model has arterial/venous blood, lung, liver, kidney, muscle, adipose, brain, gut, and remaining tissue. Both execute through mrgsolve. Ten further names configure documented applications of these two structures rather than claiming ten independent physiological theories.

The reference adult physiology is transcribed from the human tables in **httk 2.7.4**, retaining row-level source references. All default compound values and the arterial blood fraction are explicitly illustrative. A published theophylline case provides observed-data comparison with held-out participants within one study, under explicit simplifying assumptions. General clinical, pediatric, disease-specific or regulatory validation is not claimed. Population variability is illustrative; optional user-specified Gaussian-copula correlations and parameter-specific CVs are supported. Weight draws are explicitly truncated to 40–200 kg. Adult weight scaling is an explicitly labeled scenario. Metadata such as pKa and logP do not automatically generate partition coefficients. The renal model is simplified perfusion-limited filtration with optional intrinsic renal removal.

See [equations, units, routing and assumptions](docs/equations.md), [physiology provenance](inst/physiology/README.md), [model cards](docs/models.md), [API guide](docs/api.md), and [validation evidence](validation/README.md).

## Workflows

```r
model <- openpbpk_set_compound(model, fu = 0.2, CLint = 30,
  provenance = "Illustrative scenario")
oral <- openpbpk_simulate_oral(model, dose = 100)
repeat_dose <- openpbpk_multiple_doses(model, dose = 100, n = 5, interval = 24)
openpbpk_plot(repeat_dose, tissues = c("C_plasma", "C_liver", "C_kidney"))
openpbpk_metrics(oral) # ODE AUC, sampled peaks and PKNCA comparison
openpbpk_report(oral, file = "reports/example.Rmd")
```

Time: h; dose/amount: mg; volume: L; flow/clearance: L/h; concentration: mg/L. Tissue partition coefficients are tissue:plasma ratios; BP converts blood and plasma explicitly. Whole-body plasma means **venous plasma**; minimal plasma means the single mixed blood pool divided by BP.

## Tutorials and examples

Start with [beginner](vignettes/beginner.Rmd), then [intermediate](vignettes/intermediate.Rmd) and [advanced](vignettes/advanced.Rmd). The original [30 examples](examples/) run independently after installation: `source("examples/PBPK-001.R")`. Their matching guides are in `docs/examples/`. PBPK-025 uses **synthetic** observations to demonstrate comparison, not experimental validation.

## Local verification without GitHub Actions

Run `Rscript validation/local.R` after installing the documented local prerequisites. This single command builds and installs the source distribution in a separate library, runs all scientific tests and 35 examples, evaluates the published case and runs R CMD check. Logs, a machine-readable summary and the installable archive are saved under `validation/local-results/` (excluded from Git). It uses your computer and does not invoke or consume GitHub Actions minutes.

GitHub-hosted checks are optional and manual only (`workflow_dispatch`). Pushes and pull requests do not start them. Manually starting a hosted workflow may consume the account's Actions allowance or incur charges under its settings. Cross-platform results remain unverified until actually executed; local verification records the tested platform explicitly.

## Verification

```sh
R CMD build .
R CMD INSTALL OpenPBPK_0.2.1.tar.gz
Rscript -e 'testthat::test_local()'
Rscript validation/run.R
Rscript validation/examples.R
R CMD check --no-manual OpenPBPK_0.2.1.tar.gz
```

Tests cover mass conservation, positivity, flow/volume accounting, dose proportionality, tolerance refinement, partition equilibrium, analytical well-stirred clearance/first pass, and independent deSolve minimal and whole-body references. The local verification command runs package checks, scientific tests and all examples; GitHub Actions offers an optional manual workflow. Passing these checks establishes numerical and structural evidence for the implemented equations, not predictive validity against experiments.

GPL-3-or-later. Physiology data attribution and the upstream MIT notice are retained in `inst/physiology/`.
