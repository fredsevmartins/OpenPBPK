# API and return contracts

- `openpbpk_list_models()`: data frame of 12 configurations and their structures.
- `openpbpk_physiology()`: sourced adult physiology list, units and source table documented separately.
- `openpbpk_compound()`: illustrative compound list with provenance.
- `openpbpk_load_model(name)`: `openpbpk_model` list with compiled mrgmod, physiology and compound.
- `openpbpk_parameters(model)`: named numeric list of effective ODE parameters; V in L, Q and CL in L/h, ka in 1/h, other parameters dimensionless.
- `openpbpk_set_compound(model, ..., provenance)`: copied model with checked named parameter changes.
- `openpbpk_set_physiology(model, body_weight, flow_scale, gfr_scale)`: copied model with explicit adult scenario scaling.
- `openpbpk_simulate(model, dose, route, end, delta, interval, n, infusion, rtol, atol)`: `openpbpk_result` with data, input model, dosing, solver, units and software versions. Infusion is duration in h; n is total administrations. Output duplicate times retain post-event state. Concentrations are instantaneous sampled outputs; choose fine delta for peaks/exposure.
- `openpbpk_simulate_iv`, `openpbpk_simulate_oral`, `openpbpk_multiple_doses`: dosing convenience wrappers.
- `openpbpk_population`: population list with profiles and individual parameter draws; restores caller RNG.
- `openpbpk_sensitivity`: data frame of AUC elasticities or LHS Spearman screening, with design attached for global runs. Bounds are multiplicative and must stay within parameter domains. No Sobol claim.
- `openpbpk_compare`: long data frame of named plasma prediction scenarios.
- `openpbpk_evaluate`: interpolated comparisons, residuals, RMSE and bias; observed input time in h and concentration in mg/L, no extrapolation. This function cannot authenticate observations.
- `openpbpk_metrics`: PKNCA finite-window linear AUC, sampled Cmax and Tmax, not AUC extrapolated to infinity.
- `openpbpk_plot`: ggplot2 object; select profile, exposure, residual, distribution; supports result, population, evaluation, sensitivity, comparison. Log scales omit nonpositive simulated values.
- `openpbpk_validate`: numerical accounting checks and errors; not an experimental validation certification.
- `openpbpk_report`: writes an Rmd and companion RDS; source is portable with installed OpenPBPK. Optional HTML/PDF rendering uses rmarkdown/Pandoc/LaTeX. Returns generated path invisibly for source, rendered path otherwise.

## Version 0.2 additions and changed semantics

See [0.2 reference](improvements-0.2.md) for protocol/run, structure listing, provenance, nested uncertainty, published benchmark, Sobol method, parameter-specific variability, correlation matrices, times/dense output, ODE AUC and NCA diagnostics. These supersede the 0.1 descriptions of sampled AUC and independent-only variability above. All new public functions have installed help and executable examples.
