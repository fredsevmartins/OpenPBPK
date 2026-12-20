# Changelog

## 0.7.0.9000 (development)

- Introduced the [noncommercial license](LICENSE) for eligible original material. Prior GPL grants and upstream licenses remain intact. No model or numerical changes.

## 0.7.0

- Added a second and third parallel hepatic product to both adult structures. Products share the parent hepatic sink and have separate concentration, AUC and elimination states.
- Kept the original first-product keys. Additional groups use suffixes `2` and `3` in order. The combined molar yield cannot exceed one.
- [Verification cases](tests/kinetics.R) cover product mass identities, repeated oral and IV administration, invalid groups and scenario replay. [Worked example](docs/extended-kinetics.md)

## 0.6.0

- Added optional capacity-limited gastric dissolution for oral transit. The model uses fixed gastric pH and volume, intrinsic solubility and monoprotic ionization.
- Added a circulating hepatic metabolite with first-order elimination and a separate balance in parent equivalents.

## 0.5.0

- Added `openpbpk_set_kinetics()` for parallel Michaelis–Menten metabolism, renal secretion and reabsorption, and gastric emptying into three intestinal segments.
- Added scenario schema 2 for optional kinetics, retained schema 1 support and recorded pathway assumptions in reports. Incomplete schema 2 inputs are rejected.

## 0.4.0

- Added `openpbpk_set_organs()` for absolute organ volumes and flows after adult scaling. Remaining tissues balance the volume and flow budgets. [Organ tests](tests/organs.R)

## 0.3.0

- Added Poulin–Theil, Berezhkovskiy, Rodgers–Rowland and Schmitt tissue partition estimates, equilibrium Vss and hepatic IVIVE from microsomes or hepatocytes. [Prediction tests](tests/prediction.R)

## 0.2.1

- Simulations include every administration and in-range infusion end even with sparse output. Concentrations at an administration time reflect the post-dose state. Mass accounting uses the recorded dose times.
- Prediction evaluation now obtains mrgsolve output at the observation times. A sample taken immediately before an IV bolus can be labeled `dose_side = "pre"`. This also allows paired trough and post-dose samples with the same recorded time.

## 0.2.0 — unreleased

Added a single-command local verification path and made hosted Actions manual only, so publication and package use do not depend on Actions billing.

ODE-integrated AUC and NCA convergence diagnostics; dense event output; per-variable units and concentration-only APIs; rejection of inactive parameters; parameter-specific evidence and uncertainty; model-independent dosing protocols; correlated variability and nested uncertainty; package-based Sobol estimators; independent whole-body deSolve reference; published Theoph calibration/held-out case; five extended examples; three-platform CI and clean restore checks. See docs/improvements-0.2.md for scientific assumptions and limitations.

## 0.1.0 — unreleased

Initial R package: two amount-based mrgsolve kernels, twelve workflow names, sourced adult physiology, IV/oral/repeated dosing, distribution and clearance, illustrative adult populations, local/global sensitivity screening, PKNCA exposure, evaluation, plots and R Markdown reports. Thirty independent examples and numerical/scientific checks. No claim of experimental or clinical validation.
