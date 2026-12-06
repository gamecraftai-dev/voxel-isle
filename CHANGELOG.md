# Changelog (GDD Section 0.5 / 24)

## 0.5.0, Modules 5 and 6 (in progress), 2026-12-06
M5: survival stats, HUD, death screen, injuries logic, Lost Pack, rigged animated player (UAL, CC0), collision fix for far-built columns. M6 so far: item database, 36-slot inventory, consumables, recipes, crafting queue, inventory/crafting screen. Linux checks only; v0.5.0 APK does not yet contain the M6 work.

## 0.2.0, Module 2, 2026-12-05
Player controller, camera, multi-touch controls, water movement. See docs/MODULE2_RECORD.md. Self-tested on Linux only.

## 0.1.0, Module 1, 2026-12-05
### Added
- Godot 4.7.2-stable project, Mobile renderer, GDScript 2.0, landscape.
- Blank test scene showing engine version, renderer, CPU architecture, locale, with an EN/AR switch button.
- Translation file `translations/strings.csv` (en, ar). No hardcoded UI strings.
- Android export preset: arm64-v8a + armeabi-v7a only, signed release APK, no INTERNET permission.
- `tools/build_android.sh`, `ASSETS.md`, `docs/MODULE1_DECISIONS.md`, GDD copy in `docs/`.
### Fixed
- Nothing (first module).
### Removed
- Nothing.

## Module 4 (in progress, 2026-12-06)
- Added (GDD 11.5): per-chunk block edit layer, saved one file per chunk; voxel mesher for edited chunks.
- Added (GDD 11.3): 7 block types (clay, log, leaves, plank, stone brick, glass, sandstone).
- Added (GDD 11.4): 512x512 texture atlas from CC0 Poly Haven textures, atlas shader.
- Added (GDD 11.5): floating placed blocks collapse after 0.5 s.
- Added: hold-to-break, interact-to-place, ghost box, 8-slot hotbar, held axe visual (GDD 8.2).
- Issue I-1 (GDD 17 draw-call budget) is still OPEN. Render distance 2-6 with far LOD was added. The 5-minute Linux run peaked at 169 draw calls, over the 150 budget (M3: 220). An earlier 122 came from a 60-second probe and is not the result. Correction made 2026-12-06 at the owner's request.
- Approval status of every deviation: see docs/CHANGE_REQUESTS.md. CR-08 (placement method vs GDD 12.1) is PENDING the owner's decision.

## 0.4.1 (Module 4 correction build, 2026-12-06)
- Water (issue I-10, coloured stripes at the water edge on device): probable cause is the sea box top face at y=0 sharing a plane with terrain top faces at y=0 (z-fighting). The water mesh top now sits 0.05 below y=0. Swim logic is unchanged. NOT yet verified on device.
- Far LOD tile size 128 to 256 to cut draw calls (I-1). The 5-minute Linux run peaked at 106 (software render, not a phone). I-1 stays OPEN until a device measurement exists.
- Documents corrected: five quality tiers (CR-06), owner confirmations, placement CR-08 pending.

## Module 5 (in progress, 2026-12-06)
- Added (GDD 4.2, 9.1-9.5, 5.9): SurvivalStats (health, hunger, thirst, warmth, fear, oxygen), SurvivalController, top-left HUD bars (oxygen only underwater), death screen with Respawn (GDD 4.5). Stamina stays in the player; Fear 80+ blocks its regen.
- Warmth and Fear targets are neutral for now (no day/night, regions or creatures yet). Cause-of-death ledger line and tip are placeholder original text.
- Tests: tests/test_m5_stats.gd (13), tests/test_m5_wire.gd (5). Linux only, nothing DONE on device.
- Not started in M5: food and drink items (Module 6), bleeding and injuries (9.6), weather, Lost Pack on death (4.5).
- Claude review fixes (see docs/CLAUDE_REVIEW_M4.md): requeue of dropped chunk/LOD jobs, edits during a chunk build, collapse support re-check, atomic chunk saves, player-width placement check, stale-result drop, 4 ms mesh-apply budget, LOD floori. Edit save/load is now wired into the game (it was not before; earlier M4 reports overstated it). Not tested on a device.
