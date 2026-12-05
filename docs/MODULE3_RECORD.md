# Module 3 record: Voxel terrain (internal, not delivered to the owner)

Version 0.3.0 (versionCode 3). Format follows GDD 18.3.

## Changelog
- scripts/world/terrain_gen.gd: seeded island (seed 20261205), noise only, so the same seed gives the same island. Peak 280 at (-844, 20). About 40% land. Spawn on the west beach.
- scripts/world/chunk_mesher.gd: 16x16 columns, greedy runs along X on top faces, side faces only where a neighbour is lower, vertex colors, collision faces.
- scripts/world/terrain_world.gd: worker-thread meshing, chunk streaming around the player, near radius 6 chunks with collision, view radius 14 chunks without collision beyond near.
- scenes/world/m3_island.tscn is the main scene. Ocean is one WaterZone.
- Player: walk speed 2.0 blocks/s (was 3.5), sprint 3.2, crouch/swim/wade 1.0. One-block auto-step added.

- Water tint made more opaque (placeholder, real visuals in M10).

## Decisions
- Walk speed 2.0 chosen for GDD 2.2 crossing time (25-35 min). Centre line land path is about 2966 blocks (3D), 24.7 min flat at 2.0 b/s; slopes slow the player, so real routes are longer.
- Peak set to 280 per GDD 2.2.
- Island land spans about 2100 blocks across the centre; the 3072 figure is the playable area including shore and shallows.

## Tests (Linux headless and software rendering)
- tests/test_m2.gd: 58/58 pass (thresholds now follow Player.WALK_SPEED).
- tests/test_m3.gd: terrain determinism, peak, land fraction, mesh winding, collision face count, worst chunk 1343 quads (~0.8 ms), streaming load/unload.
- tests/test_m3_walk.gd: player walks over the real terrain with collision.
- tests/m3_showcase.tscn: scripted clip and screenshots (software Vulkan).

## NOT proven
- No real device or emulator. Frame rate on a phone is unknown. Software rendering says nothing about performance.
- No textures yet (vertex colors). Poly Haven pack received, to be applied later.
- Caves, regions, biomes, trees, LOD meshes beyond the view radius: later modules.
- Terrain edits (digging, placing) are not in M3.

## Known issues
- Mountain sides have 2-4 block cliffs in places (4% of steps are above 1 block).
- themed_icon.xml warning in manifest, still open.
- Swim camera looks wrong on the sea floor in the clip (placeholder water).

## Export confirmation
See release v0.3.0 (APK + sha256, arm64-v8a and armeabi-v7a, same signing cert as v0.1.0).
