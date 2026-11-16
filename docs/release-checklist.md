# Release status — 0.2.0

Executed locally:

- Source package installation; all 25 documented APIs and their executable help examples.
- Two independent mrgsolve structures, twelve compatible model/workflow identifiers, explicit dosing protocols.
- 244 passing test assertions, zero failures/warnings/skips, thirty original and five extended examples.
- Exposure convergence, independent whole-body and minimal deSolve references, amount/flow accounting, correlated/nested sampling and Sobol methods.
- Published Theoph case: calibration and held-out subjects are disjoint, predictions are frozen and reproducible.
- Source build, R CMD check --no-manual, and HTML/PDF reporting.

GitHub Actions now checks Linux, Windows and macOS, verifies the built distribution and restores the pinned environment in an empty library without a cache. See Actions on the published commit for hosted outcomes. Local restore and hosted logs are recorded separately: a configured job is not a successful execution.

Scientific limits: observed-data assessment is within a single study with apparent fitted parameters, assumed binding/absorption/partitioning, serum-to-plasma approximation and exclusion of nonzero predose subjects. It is not independent external clinical validation. Population correlations and distributions remain user-assumed unless supported by supplied evidence. Sobol inputs are independent; convergence of Monte Carlo indices must be assessed for each study. Cmax remains sampled. No pediatric, disease-specific or regulatory validation is claimed.
