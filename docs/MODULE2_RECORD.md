# Module 2 record: player controller, camera, touch controls (internal, GDD 18.3 format)

Status: built and self-tested on Linux (headless + software Vulkan). NOT tested on a real Android device. Not delivered to the owner (owner's rule: nothing until the whole game is done).

## Files created or changed
- scripts/core/input_state.gd (shared input, keyboard fallback)
- scripts/player/player.gd, humanoid_model.gd, camera_rig.gd
- scripts/ui/touch_layout.gd, touch_controls.gd
- scripts/world/water_zone.gd, m2_arena.gd, scenes/world/m2_arena.tscn (test arena; replaced by terrain in Module 3)
- tests/test_m2.gd (58 checks), tests/m2_playthrough.gd/.tscn (screenshot run)
- translations/strings.csv (5 button labels, EN/AR), project.godot (main scene, version 0.2.0), export_presets.cfg (version code 2, excludes tests/docs)

## Changelog
Added: walk 3.5 blocks/s, sprint 1.6x (drains stamina 15/s), crouch (toggle, half height, 0.5x speed, cannot stand under a ceiling), one jump (about 1.37 blocks), terminal velocity 45, swim 0.5x with buoyancy, dive (hold crouch), rise (hold jump), wade in shallow water (under 2 blocks) at 0.5x, hop out of deep water onto a ledge, third-person camera with collision pull-in, pinch zoom 2 to 14 blocks, first-person mode, sensitivity 1 to 10, optional smoothing, multi-touch joystick (fixed or floating), look drag, action cluster (attack, jump, sprint, interact, crouch), left-handed mirror layout, button and joystick scale, `landed(fall_distance)` signal for Module 5 fall damage.
Fixed: none. Removed: none.

## Decisions to record
- Walk speed 3.5 blocks/s is a placeholder. Module 3 measures real island crossing time (GDD 2.2: 25 to 35 min) and tunes it.
- Sprint drain 15/s and swim drain 3/s are my choices (GDD says only "drains stamina" and "slowly"). Stamina regen 12/s with 1 s delay is from the GDD (4.2, 9.5). Module 5 takes over the stat system.
- Deep water = water column at least 2 blocks deep (GDD 5.9), measured from the surface to the floor under the player.
- Player model is a placeholder blocky humanoid built from boxes (original). The Quaternius base model arrives with the animation work (animations are listed under Module 2 only in 4.4 as the full list; AnimationPlayer clips are not built yet: see known issues).
- Not in this module (belongs later): climb, glide, ride, stats and HUD, oxygen, fall damage, underwater fog.

## What was proven (Linux, Godot 4.7.2, headless physics)
58 of 58 checks pass: speeds, jump height, no double jump, 1-block step jumpable and 2-block wall not, crouch tunnel, stand-up blocked by ceiling, terminal velocity, swim/dive/rise/wade/hop-out, stamina drain and regen, camera yaw-relative movement, zoom clamps, collision pull-in, first-person, sensitivity, 4-finger multi-touch (joystick + attack + jump + sprint), dead zone, look vs button drags, pinch, floating joystick, layout (no overlap, on screen, 4 aspect ratios, both hands, 3 scales), mirror. Screenshots of the real render under llvmpipe: /tmp/shots/m2 (walk, sprint, jump, swim, dive, crouch).

## What was NOT proven
Real touchscreen hardware, a real phone GPU, real frame rate, the 32-bit ARM runtime, haptics, device notch/safe areas. Emulator is not possible in the build sandbox (no KVM).

## Known issues
- No animation clips yet (the placeholder model slides). Idle/walk/etc. animations are still to do and will use the Quaternius base.
- Underwater view has no fog and the water box is not visible from inside (Module 10 water visuals).
- Arabic button labels use the default font until Module 13.
- Manifest warning: res/mipmap-anydpi-v26/themed_icon.xml missing (default icon). Fix with a proper launcher icon later.
