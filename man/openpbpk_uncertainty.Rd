\name{openpbpk_uncertainty}
\alias{openpbpk_uncertainty}
\title{OpenPBPK: uncertainty}
\description{Reproducible PBPK workflow using mrgsolve and explicit mg, L and h conventions. Reference adult physiology and default compounds have distinct provenance.}
\usage{
openpbpk_uncertainty (model, n_outer = 5L, n_inner = 20L, seed = 1L, uncertainty_cv = c(CLint = 0.2), variability = c(body_weight = 0.2,
    flow_scale = 0.2, CLint = 0.2), correlation = NULL, distribution_source = "Illustrative uncertainty and variability; no fitted distributions",
    ...)
}
\arguments{
\item{model}{An openpbpk_model returned by openpbpk_load_model().}
\item{n_outer}{Positive integer number of outer parameter uncertainty draws.}
\item{n_inner}{Positive integer population size per outer draw.}
\item{seed}{Random number seed; caller RNG state is restored.}
\item{uncertainty_cv}{Named nonnegative coefficients of variation attached to changed parameter evidence, or outer compound uncertainty draws for openpbpk_uncertainty().}
\item{variability}{Named coefficients of variation per active parameter; NULL uses cv for body_weight, flow_scale and CLint.}
\item{correlation}{Positive definite correlation matrix on the latent Gaussian copula scale; optional row and column names must match variability.}
\item{distribution_source}{Source and justification of assumed uncertainty or variability distributions.}
\item{...}{Named compound parameter overrides, simulation arguments, or named simulation results, as applicable. See details.}
}
\value{An openpbpk_uncertainty list separating outer uncertainty draws and inner individual variability.}
\details{Two amount-based kernels support twelve named workflow configurations. All K parameters are tissue-to-plasma partition ratios; BP is blood-to-plasma concentration ratio. Volumes use L, flows and clearances use L/h, ka uses 1/h. Plasma means venous plasma for the whole-body kernel and mixed plasma for the minimal kernel. CLrenal is additional intrinsic plasma-referenced renal clearance, not measured systemic clearance. Solubility, pKa and logP are metadata, not mechanistic predictors. Global screening uses LHS rank correlations; method sobol uses sensitivity::sobolSalt with independent uniform bounds and optional bootstrap. Indices are not clipped. Exposure states integrate concentrations in mrgsolve and do not count toward drug mass. Cmax remains sampled. Population marginals are lognormal, with explicit truncation of weights and fractions; correlations refer to a Gaussian copula, not measured demographic relationships. See the installed equations specification and the repository API guide for full assumptions. Numerical checks do not establish clinical or experimental validation.}
\references{Davies and Morris (1993), doi:10.1023/A:1018943613122. Pearce et al. (2017), doi:10.18637/jss.v079.i04. Physiological tables transcribed from httk 2.7.4.}
\examples{
model <- openpbpk_load_model("minimal_pbpk")
uncertain <- openpbpk_uncertainty(model,n_outer=2,n_inner=2,end=2)
}
