# Changelog (GDD Section 0.5 / 24)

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
- Fixed (GDD 17, issue I-1): render distance 2-6 with far LOD; draw calls 220 to 122 (Linux probe).
- Approval status of every deviation: see docs/CHANGE_REQUESTS.md. No new deviations in this list.
