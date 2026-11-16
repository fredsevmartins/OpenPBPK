# Scientific verification status

Executed on Linux with R 4.5.0 and mrgsolve 2.0.1. See `evidence/` for exact package versions, session information, test/example logs, package-check output, and accounting errors. The tests exercise both ODE structures. Twelve named configurations compile through their shared structures. Thirty independently executable examples pass.

## Evidence and scope

- **Structure:** source-volume aggregation, flow closure, positive reference volumes and flows, explicit portal/pulmonary routing and zero initial amounts.
- **Accounting:** all modeled amounts include reversible tissues, depot and irreversible hepatic/renal/presystemic sinks. IV, oral, multiple boluses and multiple infusions are checked with BP of 0.6, 1 and 2. The four default single-dose reference runs have absolute mass errors below 3.1e-11 mg for 100 mg doses; tiny negative roundoff is assessed with an explicit tolerance rather than clipped away.
- **Numerics:** relative tolerance refinement from 1e-8 to 1e-10, nonnegativity, and linear dose scaling, for both kernels.
- **Analytical benchmarks:** closed-system tissue partition equilibrium and well-stirred finite-horizon approximation to AUC-infinity and oral first-pass availability. Both kernels agree within specified quadrature/terminal-tail tolerances. Reference equations are those of the well-stirred hepatic model described by Wilkinson and Shand (1975), as documented in the equation specification.
- **Independent engine:** independently written minimal-model RHS in deSolve for IV and oral dosing, compared with mrgsolve at matched times, states and parameters, including nonunit BP and presystemic loss.
- **Pharmacokinetics:** PKNCA calculates linear finite-window AUC and sampled Cmax; its API is tested against simulated values. Cmax and AUC depend on output resolution. Repeated-dose summaries currently cover the full simulated interval, not automatically a single steady-state dosing interval.
- **Workflows:** adult population reproducibility and caller RNG preservation, local/global sensitivity, scenario comparisons, synthetic prediction evaluation, plot object construction, and report source generation.
- **Reporting:** complete HTML and PDF reports were rendered locally using available Pandoc and LaTeX. Outputs are in `reports/`, outside the installed R package.

## What this establishes

These are structural, numerical and analytical checks of the implemented linear models. Default compound data are hypothetical. PBPK-025 observations are synthetic. No experimental prediction validation or clinical/regulatory suitability is claimed. No published compound-specific PBPK dataset has been reproduced. deSolve verification currently covers the minimal kernel; the whole-body kernel has mass/flow/equilibrium/clearance checks, but no independent whole-body engine implementation.

Global sensitivity means LHS Spearman screening, not Sobol variance decomposition. Population weights use an explicitly truncated 40-200 kg lognormal distribution; other variability is independent lognormal. These distributions are illustrative, not fitted demographic data.

## Reproduction

Run commands in README after installation. `record.R` regenerates dependency/session/accounting tables and the simulated reference traces under `inst/extdata/`. Those traces are generated regression artifacts, never observed data. `test-science.R` contains the independent analytical and deSolve benchmarks. `run.R` checks all configuration/route combinations. `examples.R` executes exactly 30 independent scripts.

The GitHub Actions definition runs package checks, compiler checks, all scientific tests and examples. Its hosted execution has not been verified in this workspace; it must pass after these changes reach GitHub. The renv lockfile records the successful environment; a clean renv restore on another machine has not been exercised.
