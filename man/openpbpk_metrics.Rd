\name{openpbpk_metrics}
\alias{openpbpk_metrics}
\title{OpenPBPK: metrics}
\description{Reproducible PBPK workflow using mrgsolve and explicit mg, L and h conventions. Reference adult physiology and default compounds have distinct provenance.}
\usage{
openpbpk_metrics (result, compartment = "C_plasma") 
}
\arguments{
\item{result}{Simulation result, or for plotting a supported population, evaluation, sensitivity or comparison object.}
\item{compartment}{Concentration column name (mg/L).}
}
\value{A data frame of finite-horizon linear AUC, sampled Cmax and Tmax.}
\details{Two amount-based kernels support twelve named workflow configurations. All K parameters are tissue-to-plasma partition ratios; BP is blood-to-plasma concentration ratio. Volumes use L, flows and clearances use L/h, ka uses 1/h. Plasma means venous plasma for the whole-body kernel and mixed plasma for the minimal kernel. CLrenal is additional intrinsic plasma-referenced renal clearance, not measured systemic clearance. Solubility, pKa and logP are metadata, not mechanistic predictors. Global sensitivity is LHS rank screening, not Sobol decomposition. See the installed equations specification and the repository API guide for full assumptions. Numerical checks do not establish clinical or experimental validation.}
\references{Davies and Morris (1993), doi:10.1023/A:1018943613122. Pearce et al. (2017), doi:10.18637/jss.v079.i04. Physiological tables transcribed from httk 2.7.4.}
\examples{
model <- openpbpk_load_model("minimal_pbpk")
result <- openpbpk_simulate(model,end=8)
if (requireNamespace("PKNCA",quietly=TRUE)) openpbpk_metrics(result)
}
