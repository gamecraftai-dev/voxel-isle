# CHANGE-REQUESTS (every difference from GDD v5.0, with approval status)
Source of truth in the repo. Copied into each delivery pack as changes/CHANGE-REQUESTS.md.
Status values: OWNER-APPROVED (date, how) or PENDING (awaiting the owner). Only the owner approves.

| ID | GDD section | Deviation | Reason | Status |
|----|-------------|-----------|--------|--------|
| CR-01 | 11.1 | Terrain uses full-height 16x16 columns (heights -60 to 280) instead of 16x16x64 chunks | GDD 2.2 requires a 280-high peak, which does not fit in 64 layers | OWNER-APPROVED 2026-12-05 (owner voice note, relayed by the PM agent) |
| CR-02 | Quality tiers (14.10, 17) | Four tiers Low / Normal / Medium / Ultra instead of the GDD tier set; Ultra adds full shadows and planar water reflection, 8 GB gate kept | Owner wanted a smoother mid tier and a high-end tier | OWNER-APPROVED 2026-12-05 (Amendment A1, docs/GDD_AMENDMENTS.md) |
| CR-03 | 4.1, 8.2 | No extra skins, outfits or customization beyond GDD 4.1 and 8.2 | Owner decision to keep scope | OWNER-APPROVED 2026-12-05 (Amendment A2, docs/GDD_AMENDMENTS.md) |
| CR-04 | Delivery | Report-only deliveries, no APK before Dec 17; Linux software-render plus a short real-device session counts as DONE (Linux) | Owner reporting spec | OWNER-APPROVED 2026-12-05; superseded by the Delivery Package Specification (6.3: DONE needs device evidence, else DONE (Linux) or PARTIAL) |
| CR-05 | Delivery 3.4 | Modules 1, 2, 3 packs exempt from real-device video | No device recordings exist for those sessions | OWNER-APPROVED 2026-12-05 (owner voice note, "one, two and three are exempted") |

Nothing else differs from the GDD as of this entry. Any new deviation is added here BEFORE the code is merged.
