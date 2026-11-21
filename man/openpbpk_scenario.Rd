\name{openpbpk_write_scenario}
\alias{openpbpk_write_scenario}
\alias{openpbpk_read_scenario}
\title{Save and replay a portable simulation scenario}
\description{Write a versioned JSON representation of a simulation's inputs,
  parameter provenance, units and software versions. Replay it by compiling
  the model in the current R session.}
\usage{
openpbpk_write_scenario(result, file, window = result$exposure_window)
openpbpk_read_scenario(file)
}
\arguments{
\item{result}{An OpenPBPK simulation result.}
\item{file}{Path to a JSON file. Writing replaces an existing file.}
\item{window}{Optional pair of exposure-window bounds in hours.}
}
\value{The writer returns the path invisibly. The reader returns a new
  simulation result, with any recorded window in \code{exposure_window}.}
\details{The file records the effective compound and physiology, protocol,
  observation grid and solver tolerances. The reader uses the currently
  installed package and warns when software versions differ. Use matching
  versions for numerical reproducibility.}
\examples{
result <- openpbpk_simulate(openpbpk_load_model("minimal_pbpk"), end = 2)
file <- tempfile(fileext = ".json")
openpbpk_write_scenario(result, file, window = c(0, 2))
replayed <- openpbpk_read_scenario(file)
openpbpk_metrics(replayed, window = replayed$exposure_window)
}
