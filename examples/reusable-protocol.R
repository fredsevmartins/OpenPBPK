# Compound: OpenPBPK illustrative defaults. See docs/inputs.md.
library(OpenPBPK)
print(openpbpk_list_structures())
protocol <- openpbpk_protocol(dose=100,route="oral",n=3,interval=8)
minimal <- openpbpk_run(openpbpk_load_model("minimal_pbpk"),protocol,end=24)
whole <- openpbpk_run(openpbpk_load_model("whole_body"),protocol,end=24)
print(openpbpk_plot(openpbpk_compare(minimal=minimal,whole=whole)))
