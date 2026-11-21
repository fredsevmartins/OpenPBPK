# API and return contracts

[README](../README.md) · [Workflows](workflows.md) · [Output reference](outputs.md) · [Configure inputs](inputs.md)

- `openpbpk_list_models()`: data frame of 12 configurations and their structures.
- `openpbpk_physiology()`: sourced adult physiology list, units and source table documented separately.
- `openpbpk_compound()`: illustrative compound list with provenance.
- `openpbpk_load_model(name)`: `openpbpk_model` list with compiled mrgmod, physiology and compound.
- `openpbpk_parameters(model)`: named numeric list of effective ODE parameters; V in L, Q and CL in L/h, ka in 1/h, other parameters dimensionless.
- `openpbpk_set_compound(model, ..., provenance)`: copied model with checked named parameter changes.
- `openpbpk_set_physiology(model, body_weight, flow_scale, gfr_scale)`: copied model with explicit adult scenario scaling.
- `openpbpk_simulate(model, dose, route, end, delta, interval, n, infusion, rtol, atol)`: `openpbpk_result` with data, input model, dosing, solver, units and software versions. Infusion is duration in h; n is total administrations. Output duplicate times retain post-event state. The result records administration times in `dosing_times`. Output includes each administration and in-range infusion end. Peaks depend on output resolution.
- `openpbpk_simulate_iv`, `openpbpk_simulate_oral`, `openpbpk_multiple_doses`: dosing convenience wrappers.
- `openpbpk_population`: population list with profiles and individual parameter draws; restores caller RNG.
- `openpbpk_sensitivity`: data frame of AUC elasticities or LHS Spearman screening, with design attached for global runs. Sobol analysis returns first-order and total-order indices for independent parameter bounds. Bounds are multiplicative and must stay within parameter domains.
- `openpbpk_compare`: long data frame of named plasma prediction scenarios.
- `openpbpk_evaluate`: compares observation times (h) and concentrations (mg/L) to mrgsolve predictions within the simulated interval. Missing output times trigger one simulation with the recorded regimen and tolerances. Supply a per-row `dose_side` of `pre` for a trough sampled immediately before an IV bolus at the same recorded time. The default is `post`. Residuals and bias use observed minus predicted.
- `openpbpk_metrics(result, window=c(start, end))`: ODE-integrated AUC, sampled Cmax and Tmax, and optional PKNCA diagnostics over a window in hours. Explicit windows use post-dose plasma at a starting IV bolus and pre-dose plasma at an ending IV bolus. Missing grid endpoints are evaluated by rerunning the simulation. Omitting the window uses the original full-grid calculation.
- `openpbpk_compare_metrics(results, window, ...)`: data frame with one row per named simulation over the same window, using the same compartment and metric options.
- `openpbpk_write_scenario(result, file, window)`: writes the effective simulation inputs, provenance, units and versions as schema v1 JSON.
- `openpbpk_read_scenario(file)`: recompiles and reruns the recorded scenario. The optional window is returned in `result$exposure_window`. The function warns about software version differences.
- `openpbpk_plot`: ggplot2 object; select profile, exposure, residual, distribution; supports result, population, evaluation, sensitivity, comparison. Log scales omit nonpositive simulated values.
- `openpbpk_validate`: numerical accounting checks and errors; not an experimental validation certification.
- `openpbpk_report`: writes an Rmd and companion RDS; source is portable with installed OpenPBPK. Optional HTML/PDF rendering uses rmarkdown/Pandoc/LaTeX. Returns generated path invisibly for source, rendered path otherwise.

## Version 0.2 additions and changed semantics

See [0.2 reference](improvements-0.2.md) for protocol/run, structure listing, provenance, nested uncertainty, published benchmark, Sobol method, parameter-specific variability, correlation matrices, times/dense output, ODE AUC and NCA diagnostics. These supersede the 0.1 descriptions of sampled AUC and independent-only variability above. All new public functions have installed help and executable examples.
