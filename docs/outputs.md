# OpenPBPK output reference

[README](../README.md) · [Installation](installation.md) · [Workflows](workflows.md) · [R API](api.md)

## Files by command

| File | Theophylline | Illustrative and replay | Compare |
| --- | --- | --- | --- |
| `profile.png` | Observed and predicted profiles by participant | Simulated plasma profile over the full run | |
| `profiles.csv` | Subject, split, time, observations, predictions and residuals | Time and simulated plasma concentration over the full run | |
| `metrics.csv` | One row per benchmark split | One row for the selected exposure window | One row per scenario for the shared window |
| `checks.csv` | | Numerical accounting checks | |
| `scenario.json` | | Simulation inputs and provenance for replay | |
| `notes.txt` | Source, exclusions and assumptions | Regimen, provenance and numerical notes | Shared window and endpoint convention |

**Read a simulation in this order.** Review `checks.csv`, confirm the regimen
in `notes.txt`, then inspect the profile and windowed metrics. Open
`scenario.json` to recover the inputs behind the run.

## Exposure metrics

| Column | Unit | Interpretation |
| --- | --- | --- |
| `window_start_h`, `window_end_h` | h | Bounds of the exposure window, relative to simulation start |
| `AUC`, `AUC_ode` | mg·h/L | The CLI reports the ODE-integrated area. It subtracts the cumulative AUC at the start from the cumulative AUC at the end. |
| `Cmax` | mg/L | Highest sampled concentration within the window under the endpoint convention below |
| `Tmax` | h | Time of the sampled maximum, measured from simulation start |
| `peak_side` | — | `pre` or `post` when the central plasma peak is reported at an IV bolus. `as sampled` elsewhere. |
| `AUC_nca` | mg·h/L | Sampled linear trapezoidal AUC when PKNCA is available |
| `relative_discrepancy` | fraction | Absolute difference between trapezoidal and ODE AUC relative to ODE AUC, with a floor for values near zero |
| `nca_converged` | logical | Whether the discrepancy is within the configured tolerance, 0.01 by default |

A finer output grid can change the sampled peaks and improve the trapezoidal
estimate. If `nca_converged` is false and you need sampled AUC, reduce
`--delta-h` and rerun with the same regimen and window. A missing NCA
diagnostic usually means PKNCA is unavailable. Review the integrated AUC
and sampled peaks in the main columns.

The CLI exports `C_plasma`. This represents mixed plasma for
`minimal_pbpk` and venous plasma for `whole_body`. Keep that distinction
in mind when comparing different model structures.

### IV bolus boundaries

Use an explicit window for a dosing interval. In a regimen with IV boluses
at 0, 8 and 16 h, the window from 8 to 16 h includes exposure after the 8 h
dose and ends immediately before the 16 h dose.

| IV bolus location | Plasma value used |
| --- | --- |
| At the start of the window | Post-dose |
| Inside the window | Pre-dose to close the preceding trapezoidal segment and post-dose to open the next segment. The peak search can include the post-dose value. |
| At the end of the window | Pre-dose |

The integrated AUC is continuous across a bolus. The full profile CSV
reports the post-dose value at an exact administration time. For
observation-time comparisons that need the pre-dose value at such a time,
supply `dose_side = "pre"` to `openpbpk_evaluate()`. An exposure window
describes that interval. A steady-state interpretation requires separate
evidence. [Observation-time API](api.md)

## Numerical checks

| Check | Unit | What the error represents |
| --- | --- | --- |
| `mass_balance_mg` | mg | Largest difference between accounted amount and cumulative amount administered |
| `nonnegative_amount_mg` | mg | Magnitude of the most negative tracked amount, or zero when amounts are nonnegative |
| `flow_balance_L_h` | L/h | Absolute difference between the sum of systemic flows and cardiac output |

The `passed` column reflects the package's numerical tolerances. Passing
shows that the model accounts for mass and flow and keeps amounts
nonnegative within tolerance. Evidence about how well predictions match
observations is assessed separately in the benchmark.

## Optional states in R

Inspect `result$data` for these columns. The CLI plasma export contains only a subset of the R result. Interpret optional states only for enabled pathways.

| Columns | Units | Meaning |
| --- | --- | --- |
| `DEPOT`, `DISS` | mg | With gastric dissolution, solid and dissolved parent in the stomach |
| `GI1`, `GI2`, `GI3` | mg | Luminal amounts in the three serial segments, separate from perfused gut tissue |
| `ELIM_H`, `ELIM_R`, `LOSS` | mg | Cumulative hepatic removal, renal removal and other losses of parent |
| `MET`, `MET_OUT` | mg of product | Retained and cumulatively cleared product mass |
| `C_metabolite` | mg/L | Circulating product concentration |
| `AUC_METABOLITE` | mg·h/L | Cumulative product exposure integrated by the solver |

For products 2 and 3 append the digit to each product column, for example `MET_OUT2` and `AUC_METABOLITE3`. Use [windowed metrics and product checks](extended-kinetics.md) to compare exposures. Adding product masses to the parent balance would count hepatic removal twice.

## Benchmark fit metrics

`RMSE_mg_L` measures typical error magnitude with greater weight on large
residuals. `bias_mg_L` is mean observed minus predicted concentration.
`AAFE` summarizes the magnitude of fold errors among positive
observation–prediction pairs. Interpret the calibration and held-out rows
separately, using their sample counts. The held-out subjects come from the
same study as the calibration subjects.
[Theophylline provenance and assumptions](../inst/benchmarks/theophylline/README.md)

## scenario.json

Schema 1 covers runs without optional kinetics. Schema 2 also requires the `kinetics` list and its source. OpenPBPK 0.7.0 reads both.

The versioned JSON records the effective model, compound, physiology and
parameter provenance. It also records the dosing and sampling configuration,
solver tolerances, units and versions of R, OpenPBPK and mrgsolve. An optional
`window_h` is used when replaying the scenario through the CLI. For custom
inputs, use the R setters and write a fresh scenario from the result. Retain
the original JSON and CSVs to make the run traceable.
[Replay instructions](workflows.md#replay-a-scenario)
