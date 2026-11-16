Historical 0.1.0 phase record. For the executed 0.2.0 improvements see [the update](improvements-0.2.md) and [release status](release-checklist.md).

# Implementation phase record

## Phase 0 — Inspection and dependencies

Files: DESCRIPTION, dependency audit, physiology archive hashes. Inspected the original README-only repository and its initial author metadata. Provisioned user-owned R 4.5.0, verified mrgsolve 2.0.1 requirements and compiled it. Tests: actual package loading and dependency API checks. Finding: no prior scientific implementation existed. Limitations: optional units/sensitivity native dependencies unavailable; they are not runtime requirements. Next: establish amount-based equations and benchmarks.

## Phase 1 — Minimal PBPK

Files: R/core.R, inst/models/minimal_pbpk.cpp, man/, tests/testthat/test-science.R. Tests: compilation, target user workflow, flow/volume closure, conservation, positivity, tolerance refinement, dose proportionality, zero initial state, analytical equilibrium and deSolve IV/oral comparisons. Finding: tissue:plasma partitioning requires BP in returning blood and explicit plasma output. Limitation: single mixed blood pool omits cardiopulmonary transit. Next: whole-body circulation.

## Phase 2 — Whole-body and physiology

Files: inst/models/whole_pbpk.cpp, inst/physiology/*.csv, source/license records, docs/equations.md. Tests: source-value reconstruction, flow closure, zero input, equilibrium and accounting. Finding: source liver flow includes portal gut supply; source lung flow cannot be treated as total pulmonary flow. Limitations: effective source volumes; illustrative blood arterial fraction; no vascular correction or separate bronchial circuit. Next: routes and elimination.

## Phase 3 — Oral, distribution and elimination

Files: both model kernels; route wrappers; compound template; clearance/distribution examples. Tests: IV/oral/repeated/infusion accounting, BP perturbation, analytical well-stirred systemic AUC and first-pass availability, PKNCA exposures. Finding: dynamic intrinsic tissue elimination already produces the well-stirred limit; applying extraction a second time would be incorrect. Limitations: linear, perfusion-limited, no transporters/metabolites/solubility-limited absorption. Next: variability and sensitivity.

## Phase 4 — Populations and sensitivity

Files: R/workflows.R; population/scenario/sensitivity examples. Tests: deterministic seeds, RNG restoration, physiological scaling closure and local/global outputs. Finding: unconstrained illustrative weight draws can leave the supported adult range; weights now follow an explicit truncated distribution. Limitations: assumed independent variability; global rank screening is not variance decomposition. Next: evaluation and reports.

## Phase 5 — Evaluation, visualization and reporting

Files: evaluation/plot/metrics/report functions, templates, reports/verification.*. Tests: interpolation/no extrapolation, synthetic zero residual benchmark, PKNCA, plot construction; actual HTML/PDF rendering. Inspected a rendered concentration plot. Findings: PKNCA's AUC options and Cmax signatures verified by execution. Limitations: finite-grid maxima/exposure, no empirical observed dataset supplied. Next: full example execution.

## Phase 6 — Example library

Files: examples/PBPK-001.R through PBPK-030.R and docs/examples/. Tests: validation/examples.R executes exactly 30 scripts independently, with no preceding example required. All pass. Findings: examples cover the requested basic/distribution/clearance/physiology/evaluation/advanced workflows. Limitations: synthetic observations are explicitly labeled; all compound values remain illustrative. Next: package and scientific checks.

## Phase 7 — Validation and CI

Files: tests/, validation/, .github/workflows/R-CMD-check.yaml. Tests: 150 assertions, zero failures/warnings/skips; 30 examples; 12 configuration compilation and route checks; R CMD check --no-manual, Status OK. Findings: default 100 mg reference mass errors are below 3.1e-11 mg. Limitations: hosted GitHub Actions execution remains unverified; whole-body lacks an independent whole-body deSolve RHS. Next: source release preparation.

## Phase 8 — Documentation and release preparation

Files: README, 19 public function help topics with executable examples, three rendered tutorial vignettes, model cards, equations, source references, renv.lock, GPL license, contribution instructions and citation metadata. Package builds and installs successfully. Maintainer identity uses the original repository commit metadata. Limitations: no clean-machine renv restore, no hosted CI run and no compound-specific published/experimental prediction validation. Version 0.1.0 remains unreleased. Next: review scientific scope, run the committed CI on GitHub, and add observed/reference compound datasets before broader predictive claims.
