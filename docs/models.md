# Model and workflow cards

There are two independent ODE structures and twelve executable named configurations. Workflow names share the whole-body kernel; the named configuration alone does not change parameters.

## minimal_pbpk

Reduced blood/liver/kidney/rest circulation. Load with `openpbpk_load_model("minimal_pbpk")`. Source: `inst/models/minimal_pbpk.cpp`.

Equations, assumptions, units and references: [equation specification](equations.md). Default parameters: `openpbpk_parameters(model)` and retained [physiology tables](../inst/physiology/). Compound values are assumed illustrative. Executable configuration and output: [example PBPK-001](../examples/PBPK-001.R).

Verification: shared flow, mass, positivity, dose-scaling, equilibrium and solver-refinement tests in `tests/testthat/test-science.R`. Both kernels have analytical well-stirred AUC/first-pass benchmarks. The minimal kernel additionally has independent deSolve comparisons. Application-specific API checks are in `test-api.R`. No experimental validation is claimed.

## whole_body

Explicit systemic, portal and pulmonary circulation. Load with `openpbpk_load_model("whole_body")`. Source: `inst/models/whole_pbpk.cpp`.

Equations, assumptions, units and references: [equation specification](equations.md). Default parameters: `openpbpk_parameters(model)` and retained [physiology tables](../inst/physiology/). Compound values are assumed illustrative. Executable configuration and output: [example PBPK-002](../examples/PBPK-002.R).

Verification: shared flow, mass, positivity, dose-scaling, equilibrium and solver-refinement tests in `tests/testthat/test-science.R`. Both kernels have analytical well-stirred AUC/first-pass benchmarks. The minimal kernel additionally has independent deSolve comparisons. Application-specific API checks are in `test-api.R`. No experimental validation is claimed.

## intravenous

Venous bolus and constant-rate infusion. Load with `openpbpk_load_model("intravenous")`. Source: `inst/models/whole_pbpk.cpp`.

Equations, assumptions, units and references: [equation specification](equations.md). Default parameters: `openpbpk_parameters(model)` and retained [physiology tables](../inst/physiology/). Compound values are assumed illustrative. Executable configuration and output: [example PBPK-003](../examples/PBPK-003.R).

Verification: shared flow, mass, positivity, dose-scaling, equilibrium and solver-refinement tests in `tests/testthat/test-science.R`. Both kernels have analytical well-stirred AUC/first-pass benchmarks. The minimal kernel additionally has independent deSolve comparisons. Application-specific API checks are in `test-api.R`. No experimental validation is claimed.

## oral

First-order depot, gut-wall survival and emergent liver first pass. Load with `openpbpk_load_model("oral")`. Source: `inst/models/whole_pbpk.cpp`.

Equations, assumptions, units and references: [equation specification](equations.md). Default parameters: `openpbpk_parameters(model)` and retained [physiology tables](../inst/physiology/). Compound values are assumed illustrative. Executable configuration and output: [example PBPK-004](../examples/PBPK-004.R).

Verification: shared flow, mass, positivity, dose-scaling, equilibrium and solver-refinement tests in `tests/testthat/test-science.R`. Both kernels have analytical well-stirred AUC/first-pass benchmarks. The minimal kernel additionally has independent deSolve comparisons. Application-specific API checks are in `test-api.R`. No experimental validation is claimed.

## hepatic_clearance

Unbound intrinsic hepatic elimination and well-stirred extraction. Load with `openpbpk_load_model("hepatic_clearance")`. Source: `inst/models/whole_pbpk.cpp`.

Equations, assumptions, units and references: [equation specification](equations.md). Default parameters: `openpbpk_parameters(model)` and retained [physiology tables](../inst/physiology/). Compound values are assumed illustrative. Executable configuration and output: [example PBPK-011](../examples/PBPK-011.R).

Verification: shared flow, mass, positivity, dose-scaling, equilibrium and solver-refinement tests in `tests/testthat/test-science.R`. Both kernels have analytical well-stirred AUC/first-pass benchmarks. The minimal kernel additionally has independent deSolve comparisons. Application-specific API checks are in `test-api.R`. No experimental validation is claimed.

## renal_clearance

Simplified perfusion-limited filtration. Load with `openpbpk_load_model("renal_clearance")`. Source: `inst/models/whole_pbpk.cpp`.

Equations, assumptions, units and references: [equation specification](equations.md). Default parameters: `openpbpk_parameters(model)` and retained [physiology tables](../inst/physiology/). Compound values are assumed illustrative. Executable configuration and output: [example PBPK-013](../examples/PBPK-013.R).

Verification: shared flow, mass, positivity, dose-scaling, equilibrium and solver-refinement tests in `tests/testthat/test-science.R`. Both kernels have analytical well-stirred AUC/first-pass benchmarks. The minimal kernel additionally has independent deSolve comparisons. Application-specific API checks are in `test-api.R`. No experimental validation is claimed.

