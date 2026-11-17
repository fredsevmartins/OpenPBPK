\name{openpbpk_simulate}
\alias{openpbpk_simulate}
\title{OpenPBPK: simulate}
\description{Reproducible PBPK workflow using mrgsolve and explicit mg, L and h conventions. Reference adult physiology and default compounds have distinct provenance.}
\usage{
openpbpk_simulate (model, dose = 100, route = c("iv", "oral"), end = 48, delta = 0.1, interval = 24,
    n = 1L, infusion = 0, rtol = 1e-08, atol = 1e-10, times = NULL, dense = TRUE)
}
\arguments{
\item{model}{An openpbpk_model returned by openpbpk_load_model().}
\item{dose}{Administered dose per event (mg).}
\item{route}{iv or oral.}
\item{end}{Simulation horizon (h).}
\item{delta}{Output spacing (h); refine to resolve peaks and exposure.}
\item{interval}{Dosing interval (h).}
\item{n}{Positive integer population size, design size, or total number of administrations, as applicable.}
\item{infusion}{Infusion duration (h); zero is IV bolus.}
\item{rtol}{Positive relative solver tolerance.}
\item{atol}{Positive absolute amount solver tolerance (mg).}
\item{times}{Optional additional output times in h within the simulation interval.}
\item{dense}{Add dense output around administrations and infusion endings to resolve fast mixing. Exact administration and infusion end times within the horizon are always included.}
}
\value{An openpbpk_result list with data, model, dosing, dosing_times, solver, units and software versions. At an exact bolus or oral administration time the data contain the state immediately after administration.}
\details{Two amount-based kernels support twelve named workflow configurations. All K parameters are tissue-to-plasma partition ratios; BP is blood-to-plasma concentration ratio. Volumes use L, flows and clearances use L/h, ka uses 1/h. Plasma means venous plasma for the whole-body kernel and mixed plasma for the minimal kernel. CLrenal is additional intrinsic plasma-referenced renal clearance, not measured systemic clearance. Solubility, pKa and logP are metadata, not mechanistic predictors. Global screening uses LHS rank correlations; method sobol uses sensitivity::sobolSalt with independent uniform bounds and optional bootstrap. Indices are not clipped. Exposure states integrate concentrations in mrgsolve and do not count toward drug mass. Cmax remains sampled. Population marginals are lognormal, with explicit truncation of weights and fractions; correlations refer to a Gaussian copula, not measured demographic relationships. See the installed equations specification and the repository API guide for full assumptions. Numerical checks do not establish clinical or experimental validation.}
\references{Davies and Morris (1993), doi:10.1023/A:1018943613122. Pearce et al. (2017), doi:10.18637/jss.v079.i04. Physiological tables transcribed from httk 2.7.4.}
\examples{
model <- openpbpk_load_model("minimal_pbpk")
result <- openpbpk_simulate(model, dose=100, end=24)
}
