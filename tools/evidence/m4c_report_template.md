# MODULE 4 REPORT (CORRECTED): Building and creative loop (GDD 18.2 Module 4)
Date: {{DATE}}. This report replaces the report in VOXEL-ISLE_DELIVERY_MODULE-04_2026-12-06.zip, which had errors the owner listed. Module 4 is NOT APPROVED. Only the owner can approve it.
Builds: v0.4.0 (versionCode 4, APK SHA-256 608998961d4b63d9c6af183716be0192323c695c8235704bd806ff5def615daf) and the correction build v0.4.1 (versionCode 5, APK SHA-256 f36d7837e32387ffc0469a1a56dffa6235852f9e41016a6cb55a7f9314bf00ee). No APK is in this pack.
v0.4.1 changes: water top lowered 0.05 blocks (I-10 attempt), far LOD tile 128 to 256 (I-1 attempt), documents corrected. No placement or gameplay change.

## 0. What was corrected (owner directive items)
| Item | Done |
|---|---|
| 1.1-1.4 owner confirmations | Recorded in changes/CHANGE-REQUESTS.md (CR-01, CR-03, CR-05, CR-07), dated 2026-12-06, his word "approved" |
| 2.1 five quality tiers | CR-06 and Amendment A1 corrected: Low, Normal, Medium, High, Ultra. There is NO settings screen in the code yet, so nothing in the game shows tiers. Documents only |
| 2.2 I-1 status | CHANGELOG corrected: not fixed. 5-minute run peaked at 169. 122 was a 60 s probe |
| 2.3 video duration | The device edge clip is 17.5 s of video. The 32 s figure was the container length (an audio track ran longer). Corrected here, in the README and in the QA correction note. Nothing was shortened |
| 2.4 placement | CR-08, PENDING, not approved. No placement code was changed |
| 2.5 water stripes I-10 | Investigated, see section 6 |
| 2.6 Godot device log | NOT obtained, see section 3 |
| 2.7 testing coverage | Section 5 |
| 2.8 reclassification | Section 2 |
| 3.5 ASSETS.md | Full current copy. The old "None yet" game-assets section was wrong and is fixed. asset_note.md is generated from the same file list and totals |

## 1. Visual evidence
Names with "device" are REAL DEVICE (QA, Samsung Galaxy S23, Android 15, TestMu cloud lab, Mobile renderer). Names with "linux" are Linux software-render (llvmpipe), not a phone. Each file's caption bar names device or renderer and build.
Real device, v0.4.0 (QA session 2): main loop 40 s; edge clip 17.5 s (wade only, weak); 4 screenshots.
Real device, v0.4.1 (QA session 4, test RMAL-AND-3469274-1796527065943680529UYF): placed-block screenshot with the INTERACT button visible; break/place sequence video 25 s; water-edge frame at distance; shoreline path frame.
Placed block on device (requirement 3.1): in the 25 s clip the hotbar plank slot goes from 10 to 9 and a plank-textured block appears inside the ghost box beside the character; the still shows the count at 8 after two placements. The blocks are small in frame and partly behind the character and ghost box. This is the best device evidence so far.
Linux: break and place, walk/sprint/jump, walk into the sea (v0.4.0).
NOT obtained: swim video of 30 s or more (requirement 3.2), Arabic locale screenshot (3.4), stripe close-up. Section 7.

## 2. Feature status by GDD section (DONE only with device evidence; otherwise DONE (Linux) or PARTIAL)
| GDD | Item | Status | Evidence |
|---|---|---|---|
| 2.1 / 7.8 | Landscape launch | DONE | device v0.4.0 |
| 11.5 | Terrain edits saved per chunk | DONE (Linux) | headless save/load test |
| 11.5 | Floating placed blocks collapse after 0.5 s | DONE (Linux) | headless timing test. No drops (I-8) |
| 11.1 | Render distance 2-6 and far LOD | PARTIAL | Linux draw calls: v0.4.0 peak 169, v0.4.1 peak 106. No device numbers. No settings screen |
| 11.3 | Block types | PARTIAL | 13 exist. Ore and others NOT STARTED |
| 11.4 | Texture atlas | DONE | device: textures correct on the Mobile renderer |
| 12.1 / 4.7 | Hold to break, collect to hotbar | DONE | device |
| 12.1 / 4.7 | Place a block (INTERACT button) | DONE on device for the INTERACT method (v0.4.1 clip and still) | Method itself is CR-08, PENDING the owner |
| 11.3 | 8-slot hotbar, tap select | DONE | device |
| 8.2 | Tool visual | PARTIAL | placeholder axe, swings (device) |
| 11.3 | Build mode ghost preview | DONE on device | ghost box visible in the v0.4.1 clip |
| 5.9 | Water | PARTIAL | placeholder tint; wade seen; no swim frame |
| 17 | Performance | PARTIAL | Linux numbers only, no phone numbers |
| 11.2 | Trees | NOT STARTED in v0.4.0 and v0.4.1. No trees exist in the world, so there is no tree screenshot. Log and leaves blocks exist as placeable blocks only |

