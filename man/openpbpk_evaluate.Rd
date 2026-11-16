\name{openpbpk_evaluate}
\alias{openpbpk_evaluate}
\title{OpenPBPK: evaluate}
\description{Reproducible PBPK workflow using mrgsolve and explicit mg, L and h conventions. Reference adult physiology and default compounds have distinct provenance.}
\usage{
openpbpk_evaluate (result, observed, compartment = "C_plasma")
}
\arguments{
\item{result}{Simulation result, or for plotting a supported population, evaluation, sensitivity or comparison object.}
\item{observed}{Data frame with time (h) and concentration (mg/L), finite and within the simulated interval.}
\item{compartment}{Concentration column name (mg/L).}
}
\value{An openpbpk_evaluation list with interpolated predictions, residuals, RMSE and bias.}
\details{Two amount-based kernels support twelve named workflow configurations. All K parameters are tissue-to-plasma partition ratios; BP is blood-to-plasma concentration ratio. Volumes use L, flows and clearances use L/h, ka uses 1/h. Plasma means venous plasma for the whole-body kernel and mixed plasma for the minimal kernel. CLrenal is additional intrinsic plasma-referenced renal clearance, not measured systemic clearance. Solubility, pKa and logP are metadata, not mechanistic predictors. Global screening uses LHS rank correlations; method sobol uses sensitivity::sobolSalt with independent uniform bounds and optional bootstrap. Indices are not clipped. Exposure states integrate concentrations in mrgsolve and do not count toward drug mass. Cmax remains sampled. Population marginals are lognormal, with explicit truncation of weights and fractions; correlations refer to a Gaussian copula, not measured demographic relationships. See the installed equations specification and the repository API guide for full assumptions. Numerical checks do not establish clinical or experimental validation.}
\references{Davies and Morris (1993), doi:10.1023/A:1018943613122. Pearce et al. (2017), doi:10.18637/jss.v079.i04. Physiological tables transcribed from httk 2.7.4.}
\examples{
model <- openpbpk_load_model("minimal_pbpk")
result <- openpbpk_simulate(model,end=8)
observed <- data.frame(time=result$data$time[1:3], concentration=result$data$C_plasma[1:3])
openpbpk_evaluate(result,observed)
}
