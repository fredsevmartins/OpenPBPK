\name{openpbpk_population}
\alias{openpbpk_population}
\title{OpenPBPK: population}
\description{Reproducible PBPK workflow using mrgsolve and explicit mg, L and h conventions. Reference adult physiology and default compounds have distinct provenance.}
\usage{
openpbpk_population (model, n = 20L, seed = 1L, cv = 0.2, ...) 
}
\arguments{
\item{model}{An openpbpk_model returned by openpbpk_load_model().}
\item{n}{Positive integer population size, design size, or total number of administrations, as applicable.}
\item{seed}{Random number seed; caller RNG state is restored.}
\item{cv}{Assumed coefficient of variation for independent adult lognormal draws.}
\item{...}{Named compound parameter overrides, simulation arguments, or named simulation results, as applicable. See details.}
}
\value{An openpbpk_population list with profiles, draws, seed and assumptions.}
\details{Two amount-based kernels support twelve named workflow configurations. All K parameters are tissue-to-plasma partition ratios; BP is blood-to-plasma concentration ratio. Volumes use L, flows and clearances use L/h, ka uses 1/h. Plasma means venous plasma for the whole-body kernel and mixed plasma for the minimal kernel. CLrenal is additional intrinsic plasma-referenced renal clearance, not measured systemic clearance. Solubility, pKa and logP are metadata, not mechanistic predictors. Global sensitivity is LHS rank screening, not Sobol decomposition. See the installed equations specification and the repository API guide for full assumptions. Numerical checks do not establish clinical or experimental validation.}
\references{Davies and Morris (1993), doi:10.1023/A:1018943613122. Pearce et al. (2017), doi:10.18637/jss.v079.i04. Physiological tables transcribed from httk 2.7.4.}
\examples{
model <- openpbpk_load_model("minimal_pbpk")
openpbpk_population(model,n=3,seed=1,end=8)
}
