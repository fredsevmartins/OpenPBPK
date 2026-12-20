# OpenPBPK

Physiologically based pharmacokinetic (PBPK) simulation in R for exploratory research and teaching. Run an adult dosing scenario, review exposure and numerical checks, and share the inputs needed to reproduce the analysis.

[Install OpenPBPK](docs/installation.md) · [Follow a workflow](docs/workflows.md) · [Read the outputs](docs/outputs.md) · [R API](docs/api.md)

![OpenPBPK workflow. Define the compound, physiology, and dose, then simulate with mrgsolve. Verify and export profiles, metrics, and scenario.json for replay or exposure comparison.](docs/figures/openpbpk-workflow.png)

## What changed in 0.7.0

Both adult models can now track **up to three metabolites formed in parallel** from hepatic elimination of the parent compound. Each product has its own molar yield, molar mass ratio, volume, clearance, concentration curve and integrated AUC. Existing single-product inputs still work.

[Run the three-metabolite example](docs/extended-kinetics.md) · [See changes from 0.3.0 through 0.7.0](CHANGELOG.md)

| Research question | R functions | Guide |
| --- | --- | --- |
| How do four partition methods affect tissue Kp and equilibrium Vss? | `openpbpk_predict_kp()`, `openpbpk_vss()` | [Partition and IVIVE example](#exploratory-kp-equilibrium-vss-and-ivive) |
| How do I scale in vitro activity to unbound hepatic CLint? | `openpbpk_ivive()` | [Assumptions and sources](inst/physiology/README.md) |
| How do I change individual organs while conserving flow and volume? | `openpbpk_set_organs()` | [Adult organ scenarios](#adult-organ-scenarios) |
| How do I add saturable metabolism, tubular handling, transit or dissolution? | `openpbpk_set_kinetics()` | [Pathway inputs and units](docs/extended-kinetics.md#choose-the-pathways) |

### Using OpenPBPK in ChatGPT

OpenPBPK-GPT is a separate MCP application that runs this R package. It provides an interactive editor, plots, paired comparisons and downloads. Access to the plugin is managed separately. Use synthetic data and omit identifying or confidential information.

In a chat with the plugin connected, try “Simulate one oral 100 mg dose of a fictional compound using illustrative whole-body defaults. Show plasma exposure over 24 hours. Compare with 50 mg while keeping all other settings fixed.” Use the downloaded `scenario.json` for [replay in R](docs/workflows.md#replay-a-scenario). The app uses `request.json` to repeat the full application request.

## Quick start

From a checkout with R and a [working C++ toolchain](docs/installation.md#requirements), install OpenPBPK and run the included observed-data benchmark.

```sh
Rscript -e 'install.packages(c("mrgsolve", "ggplot2", "jsonlite"), repos = "https://cloud.r-project.org")'
R CMD INSTALL .
Rscript inst/scripts/mvp.R theophylline --out=results/theophylline
```

Open `results/theophylline/profile.png` to see observed and predicted concentrations by participant, then read `metrics.csv` and `notes.txt` for the fit summaries and study limits. Use a new output directory for each run.

## Find your workflow

| I want to… | Start here | What I get |
| --- | --- | --- |
| Work through a published case | [Theophylline benchmark](docs/workflows.md#reproduce-the-theophylline-benchmark) | Observed and predicted profiles by participant, with calibration and held-out metrics |
| Explore dose, timing or route | [Simulate an illustrative regimen](docs/workflows.md#simulate-an-illustrative-regimen) | A concentration plot, exposure metrics, numerical checks and a portable JSON scenario |
| Change compound or population inputs | [Configure inputs](docs/inputs.md) | Editable examples for molecular weight, absorption, body weight and adult variability |
| Reproduce a run from a file | [Replay a scenario](docs/workflows.md#replay-a-scenario) | Fresh results from the recorded inputs |
| Compare two dosing scenarios | [Compare exposure in a shared window](docs/workflows.md#compare-exposure-in-a-shared-window) | AUC, sampled peaks and AUC diagnostics on the same time interval |
| Use OpenPBPK inside an R analysis | [Run the same analysis in R](docs/workflows.md#run-the-same-analysis-in-r) | Simulation objects for custom analyses, plots and reports |

## Scientific scope

| Model | Circulation | Plasma output |
| --- | --- | --- |
| `minimal_pbpk` | Mixed blood, liver, kidney and remaining tissue | Mixed plasma |
| `whole_body` | Arterial, venous, portal and pulmonary circulation with multiple tissue compartments | Venous plasma |

Both models use mrgsolve and support oral dosing, IV bolus, constant-rate IV infusion and repeated dosing. Time is in h, amount in mg, volume in L and concentration in mg/L. Kp is the tissue-to-plasma partition ratio, and BP is the blood-to-plasma concentration ratio. The adult physiology tables come from httk 2.7.4. The tutorial compound, arterial blood allocation, population variability and adult scaling scenarios use illustrative assumptions. Theophylline performance is assessed on held-out participants within one study. Clinical dosing, pediatric and disease-specific use, and regulatory qualification are outside the supported scope.

[Model cards](docs/models.md) · [Equations](docs/equations.md) · [Physiology sources](inst/physiology/README.md) · [Theophylline study and assumptions](inst/benchmarks/theophylline/README.md)

## Learn and verify

- [Beginner](vignettes/beginner.Rmd), [intermediate](vignettes/intermediate.Rmd) and [advanced](vignettes/advanced.Rmd) vignettes cover the package from basic simulation to sensitivity and population analysis.
- [Worked examples](examples/README.md) and [companion guides](docs/examples/) illustrate the individual analysis steps.
- [Local verification](docs/installation.md#verify-a-development-checkout) builds the package, runs the scientific tests and 35 examples, reproduces the benchmark, and runs `R CMD check --no-manual`. [Verification evidence](validation/README.md)

## License and reuse

Starting with development version 0.7.0.9000, the [OpenPBPK Proprietary Non-Commercial Research and Education License](LICENSE) permits study, noncommercial teaching and independent noncommercial research with the unmodified software. Commercial use, sale, modification, redistribution and third-party hosting of covered material require written permission under these terms. Existing GPL rights and third-party licenses remain intact. See the [reuse guide](docs/licensing.md) for the version boundary and exceptions.

## R examples

### Exploratory Kp, equilibrium Vss and IVIVE

See [sources and assumptions](inst/physiology/README.md). Example with illustrative inputs only.

~~~r
library(OpenPBPK)
m <- openpbpk_load_model("whole_body")
p <- openpbpk_predict_kp(m, "base", logP=2, pKa=8)
print(p$kp)
print(p$Vss_L)
s <- openpbpk_ivive(m, "microsomes", activity=10, scale=40, fu_inc=0.5)
k <- setNames(as.list(p$kp$rodgers), paste0("K_",p$kp$tissue))
m <- do.call(openpbpk_set_compound, c(list(model=m, CLint=s$CLint_L_h,
    classification="estimated", provenance="Illustrative Rodgers-Rowland and microsomes"), k))
openpbpk_vss(m)
~~~

### Adult organ scenarios

Apply weight and global flow scaling first, then set absolute effective volumes (L) and systemic flows (L/h). Example with illustrative assumptions only.

~~~r
library(OpenPBPK)
m <- openpbpk_load_model("whole_body")
m <- openpbpk_set_organs(m, volumes_L=c(liver=1.9, kidney=0.32),
   flows_L_h=c(hepatic_artery=20, gut=68), source="Exploratory hypothesis")
openpbpk_parameters(m)
~~~

Rest absorbs the difference to preserve total effective tissue volume and cardiac output. Blood volume and GFR are independent. Whole-body hepatic inflow combines arterial and gut flow. Pulmonary flow equals cardiac output. In minimal_pbpk only liver and kidney are editable and liver flow is total. The model preserves relative shares within pooled compartments. See help(openpbpk_set_organs). These scenarios are not clinically validated.
