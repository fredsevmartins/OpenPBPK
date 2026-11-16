# Dependency verification

Actual installed versions and licenses are retained in `validation/evidence/dependencies.csv`; the transitive environment is pinned in `renv.lock` (R 4.5.0). Package installation, model compilation, package examples, vignettes and numerical tests have been executed, not inferred from declarations.

The execution engine is **mrgsolve 2.0.1** (GPL >=2, requires R >=4.1, C++ compiler, Rcpp, RcppArmadillo and Boost/BH). Its namespace APIs used here are mread, param, update, ev and mrgsim_df. In particular, the explicit exported update and mrgsim_df avoid dependence on attaching mrgsolve to the user search path. Linux needs g++/make, Windows Rtools, macOS command-line developer tools.

The independent minimal reference uses deSolve 1.40; exposure uses PKNCA 0.12.1 with `pk.calc.auc(..., options=list(auc.method="linear"))` and `pk.calc.cmax(conc)`. PKNCA is optional and licensed AGPL-3. lhs provides Latin hypercube design, stats provides random sampling/correlation/interpolation, ggplot2 provides figures, jsonlite provides report metadata, rmarkdown/knitr provide reports, testthat provides tests, and renv records dependencies. dplyr/tidyr are available; mrgsolve itself uses dplyr. No custom ODE integrator or NCA integration engine replaces these packages.

The source archive for optional reference package httk 2.7.4 was inspected directly (MIT license). It supplies the retained human physiology tables and references; httk is not required at runtime. The source archive hash and upstream license accompany the tables.

Sensitivity and units were attempted during environment setup but their native/transitive dependencies did not install successfully in this restricted user-level toolchain. Neither is required by the implemented workflows: global analysis is explicitly labeled LHS rank screening using lhs and stats, and the equations use a single documented fixed unit convention. No Sobol or automatic unit-conversion functionality is claimed. This avoids making unverified APIs or unnecessary native dependencies part of the package. Optional future workflows can add these packages with dedicated tests.

HTML requires Pandoc; PDF additionally requires LaTeX. Both report formats rendered successfully locally. The renv lockfile has not been tested by restoring on a clean machine. Debian-packaged R dependencies and source-built CRAN dependencies were installed in user-owned toolchain/library directories outside the repository; none is committed as a compiled binary.
