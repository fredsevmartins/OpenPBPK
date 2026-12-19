# OpenPBPK workflow guide

[README](../README.md) · [Installation](installation.md) · [Output reference](outputs.md) · [R API](api.md)

Use the CLI to generate files you can inspect and share. Use the R API when
you need to incorporate a run into an analysis script or notebook.

For a complete R example with gastric dissolution, three circulating products and JSON replay, follow [Simulate parallel hepatic metabolites](extended-kinetics.md).

![Workflow map. Theophylline leads to a comparison of observed and predicted concentrations. An illustrative simulation produces checks and a JSON file that can be replayed or compared with a second JSON over a shared window.](figures/workflow-map.png)

**Choose a starting point.** Run theophylline to see a comparison with
published observations. Run the illustrative example to change a regimen
and inspect exposure. After saving that scenario, replay it to reproduce the
run or compare it with another scenario over the same time window.

[Theophylline](#reproduce-the-theophylline-benchmark) · [Simulate](#simulate-an-illustrative-regimen) · [Replay](#replay-a-scenario) · [Compare](#compare-exposure-in-a-shared-window) · [Use R](#run-the-same-analysis-in-r)

Run the commands below from the repository root after [installation](installation.md).
Use a new `--out` directory for each command.

## Reproduce the theophylline benchmark

**Use this when** you want to see how predictions compare with published oral
dosing data. The command uses bundled observations and the frozen fit.

```sh
Rscript inst/scripts/mvp.R theophylline --out=results/theophylline
```

1. Open `profile.png` and inspect observed serum concentrations alongside
   predicted plasma concentrations for each participant.
2. Open `metrics.csv` and read the calibration and held-out rows separately.
   The held-out row covers three participants and 33 observations within the
   same study. Its reference RMSE is about 1.69 mg/L and its AAFE about 1.33.
3. Read `notes.txt` for exclusions and modeling assumptions, including the
   approximation of observed serum concentrations as plasma concentrations.
   [Study design and assumptions](../inst/benchmarks/theophylline/README.md)

![Theophylline plot. Observations and predicted curves appear in separate panels for each participant. Colors distinguish calibration from held-out predictions.](../reports/theophylline-benchmark.png)

## Simulate an illustrative regimen

**Use this when** you want to vary dose, timing, route or model. This example
uses the whole-body model, the built-in **Illustrative compound** (300 g/mol),
and three 100 mg oral administrations at 0, 8 and 16 h. Exposure is reported
for 8–16 h within a 24 h simulation. To change the compound, body weight or
virtual population inputs, use the R examples in the [input guide](inputs.md).

```sh
Rscript inst/scripts/mvp.R illustrative --out=results/oral-100 \
  --model=whole_body --route=oral --dose-mg=100 --n=3 --interval-h=8 --end-h=24 \
  --window-start-h=8 --window-end-h=16
```

1. Inspect `checks.csv`. All three rows should pass. These are checks of
   numerical accounting within the model.
2. Open `profile.png` or `profiles.csv` for the full 24 h profile. Open
   `metrics.csv` for integrated AUC and sampled peaks over 8–16 h.
3. Keep `scenario.json` with the exports. It records the model inputs,
   dosing protocol, solver settings, provenance and software versions.

Use `minimal_pbpk` for the reduced circulation. Select `--route=iv` for an
IV bolus and add `--infusion-h` for an IV infusion. The help command lists
the supported options and units.

```sh
Rscript inst/scripts/mvp.R --help
```

## Replay a scenario

**Use this when** you receive a scenario file or want to repeat your own
analysis. The reader compiles the model in the current R session and warns
when the recorded versions differ from the active environment.

```sh
Rscript inst/scripts/mvp.R replay \
  --scenario=results/oral-100/scenario.json --out=results/replayed
```

Compare the replayed `profiles.csv`, `metrics.csv` and `checks.csv` with the
originals. Share the JSON and version information when passing the scenario
to someone else. [Scenario file reference](outputs.md#scenariojson)

## Compare exposure in a shared window

**Use this when** you want one exposure summary per scenario over the same
time interval. Create a second illustrative run that changes the oral dose
to 150 mg and keeps the timing and model fixed. Then compare both runs over
8–16 h.

```sh
Rscript inst/scripts/mvp.R illustrative --out=results/oral-150 \
  --model=whole_body --route=oral --dose-mg=150 --n=3 --interval-h=8 --end-h=24

Rscript inst/scripts/mvp.R compare \
  --reference=results/oral-100/scenario.json \
  --candidate=results/oral-150/scenario.json \
  --window-start-h=8 --window-end-h=16 --out=results/comparison
```

Both simulations must cover the requested interval. The comparison writes
`metrics.csv` and `notes.txt`. Check that both rows have the same window
bounds and compartment before interpreting the metrics.

| Scenario | AUC over 8–16 h (mg·h/L) | Sampled Cmax (mg/L) | Sampled Tmax (h from simulation start) |
| --- | ---: | ---: | ---: |
| 100 mg per dose | 12.31 | 1.83 | 9.30 |
| 150 mg per dose | 18.46 | 2.75 | 9.30 |

![Actual simulated 24-hour profiles for the 100 and 150 mg oral scenarios. Shading marks the 8 to 16 hour comparison window and dots mark the sampled peaks at 9.3 hours.](figures/exposure-window.png)

The table and figure show the illustrative results from this recipe. The
higher-dose scenario gives about 1.5 times the integrated AUC over this
window. For IV bolus comparisons, [check the endpoint rules](outputs.md#iv-bolus-boundaries)
before interpreting the peak or comparing with a pre-dose observation.

## Run the same analysis in R

```r
library(OpenPBPK)

model <- openpbpk_load_model("whole_body")
reference <- openpbpk_run(
  model, openpbpk_protocol(dose = 100, route = "oral", n = 3, interval = 8),
  end = 24
)
candidate <- openpbpk_run(
  model, openpbpk_protocol(dose = 150, route = "oral", n = 3, interval = 8),
  end = 24
)
window <- c(8, 16)

stopifnot(all(openpbpk_validate(reference)$passed),
          all(openpbpk_validate(candidate)$passed))
openpbpk_compare_metrics(list(reference = reference, candidate = candidate), window)

file <- tempfile(fileext = ".json")
openpbpk_write_scenario(reference, file, window)
replayed <- openpbpk_read_scenario(file)
openpbpk_metrics(replayed, window = replayed$exposure_window)
```

For a document with model assumptions, plots and accounting checks, run
`openpbpk_report(reference, file = "results/oral-report.Rmd", format = "html")`
with rmarkdown and Pandoc installed. [R API and return values](api.md)

[Sources and instructions for regenerating the workflow figures](figures/README.md)
