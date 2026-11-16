\name{openpbpk_plot}
\alias{openpbpk_plot}
\title{OpenPBPK: plot}
\description{Reproducible PBPK workflow using mrgsolve and explicit mg, L and h conventions. Reference adult physiology and default compounds have distinct provenance.}
\usage{
openpbpk_plot (result, tissues = "C_plasma", log = FALSE, type = c("profile", "exposure", "residual",
    "distribution"))
}
\arguments{
\item{result}{Simulation result, or for plotting a supported population, evaluation, sensitivity or comparison object.}
\item{tissues}{Concentration columns to display, such as C_plasma or C_liver.}
\item{log}{Use logarithmic concentration scale; nonpositive values are omitted.}
\item{type}{Plot type: profile, exposure, residual or distribution, for the applicable object.}
}
\value{A ggplot object.}
\details{Two amount-based kernels support twelve named workflow configurations. All K parameters are tissue-to-plasma partition ratios; BP is blood-to-plasma concentration ratio. Volumes use L, flows and clearances use L/h, ka uses 1/h. Plasma means venous plasma for the whole-body kernel and mixed plasma for the minimal kernel. CLrenal is additional intrinsic plasma-referenced renal clearance, not measured systemic clearance. Solubility, pKa and logP are metadata, not mechanistic predictors. Global screening uses LHS rank correlations; method sobol uses sensitivity::sobolSalt with independent uniform bounds and optional bootstrap. Indices are not clipped. Exposure states integrate concentrations in mrgsolve and do not count toward drug mass. Cmax remains sampled. Population marginals are lognormal, with explicit truncation of weights and fractions; correlations refer to a Gaussian copula, not measured demographic relationships. See the installed equations specification and the repository API guide for full assumptions. Numerical checks do not establish clinical or experimental validation.}
\references{Davies and Morris (1993), doi:10.1023/A:1018943613122. Pearce et al. (2017), doi:10.18637/jss.v079.i04. Physiological tables transcribed from httk 2.7.4.}
\examples{
model <- openpbpk_load_model("minimal_pbpk")
result <- openpbpk_simulate(model,end=8)
openpbpk_plot(result)
}
