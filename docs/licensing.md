# OpenPBPK licensing and reuse

## Which version do I have?

Run `packageVersion("OpenPBPK")` in R and check the license included with
your copy. Record the exact Git revision when using a development build.

- **0.7.0.9000 onwards** — The [custom license](../LICENSE) applies to eligible original material. The table below summarizes that grant.
- **0.7.0 through [ebfce38](https://github.com/fredsevmartins/OpenPBPK/tree/ebfce38d1499b8003340321afea07426bbd6d416)** — The [GPL version 3 or later](../inst/legacy/GPL-3.0.txt) still permits modification, commercial use and sale under its conditions. The licensing change introduced no new simulation code. The same engine remains available in that revision.

## What does the custom license allow?

| Activity | Permission under the custom license |
| --- | --- |
| Study, teach or conduct independent noncommercial research | Use the unmodified package for noncommercial purposes |
| Change the compound, dose, Kp, organ volume or another supported input | Allowed for permitted uses |
| Write a separate analysis script and publish your own plots or numerical results | Allowed for permitted uses with citation and applicable data rights |
| Edit a model equation or package source, even locally | Prior written permission required |
| Sell copies, provide paid consulting or develop a commercial product | Prior written permission required |
| Redistribute copies for free or host the package for others | Prior written permission required |

GitHub users retain the platform rights to view and fork a public repository.
The package license does not govern access to the separate ChatGPT app.
Contact the maintainer listed in [DESCRIPTION](../DESCRIPTION) for permissions.

## Other licenses

The [benchmark](../inst/benchmarks/theophylline/README.md) retains its original
terms. Its package license reference describes the GPL version used for that
benchmark. Preserve the [physiology source notices](../inst/physiology/README.md)
and [httk MIT license](../inst/physiology/LICENSE-MIT).

R and [mrgsolve](dependencies.md) have their own GPL terms. Before distributing
a combined or compiled work, check the licenses of all included components.
If the GPL covers the combined work as a whole, recipients retain GPL rights
to that work. The custom restrictions cannot be added to those rights.
