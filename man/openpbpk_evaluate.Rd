\name{openpbpk_evaluate}
\alias{openpbpk_evaluate}
\title{OpenPBPK: evaluate}
\description{Reproducible PBPK workflow using mrgsolve and explicit mg, L and h conventions. Reference adult physiology and default compounds have distinct provenance.}
\usage{
openpbpk_evaluate (result, observed, compartment = "C_plasma")
}
\arguments{
\item{result}{Simulation result, or for plotting a supported population, evaluation, sensitivity or comparison object.}
\item{observed}{Data frame with numeric time (h) and concentration (mg/L). An optional \code{dose_side} column accepts \code{"pre"} or \code{"post"} for each observation. The default is post-dose. Replicates and input row order are preserved.}
\item{compartment}{Concentration column name (mg/L).}
}
\value{An openpbpk_evaluation list with predictions at observation times, residuals, RMSE and mean signed bias (observed minus predicted, mg/L).}
\details{Matched times use the recorded mrgsolve concentrations. For missing output times the function runs the same dosing regimen, physiology, compound and solver tolerances at the requested times. Observations must lie within the simulated interval. A sample marked pre at an exact IV bolus time uses the plasma concentration immediately before administration. The bolus increases plasma concentration by dose divided by the dosing blood volume and the blood-to-plasma ratio. This volume is the mixed blood pool for the minimal model and venous blood for the whole-body model. Oral doses and infusion starts produce continuous plasma concentrations. Tissue concentrations are continuous for all supported routes.}
\references{Davies and Morris (1993), doi:10.1023/A:1018943613122. Pearce et al. (2017), doi:10.18637/jss.v079.i04. Physiological tables transcribed from httk 2.7.4.}
\examples{
model <- openpbpk_load_model("minimal_pbpk")
result <- openpbpk_simulate(model,end=8)
observed <- data.frame(time=c(0, 0.037), concentration=c(0, 5),
                       dose_side=c("pre", "post")) # Illustrative observations
openpbpk_evaluate(result,observed)
}
