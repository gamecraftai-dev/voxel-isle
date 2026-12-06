# CHANGE-REQUESTS (every difference from GDD v5.0, with approval status)
Source of truth in the repo. Copied into each delivery pack as changes/CHANGE-REQUESTS.md.
Status values: OWNER-APPROVED (date, how) or PENDING (awaiting the owner). Only the owner approves.

| ID | GDD section | Deviation | Reason | Status |
|----|-------------|-----------|--------|--------|
| CR-01 | 11.1 | Terrain uses full-height 16x16 columns (heights -60 to 280) instead of 16x16x64 chunks | GDD 2.2 requires a 280-high peak, which does not fit in 64 layers | OWNER-APPROVED 2026-12-05 (owner voice note, relayed by the PM agent). Confirmed 2026-12-06 in the owner's correction directive: "approved" |
| CR-02 | Quality tiers (14.10, 17) | SUPERSEDED by CR-06 (it listed four tiers, which was wrong). Original text: four tiers Low / Normal / Medium / Ultra | Owner wanted a smoother mid tier and a high-end tier | SUPERSEDED 2026-12-06 by CR-06 (owner correction directive) |
| CR-03 | 4.1, 8.2 | No extra skins, outfits or customization beyond GDD 4.1 and 8.2 | Owner decision to keep scope | OWNER-APPROVED 2026-12-05 (Amendment A2, docs/GDD_AMENDMENTS.md). Confirmed 2026-12-06 in the owner's correction directive: "approved" |
| CR-04 | Delivery | Report-only deliveries, no APK before Dec 17; Linux software-render plus a short real-device session counts as DONE (Linux) | Owner reporting spec | OWNER-APPROVED 2026-12-05; superseded by the Delivery Package Specification (6.3: DONE needs device evidence, else DONE (Linux) or PARTIAL) |
| CR-05 | Delivery 3.4 | Modules 1, 2, 3 packs exempt from real-device video | No device recordings exist for those sessions | OWNER-APPROVED 2026-12-05 (owner voice note, "one, two and three are exempted"). Confirmed 2026-12-06 in the owner's correction directive: "approved" |
| CR-06 | Quality tiers (14.10, 17), Amendment A1 | FIVE tiers: Low, Normal, Medium, High, Ultra. Ultra-only: full shadows, planar water reflection, 8 GB device gate. All other tiers keep GDD 16.2 shadows | Owner correction of the four-tier list | OWNER-APPROVED 2026-12-06 (owner correction directive 2.1). Settings screen does not exist yet in the code (no settings module built), so the five tiers are recorded in the documents only |
| CR-07 | Quality tier delegation (Decision D2) | The PM may set and use graphics quality tiers | Owner delegation | OWNER-APPROVED 2026-12-06 (owner correction directive 1.3: "approved") |
| CR-08 | 12.1 | Block placement: GDD 12.1 says tap to place. M4 places with the INTERACT button (crosshair aim, hold ATTACK to break) | Tap-on-block conflicts with camera drag on a phone; this is the lead developer's reason only | **PENDING** (owner will choose INTERACT button or tap-on-block). NOT approved. No placement code changes until he decides |

Nothing else differs from the GDD as of this entry. Any new deviation is added here BEFORE the code is merged.
