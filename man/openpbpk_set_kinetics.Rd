\name{openpbpk_set_kinetics}
\alias{openpbpk_set_kinetics}
\title{Configure exploratory metabolic, renal and gastrointestinal processes}
\usage{openpbpk_set_kinetics(model, kinetics)}
\arguments{
\item{model}{An OpenPBPK model.}
\item{kinetics}{Named list with source and at least one complete group. Vmax (mg/h) and Km (mg/L) add hepatic Michaelis-Menten metabolism on unbound plasma-equivalent concentration to linear CLint. CLsec (L/h unbound) and Freabs (fraction) add secretion and fractional reabsorption of filtered and secreted drug. CLrenal remains an independent net term. Kgas and Ktrans (per hour) activate oral gastric emptying and three sequential intestinal segments with the same ka. Gastric dissolution requires Kdiss (per hour), S0 (mg per L), Vfluid (L), pHgas, pKaSol and species (acid or base). Fmet (molar fraction), MRatio (metabolite to parent molar mass ratio), Vmet (L) and CLmet (L per hour) activate one circulating metabolite. Append 2 or 3 to each of these four keys for additional parallel products. Molar fractions must sum to at most one.}
}
\value{Updated model replacing previous optional pathways.}
\description{Optional mechanisms for illustrative research. Use zero linear clearance when modeling a pathway exclusively with its nonlinear counterpart.}
