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

# Module 4 additions (2026-12-06)

## rock_boulder_dry (Poly Haven texture, diffuse 1k JPG, category: stone)
- Source: https://polyhaven.com/a/rock_boulder_dry  (file: https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/rock_boulder_dry/rock_boulder_dry_diff_1k.jpg)
- Author: Dimitrios Savva, Rico Cilliers
- License: CC0 1.0
- License URL: https://polyhaven.com/license (CC0: https://creativecommons.org/publicdomain/zero/1.0/)
- Downloaded: 2026-12-05
- Size: 839 KB
- Used in: assets/textures/atlas.png (4x4 tiles of 128 px, 512x512 PNG), tile for stone and stone brick. Built by tools/assets/build_atlas.py; plank, stone brick and glass lines or tint are drawn on top. Imported with PNG (ETC2/ASTC on Android export).

## rocky_terrain (Poly Haven texture, diffuse 1k JPG, category: stone)
- Source: https://polyhaven.com/a/rocky_terrain  (file: https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/rocky_terrain/rocky_terrain_diff_1k.jpg)
- Author: Amal Kumar
- License: CC0 1.0
- License URL: https://polyhaven.com/license (CC0: https://creativecommons.org/publicdomain/zero/1.0/)
- Downloaded: 2026-12-05
- Size: 883 KB
- Used in: assets/textures/atlas.png (4x4 tiles of 128 px, 512x512 PNG), tile for gravel. Built by tools/assets/build_atlas.py; plank, stone brick and glass lines or tint are drawn on top. Imported with PNG (ETC2/ASTC on Android export).

## aerial_beach_01 (Poly Haven texture, diffuse 1k JPG, category: sand)
- Source: https://polyhaven.com/a/aerial_beach_01  (file: https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/aerial_beach_01/aerial_beach_01_diff_1k.jpg)
- Author: Rob Tuytel
- License: CC0 1.0
- License URL: https://polyhaven.com/license (CC0: https://creativecommons.org/publicdomain/zero/1.0/)
- Downloaded: 2026-12-05
- Size: 112 KB
- Used in: assets/textures/atlas.png (4x4 tiles of 128 px, 512x512 PNG), tile for sandstone. Built by tools/assets/build_atlas.py; plank, stone brick and glass lines or tint are drawn on top. Imported with PNG (ETC2/ASTC on Android export).

## sand_01 (Poly Haven texture, diffuse 1k JPG, category: sand)
- Source: https://polyhaven.com/a/sand_01  (file: https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/sand_01/sand_01_diff_1k.jpg)
- Author: Rob Tuytel
- License: CC0 1.0
- License URL: https://polyhaven.com/license (CC0: https://creativecommons.org/publicdomain/zero/1.0/)
- Downloaded: 2026-12-05
- Size: 473 KB
- Used in: assets/textures/atlas.png (4x4 tiles of 128 px, 512x512 PNG), tile for sand. Built by tools/assets/build_atlas.py; plank, stone brick and glass lines or tint are drawn on top. Imported with PNG (ETC2/ASTC on Android export).

## brown_mud (Poly Haven texture, diffuse 1k JPG, category: mud)
- Source: https://polyhaven.com/a/brown_mud  (file: https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/brown_mud/brown_mud_diff_1k.jpg)
- Author: Rob Tuytel
- License: CC0 1.0
- License URL: https://polyhaven.com/license (CC0: https://creativecommons.org/publicdomain/zero/1.0/)
- Downloaded: 2026-12-05
- Size: 490 KB
- Used in: assets/textures/atlas.png (4x4 tiles of 128 px, 512x512 PNG), tile for dirt. Built by tools/assets/build_atlas.py; plank, stone brick and glass lines or tint are drawn on top. Imported with PNG (ETC2/ASTC on Android export).

