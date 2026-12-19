# Adult human physiology provenance

CSV files were extracted without numerical editing from `data/Tables.RData` in the CRAN httk 2.7.4 source archive (MIT, copyright John Wambaugh 2025). Files retain tissue-level references and all human tissue composition rows. The system table retains parameter names and original units. Source archive: https://cran.r-project.org/src/contrib/httk_2.7.4.tar.gz . See accompanying checksums and MIT license.

Applicability: reference adult human, 70 kg, not pediatric. Values are reference values, not an individualized physiological dataset. Organ volume is source L/kg times 70 kg. Flow is source mL/min/kg^(3/4) times 70^0.75 times 60/1000 to L/h. Blood volume is plasma mL/kg times weight divided by (1-Hct), converted to L. Cardiac output and GFR follow the source flow scaling. Tissue composition supports the estimates below.

Whole-body liver flow includes gut return; hepatic arterial flow is the difference. Gut represents the source aggregated portal tissue. Omitted organ volumes aggregate to rest. Rest flow is the cardiac-output residual after represented systemic branches; no separate source bronchial or spleen route is retained. Lung pulmonary flow is full cardiac output. Blood split of 0.25 arterial is an assumed modeling convention. See equations.md for consequences and limitations, including effective volumes and absence of anatomical vascular-volume correction.

Primary sources: Davies & Morris (1993), doi:10.1023/A:1018943613122; ILSI-RSI (1994); composition sources retained by row. The raw source flow table is intentionally not used by naively summing liver, gut and pulmonary entries.

## Exploratory partitioning

Partition.csv (lowercase filename) contains human composition facts from Open Systems Pharmacology PK-Sim, src/Db/PKSimDB.sqlite, blob 9ab136fa50a0075b05787307fd1c8e8f117c9940.
https://github.com/Open-Systems-Pharmacology/PK-Sim/tree/ec96606ec0a9cb45b211f1878cf0f3bd7a987b0d
See validation/extract-partition.py for extraction and column order. Fat and muscle fractions use the last available European_ICRP_2002 male curve point at or before age 30. Reference composition stays fixed under weight scaling. Fractions and protein ratios are dimensionless, acidic phospholipids are mg/g.

Equations follow tab_calculation_method_rates, with plasma and blood cell constants from Human Organism. These are adaptations to effective tissue volumes, without extra vascular or interstitial pools, not a reproduction of PK-Sim.

* Poulin & Theil (J Pharm Sci 2002, 91:129-156) apply fu/ft to the lipid plus water partition ratio. Berezhkovskiy (2004, 93:1628-1640) divides only the water terms by the corresponding unbound fractions. Both use neutral logP except for adipose, where log oil/water is 1.115 logP minus 1.35 plus log10 neutral fraction at plasma pH.
* Rodgers & Rowland (J Pharm Sci 2005, 2006) use plasma pH 7.4, intracellular 7.0, red cell 7.22. Bases with pKa >= 7 use blood cell binding inferred from BP and Hct. Other compounds use lipoprotein (neutral) or albumin ratios. Negative inferred binding is floored at zero and flagged. Adipose uses oil partition with ionization handled separately.
* Schmitt (Toxicol In Vitro 2008) follows uncalibrated httk predict_partitioning_schmitt, calc_dow and calc_ma. Use charged relative affinity 0.001, interstitial protein ratio 0.37 and default log10 MA = 1.294 + 0.304 logP (Yun and Edginton). The reported logD uses this charged contribution. No PFAS calibration. Multiply unbound-plasma ratios by plasma fu.
* Use small intestine as the gut proxy for the first three methods. For all four, estimate whole-body rest by the volume-weighted mean of bone, heart, skin and spleen, also assigned to thyroid and uncharacterized residual volume. Minimal rest pools all non-liver, non-kidney compartments by volume. Thus Vss = BP times blood volume plus sum of tissue volume times Kp is invariant to this pooling at equilibrium without elimination.
* Apparent IVIVE activity times assay scale times liver mass times 60/1e6 divided by incubation fu gives unbound intrinsic L/h. Mass uses model liver litres times 1000 times httk density in g/mL. This is linear scaling, not hepatic blood clearance. Use fu_inc=1 if already unbound.

These estimates have no experimental validation here. Monoprotic or neutral compounds only. No active transport or permeability barriers.
