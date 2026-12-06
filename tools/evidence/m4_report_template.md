# MODULE 4 REPORT: Building and creative loop (GDD 18.2 Module 4)
Date: {{DATE}}. Build under test: v0.4.0 (versionCode 4, signed internal QA build, APK SHA-256 608998961d4b63d9c6af183716be0192323c695c8235704bd806ff5def615daf; the APK is not in this pack). This report does not call the module approved. Only the owner can do that.

## 1. Visual evidence
Files are in media/screenshots and media/videos. Names that contain "GalaxyS23" or "-device" are REAL DEVICE (QA, Samsung Galaxy S23, Android 15, TestMu cloud lab). All other media are Linux software-render (llvmpipe), which is not a phone.
- Main loop on device (40 s): launch, textured terrain, hold to break, block into hotbar, slot select.
- Edge case on device (32 s): shoreline approach and water edge. WEAK: it shows a wade, not a swim. Re-shoot planned in QA session 3; this clip stays in the pack.
- Linux clips: break and place, walk/sprint/jump, walk into the sea.
Place on device: QA tapped INTERACT and the hotbar state is consistent with placement, but no isolated placed-block frame exists. The Linux clip and the headless test show placement.

## 2. Feature status by GDD section (DONE / PARTIAL / NOT STARTED; DONE only with device evidence, otherwise DONE (Linux) or PARTIAL)
| GDD | Item | Status | Evidence |
|---|---|---|---|
| 2.1 / 7.8 | Landscape launch | DONE | QA device: launches directly in landscape |
| 11.5 | Terrain edits saved per chunk | DONE (Linux) | headless save/load test; not exercised on device |
| 11.5 | Floating placed blocks collapse after 0.5 s | DONE (Linux) | headless timing test; natural terrain does not collapse, collapsed blocks leave no drops |
| 11.1 | Render distance 2-6 and far LOD | PARTIAL | Code and Linux draw-call numbers (peak {{DC}}, still over the 150 budget). No Settings screen yet (Module 13) and no tier mapping |
| 11.3 | Block types | PARTIAL | 13 of the list exist (natural: grass, dirt, stone, sand, gravel, snow, clay; crafted: plank, stone brick, glass, sandstone; log, leaves). Ore, other natural, decorative: NOT STARTED |
| 11.4 | Texture atlas | DONE | QA device: textures render on the Mobile renderer, not black or pink. 512x512, PNG (ETC2/ASTC conversion not set up, PNG fallback in use) |
| 12.1 / 4.7 | Hold to break, collect to hotbar | DONE | QA device: progress bar, block entered the hotbar |
| 12.1 | Place a block | PARTIAL | Linux evidence; no isolated device frame. GDD 12.1 says "tap to place": M4 uses the INTERACT button instead (see section 8) |
| 11.3 | 8-slot hotbar with tap select | DONE | QA device: slot 2 highlighted after tap |
| 8.2 | Tool visual | PARTIAL | Placeholder axe in hand, swings while breaking (device). No tool tiers yet |
| 11.3 | Build mode ghost preview | DONE (Linux) | Linux frame; not isolated on device |
| 5.9 | Water | PARTIAL | Placeholder tint; wade seen on device, no swim frame |
| 17 | Performance | PARTIAL | Linux numbers only (section 4). No phone numbers |

## 3. Errors and warnings log
{{ERRS}}

## 4. Performance (labeled)
LINUX SOFTWARE-RENDER NUMBERS, NOT A PHONE AND NOT AN EMULATOR. Raw per-second samples are in performance/.
- {{SECS}} s walk, 960x540, average {{AVG}} FPS, minimum {{MIN}} FPS.
- Peak engine memory {{MEM}} MB.
- Peak draw calls {{DC}} (GDD 17 budget: under 150 on mid-range). This is OVER the budget (issue I-1, still open). It was 220 in Module 3. FPS in the same Linux setup rose from 11.2 (M3 run) to {{AVG}}; both are software-render figures.
- Real device: no FPS or memory numbers exist (lab capture is 10 fps, no meter).

## 5. Testing coverage
See testing/testing.md and testing/QA_ADDENDUM_M4.md. Headless: edit layer, voxel mesher, save/load, ray, hotbar, break/place, collapse, plus the Module 2 and 3 suites. Device: QA session of 2 min 26 s.
Not covered: Arabic locale on device, 30-minute soak, swim on device, phone FPS.

## 6. Issues
| ID | Severity | State | Description |
|---|---|---|---|
| I-1 | Major | OPEN, improved but over budget | Draw calls peak {{DC}} over the 5-minute Linux walk (budget under 150). Module 3 peak was 220. A 60-second probe earlier showed 122, but the full 5-minute run is the number that counts. Next step: larger far LOD tiles. Not verified on a phone |
| I-2 | Major | Fixed, verified on device | Landscape launch |
| I-3 | Minor | Open | 4% of terrain steps are higher than 1 block |
| I-4 | Minor | Open | Water is a placeholder tint (Module 10) |
| I-5 | Minor | Open | Manifest warning: themed_icon.xml missing |
| I-6 | Minor | Closed for near terrain | Near terrain is textured. Far LOD tiles stay flat colors |
| I-7 | Minor | Open | In third person the crosshair sits on the character. The ray starts at the head and hits ahead, so aiming works, but it looks odd |
| I-8 | Minor | Open | Collapsed blocks vanish with no drop |
| I-9 | Minor | Open | Water edge-case device footage is weak |
| I-10 | Minor | Open, new | Real-device clip and screenshots show thin coloured stripes at the water edge on the left (likely the placeholder water box against the sea floor, z-fighting or banding). Not seen in the Linux frames. To investigate in Module 10 or earlier |
Blocking issues: 0.

## 7. Asset changes and licenses
See assets/ASSETS.md and assets/asset_note.md. New: texture atlas built from 10 CC0 Poly Haven textures, axe and hammer models (Squareish Design, CC0), the terrain shader (own work).

## 8. Scope changes
No new deviations from the GDD in this module beyond those already owner-approved (see changes/CHANGE-REQUESTS.md: CR-01 to CR-05, all OWNER-APPROVED). One design choice to flag: GDD 12.1 says place with a tap and break with a hold; M4 uses the on-screen INTERACT button to place and ATTACK hold to break. If you want tap-on-block placing, say so. It is a PENDING question, not a recorded change request, until the owner answers.

## 9. Next module plan (Module 5)
Survival stats (health, hunger, thirst per GDD), HUD, and animation of the player with the Universal Animation Library (check the rig fits, state plainly if it does not). Integration test of Modules 4 and 5 after that, with the same pack format.

## QA addendum for Module 4 (as received, unedited)
{{QA}}
