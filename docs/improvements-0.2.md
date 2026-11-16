# OpenPBPK 0.2.0 improvements

## Exposure accuracy and units

Every concentration now has an auxiliary ODE exposure integral in mrgsolve: dAUC/dt = concentration. AUC states have units mg*h/L and are explicitly excluded from the drug-mass ledger. `openpbpk_metrics()` defaults to this integral. Optional PKNCA finite-window linear NCA supplies AUC_nca, relative_discrepancy and nca_converged; `warn=TRUE` requests a convergence warning. Cmax/Tmax remain maxima over sampled output, clearly labeled. Use `times` to add exact sampling times; `dense=TRUE` adds logarithmically spaced times near doses, predose values and infusion ends.

A reproducible 100 mg whole-body IV example over 48 h gives an ODE AUC of about 28.69926 mg*h/L regardless of whether regular output delta is 0.1 or 0.001 h. Coarse sampled NCA without dense output gives 29.52982, a 2.894% discrepancy. With dense output the discrepancy is greatly reduced. Numerical values and tolerances are exercised in test-improvements.R. Integrator convergence and output-grid quadrature are separate checks.

Metrics and evaluation reject amount/exposure/identifier columns. Results include per-variable quantities and units. Minimal-model tissue parameters such as K_brain are rejected by setters, sensitivity and population APIs, instead of silently returning a meaningless zero effect.

## Traceable values

`openpbpk_provenance()` returns value, unit, evidence classification, source, uncertainty CV and active/inactive applicability per compound parameter. Changing CLint no longer relabels unrelated fu or Kp values. Evidence classifications are assertions supplied by the caller, not source authentication. Metadata are included in scientific reports. Physiology metadata distinguish source values, transformed scenarios and assumed arterial allocation. Uncertainty CV is optional evidence and is not automatically a population distribution.

## Population variability and uncertainty

`openpbpk_population(..., variability=c(...), correlation=...)` accepts parameter-specific CVs and a positive definite Gaussian-copula correlation matrix. Correlations refer to latent normal draws, not necessarily Pearson correlations after truncation. Weight is explicitly truncated to 40-200 kg and fractional parameters to (0,1). Reference means precede truncation, which can shift realized moments. Sources and assumptions remain explicit; no empirical demographic correlations are supplied by default.

`openpbpk_uncertainty()` separates outer compound uncertainty draws from inner individual variability. Its data retain both indices and parameters so users can analyze the two levels without pooling them accidentally. Plots display population medians across outer draws. Both APIs restore the caller RNG state and record seeds.

## Global sensitivity

The existing global method remains LHS Spearman screening. `method="sobol"` now delegates the pick-freeze design, first/total estimators and optional bootstrap to sensitivity::sobolSalt. Inputs have independent uniform bounds, recorded in the result. Correlated-population draws must not be interpreted as the same design. Estimates and intervals are not clipped to [0,1]; Monte Carlo noise, confidence intervals and sample-size convergence must be assessed. Examples use modest sizes for execution, not final precision.

## Scientific and numerical reference cases

The whole-body kernel now has an independently assembled directed transport network in deSolve, testing all amount states and venous plasma exposure for IV/oral input with nonunit BP, presystemic loss and renal removal. The reference is implemented as network edges rather than copied C++ derivative expressions.

A published observed case is available through `openpbpk_benchmark()`: datasets::Theoph, with source documentation, dose conversion, fixed calibration/held-out split, fitted parameter evidence, predictions and evaluation metrics. See the benchmark README for assumptions, nonzero predose exclusions and limits. Held-out within-study performance is not external clinical validation.

## API and release workflow

`openpbpk_list_structures()` exposes two ODE structures. `openpbpk_list_models()` keeps backward-compatible aliases but explicitly labels workflow aliases. `openpbpk_protocol()` describes dosing independently; `openpbpk_run()` applies it to either structure. Five extended examples accompany the original thirty.

CI now checks Linux, Windows and macOS, verifies a built source distribution, runs all extended workflows, and restores the pinned R 4.5.0 environment into a fresh library without a cache on a separate GitHub runner. Platform/restore outcomes must be checked on the published commit; configuration alone is not evidence of a passing job.
