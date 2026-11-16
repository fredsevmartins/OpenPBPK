\name{openpbpk_sensitivity}
\alias{openpbpk_sensitivity}
\title{OpenPBPK: sensitivity}
\description{Reproducible PBPK workflow using mrgsolve and explicit mg, L and h conventions. Reference adult physiology and default compounds have distinct provenance.}
\usage{
openpbpk_sensitivity (model, parameters = c("CLint", "fu"), method = c("local", "global", "sobol"), fraction = 0.1,
    n = 128L, seed = 1L, bounds = NULL, nboot = 100L, ...)
}
\arguments{
\item{model}{An openpbpk_model returned by openpbpk_load_model().}
\item{parameters}{Names of positive compound parameters to vary.}
\item{method}{Metric or sensitivity method. Metrics: ode or nca. Sensitivity: local, global (rank screening) or sobol.}
\item{fraction}{Multiplicative perturbation fraction between 0 and 1; parameter bounds must remain valid.}
\item{n}{Positive integer population size, design size, or total number of administrations, as applicable.}
\item{seed}{Random number seed; caller RNG state is restored.}
\item{bounds}{Named list of lower and upper bounds per sensitivity parameter; NULL uses fraction around reference values, capped at one for fractions.}
\item{nboot}{Number of bootstrap replicates for Sobol indices; zero disables intervals.}
\item{...}{Named compound parameter overrides, simulation arguments, or named simulation results, as applicable. See details.}
}
\value{A data frame of dimensionless sensitivities; global design is attached as an attribute.}
\details{Two amount-based kernels support twelve named workflow configurations. All K parameters are tissue-to-plasma partition ratios; BP is blood-to-plasma concentration ratio. Volumes use L, flows and clearances use L/h, ka uses 1/h. Plasma means venous plasma for the whole-body kernel and mixed plasma for the minimal kernel. CLrenal is additional intrinsic plasma-referenced renal clearance, not measured systemic clearance. Solubility, pKa and logP are metadata, not mechanistic predictors. Global screening uses LHS rank correlations; method sobol uses sensitivity::sobolSalt with independent uniform bounds and optional bootstrap. Indices are not clipped. Exposure states integrate concentrations in mrgsolve and do not count toward drug mass. Cmax remains sampled. Population marginals are lognormal, with explicit truncation of weights and fractions; correlations refer to a Gaussian copula, not measured demographic relationships. See the installed equations specification and the repository API guide for full assumptions. Numerical checks do not establish clinical or experimental validation.}
\references{Davies and Morris (1993), doi:10.1023/A:1018943613122. Pearce et al. (2017), doi:10.18637/jss.v079.i04. Physiological tables transcribed from httk 2.7.4.}
\examples{
model <- openpbpk_load_model("minimal_pbpk")
openpbpk_sensitivity(model,end=8)
}
