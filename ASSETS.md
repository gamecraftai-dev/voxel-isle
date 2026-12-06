# ASSETS.md: License Registry (GDD Section 21)

Rule: no asset enters the project until its license is confirmed on the source page.
Accepted: CC0, CC-BY (with attribution), SIL OFL (fonts), original work.
Excluded: CC-BY-NC, CC-BY-SA when it forces copyleft on the game, any "free for personal use" license.

Each entry records: asset name, source URL, author, license, license URL, download date, file size, where used.

## Game assets (current, build v0.4.1)
Assets that ship in the project folder `assets/`. Full per-asset entries (GDD 21.2 fields) are in "Module 4 additions" below. The 10 Poly Haven source JPGs are merged into one atlas by tools/assets/build_atlas.py; only the atlas ships.

| Asset | Source URL | Author | License | License URL | Downloaded | Size | Used in |
|---|---|---|---|---|---|---|---|
| assets/textures/atlas.png (merged from 10 Poly Haven textures: rock_boulder_dry, rocky_terrain, aerial_beach_01, sand_01, brown_mud, mud_cracked_dry_03, bark_brown_02, aerial_grass_rock, forest_floor, snow_01) | https://polyhaven.com/textures | various Poly Haven artists (see entries below) | CC0 1.0 | https://polyhaven.com/license | 2026-12-05 | 354,009 bytes | terrain shader |
| assets/models/tools/axe01.gltf (+ axe01_matsimple.png) | https://opengameart.org/content/low-poly-tools | Squareish Design | CC0 1.0 | https://creativecommons.org/publicdomain/zero/1.0/ | 2026-12-05 | 20,648 bytes | held axe |
| assets/models/tools/hammer01.gltf (+ hammer01_matsimple.png) | https://opengameart.org/content/low-poly-tools | Squareish Design | CC0 1.0 | https://creativecommons.org/publicdomain/zero/1.0/ | 2026-12-05 | 18,326 bytes | not used yet |

Total of shipped asset content files (excluding Godot .import and .uid files): 393,699 bytes (384.5 KB), including the original shader below.

## Original work

| Item | Author | License | Used in |
|---|---|---|---|
| translations/strings.csv (EN/AR UI strings) | GameCraft AI | Original, project-owned | test scene |
| scenes/test_scene.tscn, scripts/test_scene.gd | GameCraft AI | Original, project-owned | test scene |
| assets/shaders/terrain_atlas.gdshader (716 bytes) | GameCraft AI | Original, project-owned | terrain atlas material |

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
- 2026-12-06: added ual_standard.glb (CC0 animation library) for the player rig.
- 2026-12-05, Module 1: file created. Engine entries added. No game assets.
- 2026-12-06, Module 4: atlas, axe and hammer models, terrain shader added. Corrected 2026-12-06: the Game assets section still said "None yet"; it now lists the shipped assets and sizes.

# Module 4 additions (2026-12-06)

## ual_standard.glb (Universal Animation Library Standard, animations, category: character animation)
- Author: Quaternius. License: CC0. Source: https://opengameart.org/content/universal-animation-library (also https://quaternius.com/packs/universalanimationlibrary.html). Downloaded 2026-12-05, file AnimationLibrary_Godot_Standard.glb, 6,671,104 bytes.
- Use: 46 animations on a 53-bone humanoid rig. Only the animation data is used; the library's smooth mannequin mesh is hidden and blocky box parts are attached to the bones (scripts/player/rigged_humanoid.gd). Added in M5, Linux-checked only.
- Size note: adds 6.6 MB to the project, not yet measured in the APK.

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

## sea_loop.ogg (sea ambience, category: audio)
- Source: https://opengameart.org/content/beach-ocean-waves (extracted from https://www.freesound.org/people/jasinski/sounds/18363/). Author: jasinski (submitted by qubodup). License: CC0 (stated on the source page). Downloaded 2026-12-06: wave_01 to wave_04 .flac, joined with crossfades and converted to OGG Vorbis (assets/audio/sea_loop.ogg, 81,808 bytes, 6.3 s loop, faded ends). Used by scripts/world/sea_audio.gd. Linux-checked only, not heard on a device.
- Considered, not yet downloaded: Quaternius Universal Base Characters (CC0 on https://quaternius.itch.io/universal-base-characters, checked 2026-12-06; Standard zip is 122 MB, so only the meshes needed would be extracted).
- 2026-12-06: water_surface.gdshader (original work, GameCraft AI): sky-tinted fresnel and sun glints on the sea. Linux-checked only.
- 2026-12-06: sky.gdshader (original work, GameCraft AI): gradient sky, sun disc and noise clouds.

- assets/textures/channel_logo.png: GameCraft AI channel logo, supplied by the owner (2026-12-06, 320px profile logo, circle-masked, scaled to 256x256). Used on the character chest. Owner's own material.

## wind_loop.ogg (wind ambience, category: audio)
- Source: https://opengameart.org/content/wind-whoosh-loop. Author: SketchMan3. License: CC0 (stated on the source page, checked 2026-12-06). File "wind woosh loop.ogg" re-encoded to mono 32 kHz OGG Vorbis (assets/audio/wind_loop.ogg). Used by scripts/world/ambient_audio.gd.

## forest_loop.ogg (forest ambience with birds, category: audio)
- Source: https://opengameart.org/content/forest-ambience. Author: TinyWorlds. License: CC0 (stated on the source page, checked 2026-12-06). Forest_Ambience.mp3 converted to mono 32 kHz OGG Vorbis (assets/audio/forest_loop.ogg, 329 KB). Used by scripts/world/ambient_audio.gd.

## step_*.ogg (footsteps, category: audio)
- Source: https://opengameart.org/content/fantozzis-footsteps-grasssand-stone (originals by Fantozzi on freesound.org, pack 10338). License: CC0 (stated on the source page, checked 2026-12-06). Ten of the twelve single steps (sand L/R 1-3, stone L/R 1-2) converted to mono 32 kHz OGG Vorbis in assets/audio/. Used by scripts/world/ambient_audio.gd. The pack has sand and stone only; grass and dirt reuse the sand steps at lower pitch.

| Player look (2026-12-06) | Owner-supplied reference image (design reference only, supplied by the owner in chat 2026-12-06, file image-585f7533.jpg, not included in the repo or packs) | Rebuilt with own box geometry in scripts/player/rigged_humanoid.gd. No texture or pixel copied. The reference resembles a character from an existing show: the owner has asked for it as his personal build. Flagged to Main: publishing a recognisable third-party character needs the owner's own decision (GDD forbids third-party copyrighted material). |
