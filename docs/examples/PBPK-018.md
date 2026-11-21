# PBPK-018: Body-weight scaling

Run `source("examples/PBPK-018.R")` after installation. The script compares
the package's 70 kg reference adult with an illustrative 100 kg adult
scenario. Both use the default illustrative compound and a fixed 100 mg IV
dose. The plot shows plasma concentration for both scenarios.

Edit `weight_kg` to vary the adult body weight within 40–200 kg. Edit
`dose_mg` to change the fixed dose. To compare the same dose per kg, compute
the absolute dose separately for each weight before simulating.
[Body-weight and dose inputs](../inputs.md#change-adult-body-weight)
