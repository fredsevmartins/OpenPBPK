# Verification history

For changes through 0.7.0, see the [changelog](../CHANGELOG.md) and the [pathway checks](extended-kinetics.md#verify-and-replay). The recorded results below apply only to the versions listed.

## Archived verification — 0.2.1

Both PBPK structures compiled on Linux (R 4.5.0). All 285 assertions and 35 examples passed. R CMD check completed with status OK. The observed-data benchmark reproduced the frozen theophylline predictions. Hosted checks are manual. The evidence for this update covers Linux and the scientific limits of the single-study benchmark still apply. [Local verification](../validation/evidence/local-0.2.1.json)

## Previous verification — 0.2.0

Executed locally:

- Source package installation; all 25 documented APIs and their executable help examples.
- Two independent mrgsolve structures, twelve compatible model/workflow identifiers, explicit dosing protocols.
- 244 passing test assertions, zero failures/warnings/skips, thirty original and five extended examples.
- Exposure convergence, independent whole-body and minimal deSolve references, amount/flow accounting, correlated/nested sampling and Sobol methods.
- Published Theoph case: calibration and held-out subjects are disjoint, predictions are frozen and reproducible.
- Source build, R CMD check --no-manual, and HTML/PDF reporting.

GitHub Actions now checks Linux, Windows and macOS, verifies the built distribution and restores the pinned environment in an empty library without a cache. See Actions on the published commit for hosted outcomes. Local restore and hosted logs are recorded separately: a configured job is not a successful execution.

Scientific limits: observed-data assessment is within a single study with apparent fitted parameters, assumed binding/absorption/partitioning, serum-to-plasma approximation and exclusion of nonzero predose subjects. It is not independent external clinical validation. Population correlations and distributions remain user-assumed unless supported by supplied evidence. Sobol inputs are independent; convergence of Monte Carlo indices must be assessed for each study. Cmax remains sampled. No pediatric, disease-specific or regulatory validation is claimed.

Hosted execution of commit e867856 was attempted: run 43814496722. GitHub declined to start every job because of an account-level restriction on hosted runners. No test steps ran, so this is not a scientific or package-test failure, and hosted cross-platform validation remains unverified. The workflow can run after the account restriction is resolved. Local R CMD check and test evidence remain available independently.

The pinned R 4.5.0 environment was restored locally into a separate library: all 106 package versions were verified (matching recommended packages supplied by R are accepted), OpenPBPK was installed there, both native model compilation and the published benchmark were exercised successfully. Many dependencies were rebuilt from CRAN sources; some reused the local renv cache. This is fresh-library evidence on the same Linux machine, not a cache-free hosted clean-machine or cross-platform result.

The complete 244-assertion suite also passed against the installed package and dependencies in the restored library (zero failures, warnings or skips). See validation/evidence/restored-tests-0.2.txt.

GitHub Actions is now manual only. Normal pushes and pull requests do not start hosted jobs. `Rscript validation/local.R` provides a complete local build/install/test/example/package-check path with platform-specific evidence and no dependency on Actions billing. Optional Windows/macOS hosted execution is not a prerequisite for the verified Linux release; those platforms remain unverified. Scientific limitations above are unchanged.

The single-command local path was executed end to end on Linux: source build, separate-library installation, 244 assertions (zero failures/warnings/skips), 35 examples, observed benchmark and R CMD check Status OK. Its source fingerprints, platform and result summary are in validation/evidence/local-verification.json; corresponding scientific/check logs are retained alongside it. No GitHub Actions were invoked.
