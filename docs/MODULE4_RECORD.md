# Module 4 record (internal, GDD 18.3 style)
Date: 2026-12-06. Build v0.4.0 (code 4). Delivery pack: VOXEL-ISLE_DELIVERY_MODULE-04_2026-12-06.zip (sent to the PM; the owner has not approved anything).
## Built
- scripts/world/block_edits.gd: per-chunk edit dictionary, save/load one file per chunk (user://edits).
- scripts/world/edit_mesher.gd: voxel mesher used for chunks whose 3x3 region holds edits.
- scripts/world/terrain_world.gd: edit_block() with no-flicker rebuild queue, atlas shader material, LOD material split.
- scripts/world/block_interaction.gd: voxel ray, hold to break, place, ghost box, floating-block collapse (0.5 s, placed blocks only).
- scripts/world/hotbar.gd, scripts/ui/hotbar_ui.gd: 8 slots with stacks.
- scripts/player/held_tool.gd: axe visual (Low Poly Tools, CC0).
- assets/textures/atlas.png (tools/assets/build_atlas.py), assets/shaders/terrain_atlas.gdshader.
- 7 new block ids; chunk mesher writes UVs and tile index in vertex alpha.
## Decisions
- Placing uses the INTERACT button. GDD 12.1 says tap. Recorded as CR-08, PENDING the owner. Not a team decision.
- Collapsed blocks are removed with no drop.
- Hotbar starts with a starter kit for testing. Remove when inventory (later module) exists.
## Known issues
I-1 draw calls peak 169 (5-min Linux run, budget 150). I-7 crosshair on character in third person. I-8 no drops. I-10 stripes at water edge on device.
## Tests
tests/test_m4_edits.gd (19), tests/test_m4_interact.gd (20), tests/test_m3.gd, tests/test_m2.gd (58). All pass on Linux headless.
