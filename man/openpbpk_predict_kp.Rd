\name{openpbpk_predict_kp}
\alias{openpbpk_predict_kp}
\alias{openpbpk_vss}
\alias{openpbpk_ivive}
\title{Estimate adult tissue distribution and scale intrinsic clearance}
\usage{
openpbpk_predict_kp(model, ionization, logP, pKa = NULL, MA = NULL)
openpbpk_vss(model)
openpbpk_ivive(model, assay, activity, scale, fu_inc)
}
\arguments{
\item{model}{An OpenPBPK model with plasma fu and blood/plasma BP.}
\item{ionization}{One of neutral, acid or base. Single ionization site only.}
\item{logP}{Neutral octanol/water log10 partition coefficient.}
\item{pKa}{Required for acids and bases only.}
\item{MA}{Positive linear membrane affinity for Schmitt, otherwise estimated.}
\item{assay}{Either microsomes or hepatocytes.}
\item{activity}{Apparent intrinsic clearance in microlitres per minute per mg microsomal protein or per million hepatocytes.}
\item{scale}{Microsomal protein mg or millions of hepatocytes per gram of liver.}
\item{fu_inc}{Fraction unbound in incubation, greater than zero and at most one.}
}
\description{Exploratory calculations. No model mutation. See the installed physiology/README.md for sources, aggregation and limitations.}
\value{Prediction returns a tissue-to-plasma Kp table, equilibrium plasma Vss in L by method, neutral fraction, estimated logD at pH 7.4, MA and a binding truncation indicator. The Vss function returns litres for the current model. IVIVE returns assay, liver mass in g and unbound CLint in L/h.}
