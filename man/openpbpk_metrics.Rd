\name{openpbpk_metrics}
\alias{openpbpk_metrics}
\title{OpenPBPK: metrics}
\description{Reproducible PBPK workflow using mrgsolve and explicit mg, L and h conventions. Reference adult physiology and default compounds have distinct provenance.}
\usage{
openpbpk_metrics (result, compartment = "C_plasma", method = c("ode", "nca"), tolerance = 0.01,
  warn = FALSE, window = NULL)
}
\arguments{
\item{result}{Simulation result, or for plotting a supported population, evaluation, sensitivity or comparison object.}
\item{compartment}{Concentration column name (mg/L).}
\item{method}{Metric or sensitivity method. Metrics: ode or nca. Sensitivity: local, global (rank screening) or sobol.}
\item{tolerance}{Relative NCA-versus-ODE AUC threshold for metrics, or accounting tolerance for validate().}
\item{warn}{Warn when sampled NCA AUC differs from ODE AUC beyond tolerance.}
\item{window}{Optional pair of increasing bounds in hours within the simulation.}

}
\value{A data frame with finite-window ODE AUC, sampled Cmax/Tmax, optional PKNCA AUC, discrepancy and convergence diagnostic.}
\details{Two amount-based kernels support twelve named workflow configurations. All K parameters are tissue-to-plasma partition ratios; BP is blood-to-plasma concentration ratio. Volumes use L, flows and clearances use L/h, ka uses 1/h. Plasma means venous plasma for the whole-body kernel and mixed plasma for the minimal kernel. CLrenal is additional intrinsic plasma-referenced renal clearance, not measured systemic clearance. Solubility, pKa and logP are metadata, not mechanistic predictors. Global screening uses LHS rank correlations; method sobol uses sensitivity::sobolSalt with independent uniform bounds and optional bootstrap. Indices are not clipped. Exposure states integrate concentrations in mrgsolve and do not count toward drug mass. Cmax remains sampled. Population marginals are lognormal, with explicit truncation of weights and fractions; correlations refer to a Gaussian copula, not measured demographic relationships. See the installed equations specification and the repository API guide for full assumptions. Numerical checks do not establish clinical or experimental validation.

For an explicit window, boundaries missing from the output grid are included by
rerunning the simulation. The ODE AUC is the difference of cumulative AUC at
the exact bounds. Central plasma at an IV bolus uses the post-dose value at
the start of a window, the pre-dose value at the end, and both sides at interior
events for trapezoidal NCA. Interior post-dose values are used for the peak
search. A missing window uses the original full-grid calculation. The result
reports the window, peak time and peak side.}
\references{Davies and Morris (1993), doi:10.1023/A:1018943613122. Pearce et al. (2017), doi:10.18637/jss.v079.i04. Physiological tables transcribed from httk 2.7.4.}
\examples{
model <- openpbpk_load_model("minimal_pbpk")
result <- openpbpk_simulate(model,end=8)
if (requireNamespace("PKNCA",quietly=TRUE)) openpbpk_metrics(result)
}
