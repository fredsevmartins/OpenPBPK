# Model equations

The first sections describe the default parent model. [Optional pathways](extended-kinetics.md) change the corresponding fluxes as described below.

## Baseline circulation and clearance

Amounts A are in mg, time in h, volumes V in L, blood flows Q in L/h.
Blood-to-plasma ratio BP is dimensionless; tissue-to-plasma Kp is dimensionless.
Tissue concentration Ct = At/Vt (mg/L); exiting blood concentration Cvt = Ct BP/Kpt.
Unbound tissue-equilibrated plasma concentration is fu Ct/Kpt.

For an ordinary perfusion-limited tissue:

    dAt/dt = Qt (Ca - Ct BP/Kpt)

Hepatic removal H = fu CLint Cliver/Kpliver (mg/h).
Renal removal R = (fu GFR + CLrenal) Ckidney/Kpkidney (mg/h).
CLint is unbound intrinsic clearance (L/h); CLrenal is an additional
plasma-referenced intrinsic renal clearance (L/h), not measured systemic clearance.
The baseline assumes rapid equilibration. Optional tubular handling adds secretion and reabsorption without explicit tubular compartments.
The filtration switch multiplies reference GFR. Kidney perfusion limits removal.

Whole-body routing:

    Qliver = Qhepatic_artery + Qgut
    dAgut/dt = Qgut (Ca - Cvgut)
    dAliver/dt = Qhepatic_artery Ca + Qgut Cvgut - Qliver Cvliver + absorption - H
    dAven/dt = sum(nonportal Qt Cvt) + Qliver Cvliver - CO Cv
    dAlung/dt = CO (Cv - Cvlung)
    dAart/dt = CO (Cvlung - Ca)

All arterial branches sum to cardiac output. The source lung bronchial flow is
not used as pulmonary flow: this model assigns the complete cardiac output to
the pulmonary circuit and omits a separate bronchial circulation.
Source liver flow includes gut flow; the difference is hepatic arterial flow.
Other omitted organs are aggregated in rest. Rest flow is the cardiac-output
residual, rather than a sum of rounded source flows.

The minimal model has a single well-mixed BLOOD compartment and liver, kidney
and remaining tissue amounts. It omits artery/vein and lung transit. Its three
organ flows sum to cardiac output; gut and hepatic arterial flows are lumped
into hepatic supply. Oral absorption enters liver directly as a reduced portal
input. The rest volume aggregates all nonhepatic/nonrenal source tissues.

    dAblood/dt = -sum(Qt (Cb - Cvt))
    dAliver/dt = Qliver (Cb - Cvliver) + absorption - H
    dAkidney/dt = Qkidney (Cb - Cvkidney) - R
    dArest/dt = Qrest (Cb - Cvrest)

Oral depot: dD/dt = -ka D; absorption = ka D fa fg into liver.
Presystemic loss = ka D (1-fa fg). Hepatic first-pass removal is emergent,
not applied twice. All absorbed dose reaches portal liver after gut-wall survival;
the gut tissue compartment represents perfused gut tissue, not lumen contents.
IV dosing enters BLOOD (minimal) or VEN (whole body). Infusion is mg/h.
Initial amounts are zero before the first event. ELIM_H, ELIM_R and LOSS
accumulate irreversible removal. Total amount including depot and sinks equals
cumulative administered amount, including partially delivered infusions.

For the baseline linear model at steady state, hepatic blood clearance is Qh fu CLint/(Qh BP + fu CLint),
and hepatic extraction is fu CLint/(Qh BP + fu CLint). The dynamic liver ODE
already produces this well-stirred limit: do not apply well-stirred clearance
again to the liver tissue concentration. The analogous renal limit is
Qk (fu GFR + CLrenal)/(Qk BP + fu GFR + CLrenal).

Assumptions: linear, instantaneous binding, constant physiology, perfusion-limited
distribution and fixed partition coefficients during a run. Metabolites are optional.
Changing compound metadata alone leaves the ODE parameters unchanged. Use
`openpbpk_predict_kp()` and explicitly apply the chosen coefficients before
simulation. Gastric dissolution uses its own S0 and pKaSol inputs. Blood arterial fraction 0.25 is an
explicit illustrative assumption, not a sourced physiological constant.
Blood volumes are separate transport pools; source tissue volumes are effective
volumes as tabulated, without an additional vascular correction. These are not
a claim of anatomical body-volume closure to body weight expressed in liters.

References:

- Davies B, Morris T (1993). Physiological parameters in laboratory animals and humans.
  Pharmaceutical Research 10:1093-1095. doi:10.1023/A:1018943613122.
- Brown RP et al. (1997). Physiological parameter values for physiologically based
  pharmacokinetic models. Toxicology and Industrial Health 13:407-484.
  doi:10.1177/074823379701300401.