## 3. Errors and warnings log
{{ERRS}}
Godot-level device log: NOT exported. The lab's Device Logs panel is visible in QA's screenshots but shows system lines (qdgralloc, PipelineWatcher) for the whole device. QA filtered logcat for FATAL and AndroidRuntime only, which is not the same as zero errors. A full app log plus an ERROR/WARNING filter is requested for QA session 5 or the Samsung lab. Until then the real-device error count is UNKNOWN, not zero.

## 4. Performance (labeled)
LINUX SOFTWARE-RENDER NUMBERS, NOT A PHONE AND NOT AN EMULATOR. Raw per-second samples are in performance/.
| Build | Run | Avg FPS | Min FPS | Peak memory | Peak draw calls |
|---|---|---|---|---|---|
| v0.4.0 | 300 s, 960x540 | {{AVG}} | {{MIN}} | {{MEM}} MB | {{DC}} (over the 150 budget) |
| v0.4.1 | 300 s, 960x540 | {{AVG2}} | {{MIN2}} | {{MEM2}} MB | {{DC2}} (under 150 on Linux) |
Real device: no FPS or memory numbers exist (lab capture is 10 fps, no meter). None are estimated. I-1 stays OPEN until a device measure exists.

## 5. Testing coverage
Headless: edit layer, voxel mesher, save/load, ray, hotbar, break/place, collapse, Module 2 (58) and Module 3 suites.
Device (QA, TestMu): session 2 (v0.4.0, 2 min 26 s) and session 4 (v0.4.1).
NOT tested on a device: Arabic locale, swim, 30-minute soak, FPS and memory, Godot-level errors, stripe close-up, far-LOD draw calls on a phone.

## 6. Issues
| ID | Severity | State | Description |
|---|---|---|---|
| I-1 | Major | OPEN | v0.4.0 peaked at 169 draw calls in the 5-minute Linux run (budget under 150). v0.4.1 peaked at 106 on Linux. Not verified on a phone, so it stays open |
| I-2 | Major | Fixed, verified on device | Landscape launch |
| I-3 | Minor | Open | 4% of terrain steps are higher than 1 block |
| I-4 | Minor | Open | Water is a placeholder tint (Module 10) |
| I-5 | Minor | Open | Manifest warning: themed_icon.xml missing |
| I-6 | Minor | Closed for near terrain | Far LOD tiles stay flat colors |
| I-7 | Minor | Open | In third person the crosshair sits on the character |
| I-8 | Minor | Open | Collapsed blocks vanish with no drop |
| I-9 | Minor | Open | Water edge-case device footage is weak; swim not yet on device |
| I-10 | Major until shown otherwise | OPEN, fix applied, NOT verified | Thin coloured stripes at the water edge on device (v0.4.0). Likely cause: the sea box top face at y=0 shares a plane with terrain block tops at y=0 (z-fighting); the screenshot shows terrace rows of sand under translucent water. Linux llvmpipe did not show it. v0.4.1 lowers the water top by 0.05. QA's v0.4.1 frames at about 15 blocks distance show no stripes, but the close-up that showed them is not recorded, so this is NOT a fix confirmation. Affected module: M4 now, water polish in M10 |
Blocking issues: 0.

## 7. Missing items (also in README)
Swim video 30 s or more on device; stripe close-up; Arabic locale on device; Godot device log; real-device FPS and memory. Route: TestMu session 5 where possible, then Samsung Remote Test Lab (docs/DESIGN_DECISIONS.md T-01). QA reports lab drag input was blocked in session 4, so swim may need the second lab.

## 8. Scope changes
changes/CHANGE-REQUESTS.md lists CR-01 to CR-08 with status. CR-08 (placement method) is PENDING. Owner decision needed: INTERACT button or tap-on-block.

## 9. Next
Module 5 (survival stats and HUD) is in progress in code (stat logic and 13 tests only; not wired to the player, nothing DONE). The owner lifted the pause on Module 5.

## QA addendum and correction note
See testing/QA_ADDENDUM_M4.md (as received, unedited) and testing/QA_CORRECTION_NOTE.md.
