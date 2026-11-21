# OpenPBPK worked examples

Run each script from the repository root after installing OpenPBPK. The
numbered examples start with the package's **illustrative compound**
(`molecular_weight = 300` g/mol). Parameter changes are shown in the scripts.
PBPK-025 uses synthetic observations. The separate published benchmark is
the **theophylline** case and uses bundled observations and a frozen fitted
parameter set.

| Task | Run in R | Inputs to change |
| --- | --- | --- |
| Try oral dosing with another compound input set | `source("examples/PBPK-004.R")` | `molecular_weight`, `fu`, `BP`, `CLint`, `K_liver`, `ka`, `fa`, `fg` |
| Explore single-adult body weight | `source("examples/PBPK-018.R")` | `weight_kg`, `dose_mg` |
| Configure a virtual adult population | `source("examples/PBPK-020.R")` | Baseline weight, `n`, `seed`, named `variability` CVs and regimen |
| Add correlation or separate parameter uncertainty | `source("examples/correlated-uncertainty.R")` | CVs, correlation and sample sizes |
| Reproduce the theophylline benchmark | `source("examples/published-theophylline.R")` | Frozen fit with study-specific doses and weights |

The [input guide](../docs/inputs.md) explains units, which parameters affect
simulation, and how oral absorption relates to permeability. The
[companion guides](../docs/examples/) describe the numbered examples.