## mud_cracked_dry_03 (Poly Haven texture, diffuse 1k JPG, category: mud)
- Source: https://polyhaven.com/a/mud_cracked_dry_03  (file: https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/mud_cracked_dry_03/mud_cracked_dry_03_diff_1k.jpg)
- Author: Dario Barresi, Dimitrios Savva
- License: CC0 1.0
- License URL: https://polyhaven.com/license (CC0: https://creativecommons.org/publicdomain/zero/1.0/)
- Downloaded: 2026-12-05
- Size: 952 KB
- Used in: assets/textures/atlas.png (4x4 tiles of 128 px, 512x512 PNG), tile for clay. Built by tools/assets/build_atlas.py; plank, stone brick and glass lines or tint are drawn on top. Imported with PNG (ETC2/ASTC on Android export).

## bark_brown_02 (Poly Haven texture, diffuse 1k JPG, category: bark)
- Source: https://polyhaven.com/a/bark_brown_02  (file: https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/bark_brown_02/bark_brown_02_diff_1k.jpg)
- Author: Rob Tuytel
- License: CC0 1.0
- License URL: https://polyhaven.com/license (CC0: https://creativecommons.org/publicdomain/zero/1.0/)
- Downloaded: 2026-12-05
- Size: 644 KB
- Used in: assets/textures/atlas.png (4x4 tiles of 128 px, 512x512 PNG), tile for log and plank. Built by tools/assets/build_atlas.py; plank, stone brick and glass lines or tint are drawn on top. Imported with PNG (ETC2/ASTC on Android export).

## aerial_grass_rock (Poly Haven texture, diffuse 1k JPG, category: grass)
- Source: https://polyhaven.com/a/aerial_grass_rock  (file: https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/aerial_grass_rock/aerial_grass_rock_diff_1k.jpg)
- Author: Rob Tuytel
- License: CC0 1.0
- License URL: https://polyhaven.com/license (CC0: https://creativecommons.org/publicdomain/zero/1.0/)
- Downloaded: 2026-12-05
- Size: 651 KB
- Used in: assets/textures/atlas.png (4x4 tiles of 128 px, 512x512 PNG), tile for grass. Built by tools/assets/build_atlas.py; plank, stone brick and glass lines or tint are drawn on top. Imported with PNG (ETC2/ASTC on Android export).

## forest_floor (Poly Haven texture, diffuse 1k JPG, category: grass)
- Source: https://polyhaven.com/a/forest_floor  (file: https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/forest_floor/forest_floor_diff_1k.jpg)
- Author: eye-candy.xyz
- License: CC0 1.0
- License URL: https://polyhaven.com/license (CC0: https://creativecommons.org/publicdomain/zero/1.0/)
- Downloaded: 2026-12-05
- Size: 1298 KB
- Used in: assets/textures/atlas.png (4x4 tiles of 128 px, 512x512 PNG), tile for leaves. Built by tools/assets/build_atlas.py; plank, stone brick and glass lines or tint are drawn on top. Imported with PNG (ETC2/ASTC on Android export).

## snow_01 (Poly Haven texture, diffuse 1k JPG, category: snow)
- Source: https://polyhaven.com/a/snow_01  (file: https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/snow_01/snow_01_diff_1k.jpg)
- Author: Rob Tuytel
- License: CC0 1.0
- License URL: https://polyhaven.com/license (CC0: https://creativecommons.org/publicdomain/zero/1.0/)
- Downloaded: 2026-12-05
- Size: 347 KB
- Used in: assets/textures/atlas.png (4x4 tiles of 128 px, 512x512 PNG), tile for snow. Built by tools/assets/build_atlas.py; plank, stone brick and glass lines or tint are drawn on top. Imported with PNG (ETC2/ASTC on Android export).

## Low Poly Tools: axe01.gltf, hammer01.gltf (Squareish Design)
- Source: https://opengameart.org/content/low-poly-tools
- Author: Squareish Design (squareishdesign.com), per the pack licence file
- License: CC0 1.0
- License URL: https://creativecommons.org/publicdomain/zero/1.0/
- Downloaded: 2026-12-05
- Size: 2 files, about 40 KB (embedded glTF)
- Used in: assets/models/tools/axe01.gltf held in the player's hand (scripts/player/held_tool.gd). hammer01.gltf is copied for the later pickaxe visual and is not used yet. Imported as a Godot scene (GDD 17.5).
