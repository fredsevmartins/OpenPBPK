\name{openpbpk_set_organs}
\alias{openpbpk_set_organs}
\title{Set effective adult tissue volumes and systemic flows}
\usage{
openpbpk_set_organs(model, volumes_L = NULL, flows_L_h = NULL, source)
}
\arguments{
\item{model}{An OpenPBPK model, after any desired adult scaling.}
\item{volumes_L}{Named numeric vector of absolute positive volumes in L.}
\item{flows_L_h}{Named numeric vector of absolute positive blood flows in L/h.}
\item{source}{A nonempty description of the source or exploratory hypothesis.}
}
\description{Preserves total effective tissue volume and cardiac output by redistributing the remainder to rest. Blood volume and GFR remain independent. No anatomical or disease validation is implied.}
\details{Whole body volume keys are liver, kidney, muscle, adipose, brain, gut and lung. Whole body flow keys are hepatic_artery, kidney, muscle, adipose, brain and gut. Gut drains into liver and pulmonary flow equals cardiac output. In the minimal structure both inputs accept only liver and kidney. Liver flow then means total hepatic inflow. The original proportions of arterial and gut flow, and the relative shares in pooled rest, are preserved. Nonpositive residuals are rejected. Subsequent scaling rescales edited values too.}
\value{An updated model, including a record in physiology scenario metadata.}