## tissue_distribution

Plasma-referenced tissue partitioning. Load with `openpbpk_load_model("tissue_distribution")`. Source: `inst/models/whole_pbpk.cpp`.

Equations, assumptions, units and references: [equation specification](equations.md). Default parameters: `openpbpk_parameters(model)` and retained [physiology tables](../inst/physiology/). Compound values are assumed illustrative. Executable configuration and output: [example PBPK-006](../examples/PBPK-006.R).

Verification: shared flow, mass, positivity, dose-scaling, equilibrium and solver-refinement tests in `tests/testthat/test-science.R`. Both kernels have analytical well-stirred AUC/first-pass benchmarks. The minimal kernel additionally has independent deSolve comparisons. Application-specific API checks are in `test-api.R`. No experimental validation is claimed.

## repeated_dosing

Explicit scheduled IV/oral doses and accumulation. Load with `openpbpk_load_model("repeated_dosing")`. Source: `inst/models/whole_pbpk.cpp`.

Equations, assumptions, units and references: [equation specification](equations.md). Default parameters: `openpbpk_parameters(model)` and retained [physiology tables](../inst/physiology/). Compound values are assumed illustrative. Executable configuration and output: [example PBPK-005](../examples/PBPK-005.R).

Verification: shared flow, mass, positivity, dose-scaling, equilibrium and solver-refinement tests in `tests/testthat/test-science.R`. Both kernels have analytical well-stirred AUC/first-pass benchmarks. The minimal kernel additionally has independent deSolve comparisons. Application-specific API checks are in `test-api.R`. No experimental validation is claimed.

## population_pbpk

Illustrative independent adult lognormal variability. Load with `openpbpk_load_model("population_pbpk")`. Source: `inst/models/whole_pbpk.cpp`.

Equations, assumptions, units and references: [equation specification](equations.md). Default parameters: `openpbpk_parameters(model)` and retained [physiology tables](../inst/physiology/). Compound values are assumed illustrative. Executable configuration and output: [example PBPK-020](../examples/PBPK-020.R).

Verification: shared flow, mass, positivity, dose-scaling, equilibrium and solver-refinement tests in `tests/testthat/test-science.R`. Both kernels have analytical well-stirred AUC/first-pass benchmarks. The minimal kernel additionally has independent deSolve comparisons. Application-specific API checks are in `test-api.R`. No experimental validation is claimed.

## physiological_scenarios

Explicit adult weight, flow and GFR scaling. Load with `openpbpk_load_model("physiological_scenarios")`. Source: `inst/models/whole_pbpk.cpp`.

Equations, assumptions, units and references: [equation specification](equations.md). Default parameters: `openpbpk_parameters(model)` and retained [physiology tables](../inst/physiology/). Compound values are assumed illustrative. Executable configuration and output: [example PBPK-018](../examples/PBPK-018.R).

Verification: shared flow, mass, positivity, dose-scaling, equilibrium and solver-refinement tests in `tests/testthat/test-science.R`. Both kernels have analytical well-stirred AUC/first-pass benchmarks. The minimal kernel additionally has independent deSolve comparisons. Application-specific API checks are in `test-api.R`. No experimental validation is claimed.

## sensitivity_analysis

Local AUC elasticities and global LHS rank screening. Load with `openpbpk_load_model("sensitivity_analysis")`. Source: `inst/models/whole_pbpk.cpp`.

Equations, assumptions, units and references: [equation specification](equations.md). Default parameters: `openpbpk_parameters(model)` and retained [physiology tables](../inst/physiology/). Compound values are assumed illustrative. Executable configuration and output: [example PBPK-026](../examples/PBPK-026.R).

Verification: shared flow, mass, positivity, dose-scaling, equilibrium and solver-refinement tests in `tests/testthat/test-science.R`. Both kernels have analytical well-stirred AUC/first-pass benchmarks. The minimal kernel additionally has independent deSolve comparisons. Application-specific API checks are in `test-api.R`. No experimental validation is claimed.

## prediction_evaluation

Prediction versus user-provided observations. Load with `openpbpk_load_model("prediction_evaluation")`. Source: `inst/models/whole_pbpk.cpp`.

Equations, assumptions, units and references: [equation specification](equations.md). Default parameters: `openpbpk_parameters(model)` and retained [physiology tables](../inst/physiology/). Compound values are assumed illustrative. Executable configuration and output: [example PBPK-025](../examples/PBPK-025.R).

Verification: shared flow, mass, positivity, dose-scaling, equilibrium and solver-refinement tests in `tests/testthat/test-science.R`. Both kernels have analytical well-stirred AUC/first-pass benchmarks. The minimal kernel additionally has independent deSolve comparisons. Application-specific API checks are in `test-api.R`. No experimental validation is claimed.
