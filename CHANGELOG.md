# Changelog

## 0.2.1

- Simulations include every administration and in-range infusion end even with sparse output. Concentrations at an administration time reflect the post-dose state. Mass accounting uses the recorded dose times.
- Prediction evaluation now obtains mrgsolve output at the observation times. A sample taken immediately before an IV bolus can be labeled `dose_side = "pre"`. This also allows paired trough and post-dose samples with the same recorded time.

## 0.2.0 — unreleased

Added a single-command local verification path and made hosted Actions manual only, so publication and package use do not depend on Actions billing.

ODE-integrated AUC and NCA convergence diagnostics; dense event output; per-variable units and concentration-only APIs; rejection of inactive parameters; parameter-specific evidence and uncertainty; model-independent dosing protocols; correlated variability and nested uncertainty; package-based Sobol estimators; independent whole-body deSolve reference; published Theoph calibration/held-out case; five extended examples; three-platform CI and clean restore checks. See docs/improvements-0.2.md for scientific assumptions and limitations.

## 0.1.0 — unreleased

Initial R package: two amount-based mrgsolve kernels, twelve workflow names, sourced adult physiology, IV/oral/repeated dosing, distribution and clearance, illustrative adult populations, local/global sensitivity screening, PKNCA exposure, evaluation, plots and R Markdown reports. Thirty independent examples and numerical/scientific checks. No claim of experimental or clinical validation.
