# PBPK-004: Oral administration

Run `source("examples/PBPK-004.R")` after installation. The first profile uses
the built-in illustrative compound, with a molecular weight of 300 g/mol.
The second uses a hypothetical 350 g/mol compound with explicit changes to
binding, clearance, liver partition and oral absorption. Both get the same
100 mg oral dose.

Edit the `openpbpk_set_compound()` call to supply another input set.
The printed provenance shows that molecular weight is recorded as metadata,
while `ka` (1/h), `fa` and `fg` affect oral input. The plot compares the two
concentration profiles. Use the [input guide](../inputs.md#set-oral-absorption-inputs)
to distinguish absorption inputs from permeability measurements.
