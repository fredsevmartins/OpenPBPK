\name{openpbpk_set_compound}
\alias{openpbpk_set_compound}
\title{OpenPBPK: set compound}
\description{Reproducible PBPK workflow using mrgsolve and explicit mg, L and h conventions. Reference adult physiology and default compounds have distinct provenance.}
\usage{
openpbpk_set_compound (model, ..., provenance = "User supplied; evidence not independently verified") 
}
\arguments{
\item{model}{An openpbpk_model returned by openpbpk_load_model().}
\item{...}{Named compound parameter overrides, simulation arguments, or named simulation results, as applicable. See details.}
\item{provenance}{Evidence classification and source for user-supplied compound values.}
}
\value{An updated openpbpk_model.}
\details{Two amount-based kernels support twelve named workflow configurations. All K parameters are tissue-to-plasma partition ratios; BP is blood-to-plasma concentration ratio. Volumes use L, flows and clearances use L/h, ka uses 1/h. Plasma means venous plasma for the whole-body kernel and mixed plasma for the minimal kernel. CLrenal is additional intrinsic plasma-referenced renal clearance, not measured systemic clearance. Solubility, pKa and logP are metadata, not mechanistic predictors. Global sensitivity is LHS rank screening, not Sobol decomposition. See the installed equations specification and the repository API guide for full assumptions. Numerical checks do not establish clinical or experimental validation.}
\references{Davies and Morris (1993), doi:10.1023/A:1018943613122. Pearce et al. (2017), doi:10.18637/jss.v079.i04. Physiological tables transcribed from httk 2.7.4.}
\examples{
model <- openpbpk_load_model("minimal_pbpk")
openpbpk_set_compound(model, CLint=20, provenance="Illustrative")
}
