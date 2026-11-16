# Adult human physiology provenance

CSV files were extracted without numerical editing from `data/Tables.RData` in the CRAN httk 2.7.4 source archive (MIT, copyright John Wambaugh 2025). Files retain tissue-level references and all human tissue composition rows. The system table retains parameter names and original units. Source archive: https://cran.r-project.org/src/contrib/httk_2.7.4.tar.gz . See accompanying checksums and MIT license.

Applicability: reference adult human, 70 kg, not pediatric. Values are reference values, not an individualized physiological dataset. Organ volume is source L/kg times 70 kg. Flow is source mL/min/kg^(3/4) times 70^0.75 times 60/1000 to L/h. Blood volume is plasma mL/kg times weight divided by (1-Hct), converted to L. Cardiac output and GFR follow the source flow scaling. Tissue composition is available for inspection; no partition prediction algorithm is implemented.

Whole-body liver flow includes gut return; hepatic arterial flow is the difference. Gut represents the source aggregated portal tissue. Omitted organ volumes aggregate to rest. Rest flow is the cardiac-output residual after represented systemic branches; no separate source bronchial or spleen route is retained. Lung pulmonary flow is full cardiac output. Blood split of 0.25 arterial is an assumed modeling convention. See equations.md for consequences and limitations, including effective volumes and absence of anatomical vascular-volume correction.

Primary sources: Davies & Morris (1993), doi:10.1023/A:1018943613122; ILSI-RSI (1994); composition sources retained by row. The raw source flow table is intentionally not used by naively summing liver, gut and pulmonary entries.
