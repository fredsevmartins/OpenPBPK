# Install and verify OpenPBPK

[README](../README.md) · [Workflows](workflows.md) · [Output reference](outputs.md) · [R API](api.md)

## Requirements

Use R 4.1 or later with a C++ toolchain that R can invoke. OpenPBPK compiles the mrgsolve model code on first use in an R session.

| Platform | Toolchain |
| --- | --- |
| Linux | R development headers, C++ compiler and build utilities. On Debian or Ubuntu, the relevant packages include `r-base-dev`, `build-essential` and `gfortran`. |
| Windows | Rtools for your installed version of R. |
| macOS | Command-line developer tools. When installing dependencies from source, use the Fortran toolchain compatible with your R build. |

## Install from a checkout

Run these commands in the repository root. Use the same R installation to install the package and run the CLI.

```sh
Rscript -e 'install.packages(c("mrgsolve", "ggplot2", "jsonlite"), repos = "https://cloud.r-project.org")'
R CMD INSTALL .
```

Then verify that R can load the package, compile the minimal model and run its numerical checks.

```sh
Rscript -e 'library(OpenPBPK); x <- openpbpk_simulate(openpbpk_load_model("minimal_pbpk"), route = "iv", end = 2); checks <- openpbpk_validate(x); print(checks); stopifnot(all(checks$passed))'
```

The command prints three passing checks for mass balance, nonnegative amounts and flow balance. Continue with the [workflow guide](workflows.md).

## Optional capabilities

| Feature | Dependency |
| --- | --- |
| Compare sampled trapezoidal AUC with integrated AUC | `PKNCA` |
| HTML reports | `rmarkdown` and Pandoc |
| PDF reports | `rmarkdown`, Pandoc and a LaTeX distribution |
| Latin hypercube screening and Sobol sensitivity | `lhs` and `sensitivity`, respectively |
| Independent numerical reference and test suite | `deSolve` and `testthat` |

## Verify a development checkout

Install the optional R packages used by the verification runner, then run it from the checkout. Pandoc supports vignette rendering during the package build.

```sh
Rscript -e 'install.packages(c("testthat", "deSolve", "PKNCA", "lhs", "sensitivity", "rmarkdown", "knitr"), repos = "https://cloud.r-project.org")'
Rscript validation/local.R
```

The runner builds a source archive, installs it into a separate library, runs tests and examples, verifies the reference case and performs the package check. Find its logs, archive and summary under `validation/local-results/`. The repository also provides a pinned dependency record and a manual CI workflow. [Dependency history](dependencies.md) · [Verification evidence](../validation/README.md)

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| R cannot find OpenPBPK after installation | Check `Rscript -e 'print(.libPaths()); print(R.home())'` and confirm it uses the R installation and library where you ran `R CMD INSTALL .`. |
| Model compilation fails | Check the compiler printed in the error. Confirm your R toolchain is installed and run the minimal model check again. |
| The CLI refuses the output path | Pass a new directory with `--out`. Each run keeps earlier results intact. |
| The AUC comparison is blank | Check whether `PKNCA` is available in the same R library. The ODE-integrated AUC remains available. |
| HTML or PDF rendering fails | Check Pandoc with `rmarkdown::pandoc_available()`. For PDF, also check the LaTeX installation. |
