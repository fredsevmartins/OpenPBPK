# PBPK-020: Virtual adult population

Run `source("examples/PBPK-020.R")` after installation. The script uses the
built-in illustrative compound, an 80 kg baseline adult, and 30 virtual
individuals given the same 100 mg oral dose. The assumed CVs are 15% for body
weight, 25% for intrinsic hepatic clearance and 10% for the unbound plasma
fraction.

Edit the baseline weight, `n`, `seed` and `variability` to define another
virtual adult scenario. Read `result$parameters` for the individual draws
and inspect the median and 5th–95th percentile profiles. These percentiles
describe the simulated scenario and its assumptions.
[Population inputs](../inputs.md#configure-a-virtual-adult-population)
