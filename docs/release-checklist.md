# Release status — 0.1.0 unreleased

Executed locally:

- R package source build and installation.
- Two mrgsolve kernels and twelve executable configurations.
- Target beginner workflow and all 19 public functions.
- 150 passing assertions; no failures, warnings or skips.
- Thirty independently executable examples.
- Independent minimal deSolve reference, analytical clearance/equilibrium benchmarks and accounting checks.
- Package examples and three vignette rebuilds.
- R CMD check --no-manual, Status OK.
- HTML/PDF scientific reports and inspected concentration plot.
- renv lockfile generated from the tested package versions.

Still to verify before publishing:

- Run the committed GitHub Actions workflow on GitHub; changes have not been pushed from this workspace.
- Exercise a clean renv restore on another machine and test other operating systems before claiming support beyond Linux.
- Maintainer review of scientific scope, source attribution and release metadata. Maintainer identity is taken from the initial repository commit.

Scientific limitations remain explicit in the models and documentation: hypothetical compounds, adult reference physiology, assumed variability, simplified linear perfusion-limited distribution/elimination and no compound-specific experimental validation. Future predictive claims require observed datasets with traceable provenance and quantitative evaluation; present synthetic examples provide no experimental evidence. Global sensitivity is rank screening, not Sobol decomposition. These limits are not removed by passing numerical checks.
