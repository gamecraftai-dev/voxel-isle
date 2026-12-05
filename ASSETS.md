# ASSETS.md: License Registry (GDD Section 21)

Rule: no asset enters the project until its license is confirmed on the source page.
Accepted: CC0, CC-BY (with attribution), SIL OFL (fonts), original work.
Excluded: CC-BY-NC, CC-BY-SA when it forces copyleft on the game, any "free for personal use" license.

Each entry records: asset name, source URL, author, license, license URL, download date, file size, where used.

## Game assets

None yet. Module 1 ships no external art, audio, fonts or models. The test scene uses only built-in
Godot controls and text from `translations/strings.csv` (original work, written for this project).

| Asset | Source URL | Author | License | License URL | Downloaded | Size | Used in |
|---|---|---|---|---|---|---|---|
| (empty) | | | | | | | |

## Original work

| Item | Author | License | Used in |
|---|---|---|---|
| translations/strings.csv (EN/AR UI strings) | GameCraft AI | Original, project-owned | test scene |
| scenes/test_scene.tscn, scripts/test_scene.gd | GameCraft AI | Original, project-owned | test scene |

## Engine and build tools (not game assets; listed for transparency)

The engine is linked into the APK, so its license text and Godot's third-party notices must appear on the credits screen (Module 13/14).

| Component | Source URL | Author | License | License URL | Downloaded | Size | Used in |
|---|---|---|---|---|---|---|---|
| Godot Engine 4.7.2-stable (export template android_release.apk, libgodot_android.so) | https://github.com/godotengine/godot/releases/tag/4.7.2-stable | Godot Engine contributors | MIT (plus bundled third-party notices) | https://github.com/godotengine/godot/blob/4.7.2-stable/LICENSE.txt | 2026-12-05 | 1.28 GB templates download, about 52 MB in APK | whole game |
| Godot third-party notices | https://github.com/godotengine/godot/blob/4.7.2-stable/COPYRIGHT.txt | various | various (see file) | same URL | 2026-12-05 | n/a | credits screen |

Build-only tools, not shipped in the APK: Temurin JDK 17 (GPLv2 + Classpath Exception), Android SDK command-line tools, build-tools 35.0.1, platform 35, NDK r28b (not used for the build, installed with the SDK).

## Pre-release review (Section 21.3)
Owner reviews this file once before each public release and confirms every license is still valid.

## Update log
- 2026-12-05, Module 1: file created. Engine entries added. No game assets.
