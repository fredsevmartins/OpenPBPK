\name{openpbpk_compare_metrics}
\alias{openpbpk_compare_metrics}
\title{Compare scenario metrics over a shared exposure window}
\description{Calculate one row of exposure metrics per named scenario using
  the same time bounds and endpoint rules.}
\usage{
openpbpk_compare_metrics(results, window, ...)
}
\arguments{
\item{results}{A named list of simulation results with unique names.}
\item{window}{Two increasing times in hours within every simulation.}
\item{...}{Additional arguments to \code{openpbpk_metrics}, such as compartment.}
}
\value{A data frame with scenario labels and exposure metrics.}
\seealso{\code{openpbpk_metrics}}
