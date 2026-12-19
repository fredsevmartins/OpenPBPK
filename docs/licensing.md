# OpenPBPK licensing and reuse

**OpenPBPK 0.7.0 is licensed under the GNU General Public License, version 3 or later (GPL-3.0-or-later).** See the [license text](../LICENSE), [R package metadata](../DESCRIPTION) and [citation file](../CITATION.cff).

The GPL permits commercial use, sale and modification. The project's research and teaching focus describes the scientific scope of the models. It does not limit the rights granted by the GPL.

## What can I do with the R package?

| Activity | Current GPL-covered copies | Proposed terms for eligible future components only |
| --- | --- | --- |
| Teach, study or conduct independent noncommercial research | Permitted | Permitted for authorized users |
| Change a dose, organ volume, Kp or another supported input | Permitted | Permitted within the authorized project |
| Publish independently generated plots and findings | Generally permitted, subject to rights in included material | Permitted with project and version acknowledgment |
| Edit model equations or modify source code privately | Permitted without publishing private changes | Prior written permission required |
| Share original or modified code for free | Permitted under applicable GPL conditions | Prior written permission required |
| Sell copies | Permitted under applicable GPL conditions | Prior written permission required |
| Use the package in paid consulting or commercial development | Permitted | Prior written permission required |
| Offer a hosted simulation service using your own copy | Generally permitted. Check any software delivered to users separately. | Prior written permission required for third-party access |

**The proposed terms are inactive.** They describe a possible future noncommercial research and education license. No current OpenPBPK release is subject to those restrictions. Any future offer would require appropriate rights to the specified components and review of third-party obligations. It would leave existing GPL grants intact for recipients who comply with the license.

## Practical examples

- **A researcher changes an equation locally.** Private modification alone does not require publishing the changes. If the researcher distributes a modified covered work, GPL section 5 requires prominent notices of changes and dates and licensing of the covered work as a whole under the GPL.
- **A company sells a compiled copy.** Charging a fee is permitted. The distributor must preserve the required notices, provide the license and make Corresponding Source available to recipients using an applicable method in section 6. It cannot prohibit recipients from exercising their GPL rights.
- **A student publishes a concentration curve.** Ordinary simulation values do not automatically inherit the software license. Check rights in any included datasets, code and third-party figures. Please cite the package version and underlying scientific sources for reproducibility.
- **A team runs a remote service.** Network interaction alone without transferring a copy is not conveyance under GPL section 0. Browser code and downloadable software may be conveyed separately. The package license does not grant access to another operator's servers.

## Third-party materials

Review the [physiology and tissue data sources](../inst/physiology/README.md), the [httk MIT notice](../inst/physiology/LICENSE-MIT) and the [theophylline dataset provenance](../inst/benchmarks/theophylline/README.md). Preserve applicable notices. Check the licenses of R, mrgsolve and any other dependencies when redistributing a package, executable or container.

For the governing terms, see [GPLv3 sections 0, 2, 4–6 and 10](https://www.gnu.org/licenses/gpl-3.0.en.html). This guide summarizes common cases and adds no license conditions.