- ILSI Risk Science Institute (1994). Physiological Parameter Values for PBPK Models.
  Human tissue volumes as transcribed in httk 2.7.4, tissue.data.
- Pearce RG et al. (2017). httk: R Package for High-Throughput Toxicokinetics.
  Journal of Statistical Software 79(4). doi:10.18637/jss.v079.i04.
- Schmitt W (2008). General approach for the calculation of tissue to plasma
  partition coefficients. Toxicology in Vitro 22:457-467. doi:10.1016/j.tiv.2007.09.010.
  See the [Schmitt implementation assumptions and composition sources](../inst/physiology/README.md).
- Wilkinson GR, Shand DG (1975). A physiological approach to hepatic drug clearance.
  Clinical Pharmacology and Therapeutics 18:377-390. doi:10.1002/cpt1975184377.

Version 0.2 auxiliary states: for every exposed concentration C, dAUC_C/dt = C. Units are mg*h/L. These states are not drug amounts and are never included in Mass or administered-dose accounting. Their integrals use the same adaptive solver as the PBPK equations. Output-grid NCA provides an independent sampled-exposure diagnostic.

## Optional pathways in 0.5.0

These exploratory extensions use user-supplied values and the same effective tissue volumes as the base model. They are mathematical assumptions, without compound-specific validation. Concentrations are in mg/L, amounts in mg and time in hours.

* For liver unbound plasma-equivalent concentration U = fu × C_liver / K_liver, the hepatic sink is CLint × U + Vmax × U / (Km + U). Vmax is whole-liver mg/h and Km is unbound mg/L. For numerical undershoot the denominator uses max(U, 0). CLint represents a parallel pathway. Set it to zero for exclusive Michaelis–Menten metabolism.
* For kidney unbound plasma-equivalent concentration W = fu × C_kidney / K_kidney, urine receives W × (GFR × filtration + CLsec) × (1 − Freabs) + CLrenal × C_kidney / K_kidney. CLsec is linear unbound secretion in L/h. Freabs is a constant fraction. Keep independent net CLrenal at zero if the same process is already represented. The model omits explicit tubular compartments and pH effects.
* With oral transit the depot empties at Kgas into three serial luminal amounts, distinct from perfused gut tissue. Each loses ka + Ktrans per hour, with Ktrans forwarding material. Hepatic input equals ka × sum(luminal amounts) × fa × fg. Terminal transit and presystemic losses accumulate in LOSS. Thus fa × fg applies to uptake only. The eventual delivered fraction is fa × fg × (1 − (Ktrans/(ka + Ktrans))^3). This fraction assumes complete gastric transfer. Optional dissolution changes the timing of transfer. Regional permeability is outside the model.

Absent optional pairs retain original kinetics. Extended scenarios use schema 2. Readers continue to accept schema 1. See tests/kinetics.R for exact transit and integrated flux checks.

## Optional gastric solid and one metabolite in 0.6.0

All values are user assumptions unless separately documented. This exploratory gastric model uses a fixed fluid volume and pH. For monoprotic acids let e = pHgas − pKaSol. For bases reverse the sign. Henderson–Hasselbalch gives a dissolved capacity Dcap = Vfluid × S0 × (1 + 10^e) in mg. The empirical dissolution flux is Kdiss × min(nonnegative solid, max(0, Dcap − DISS)). Only dissolved material empties into GI1 at Kgas × DISS. All oral doses enter the solid depot when enabled. There is no solid emptying, precipitation or regional pH gradient. High-dose predictions are particularly sensitive to those assumptions.

A single circulating product forms from the hepatic sink H. MET is actual product mass in mg. Its derivative is Fmet × MRatio × H − CLmet × MET / Vmet. MRatio is product divided by parent molar mass and Fmet is molar yield for one-to-one conversion. MET_OUT accumulates product elimination. The product does not feed back into the parent. The original parent balance includes ELIM_H. An independent check replaces Fmet × ELIM_H with (MET + MET_OUT) / MRatio in parent equivalents. Product and parent masses must not be directly added.

## Parallel products in 0.7.0

Up to three independent products share the same hepatic parent sink H. For product i, the mass input is Fmet_i × MRatio_i × H, the loss is CLmet_i × MET_i / Vmet_i and the reported concentration is MET_i / Vmet_i. Each product has a separate integrated AUC. Use the original keys for the first product and suffix 2 or 3 for subsequent products. The sum of molar fractions must be at most one. The remaining fraction is untracked hepatic loss. For each product the model checks that retained plus cleared product mass divided by its molar mass ratio equals its molar fraction times cumulative hepatic removal. This extension excludes sequential formation, tissue distribution of products and feedback on the parent.
