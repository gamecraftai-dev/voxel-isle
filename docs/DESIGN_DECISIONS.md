# Team decisions (brief). Placement is NOT here: it is CR-08, PENDING the owner.

## T-01 Real-device evidence route (2026-12-06)
Situation: 2 TestMu sessions remain (used for the M4 correction). Rules: free only, no cards, no trials that need card details.
Route, in order:
1. TestMu sessions 4 and 5: M4 correction evidence only.
2. Samsung Remote Test Lab (https://developer.samsung.com/remote-test-lab): real Galaxy devices, Samsung developer account, free. Sign up with the pre-approved free-account email; stop if any step asks for a card.
3. Firebase Test Lab on the Spark plan (https://firebase.google.com/docs/test-lab/usage-quotas-pricing): no payment method needed per Firebase pricing page; real devices, video and logcat artifacts. Stop if any step asks for a card.
4. Emulator is NOT available here (no /dev/kvm on the build box). If one is ever used it is labeled EMULATOR in every report and never counted as device evidence.
5. The final APK on the owner's own phone is the last real-device check.
Every pack states which route each piece of evidence came from.

## Bug fix 2026-12-06: collision missing on columns first built far away
Since the LOD change (commit 77b374a) a column built outside NEAR_RADIUS got no collision and never got it later, so the player could fall through terrain after walking toward a far-built column. tests/test_m3_walk.gd caught it (it failed from that commit on; I had not flagged the failure). Fix: columns within NEAR_RADIUS without collision are rebuilt with it (terrain_world.gd). Verified by the walk test on Linux only; not device-tested.

## M5 micro-decisions 2026-12-06
- D-02 Lost Pack drops half of every stack rounded up (a single item is dropped). GDD 4.5 says "50 percent of carried items" without rounding. Only the 8-slot block hotbar exists so far; real inventory comes later.
- D-03 "30 in-game minutes" is counted as 30 real minutes (1800 s) until day and night exist (module 9). Change the constant then.
- D-04 The pack cannot be picked up while the player is dead; it is collected by walking within 1.6 blocks after respawn.
- D-05 Bleeding does not stack: a new wound refreshes to 20 s if more is left over. Broken limb is a flag (20 percent slower). No source of wounds or items (bandage, splint) exists yet, so these are logic plus tests only.

## M6 micro-decisions 2026-12-06 (logic layer; no UI yet, Linux headless tests only)
- D-06 Inventory is 6 columns x 6 rows = 36 slots. GDD 14.5 gives 6 columns on phones but no total.
- D-07 Recipe ingredient lists are mine (GDD 10 gives only times and bench tiers): bandage 2 fiber + 1 hide; splint 2 wood + 1 hide (GDD 9.6 says wood and hide); torch wood + fiber; stone axe, stone hatchet, bone club; water bottle from clay (bench); healing draught 3 berries + water bottle. Cooking: raw meat and raw fish, 30 s at a campfire (GDD 10.5). Times follow GDD 10.4 (basic 2 s, tools 5 s). Hand recipes (bench 0): bandage, splint, torch. No source of fiber, hide, bone, berries, meat, fish exists in the world yet, so nothing is obtainable in play until creatures, plants and trees exist.
- D-08 Calm Tea: while active (180 s) the felt fear is 30 lower (the stored fear is unchanged). Swim Charm: one use is consumed, giving 90 s without oxygen loss. Cooked Meat and Healing Draught heal evenly over time. Bandage and splint are not consumed when there is nothing to treat.
- D-09 GDD conformance fix: the hotbar stack limit was 99; GDD 8.9 says blocks stack to 64. Now 64.
- Not built yet in M6: inventory and crafting UI, hotbar integration with the item inventory, workbench structure, campfire structure, item pickup in the world, tool durability (8.8). Armor, ranged, saddles are other modules.
- D-10 Inventory screen (M6, Linux still only): bag button top right opens a full overlay with tabs, 6-column grid, Use/Split/Drop/Close and a recipe list; the game keeps running while it is open. Only hand recipes show until a Workbench exists (module 12). The Lost Pack now also takes half of the item inventory. Dropping an item from the screen only removes it (no world item yet). Hotbar and item inventory are still separate (hotbar holds blocks only).
- D-11 Trees (GDD 11.2, added with M6): one 7x7 cell in about four holds a tree on grass between heights 3 and 140; trunk 4 to 6 logs, crown of leaves around the top two logs plus a small cap. Placement is a hash of the cell (deterministic, same island every run). Logs and leaves are solid, are meshed by TreeMesher per chunk column, and can be broken and edited like other blocks. Breaking gives the block to the hotbar as before, plus a crafting item: log -> wood, leaf -> fiber (every second leaf), stone -> stone, clay -> clay. Far LOD tiles show no trees. Saplings (GDD 11.2 "drop logs and saplings") not built. Tree count was not tuned for phone performance; Linux llvmpipe 60 s run peaked at 116 draw calls.

- D-12 (2026-12-06): trees get 4 shapes (round, branched, cone, slim), trunk 4-9 logs, optional side branch with leaf tuft, all within radius 2 of the trunk; forest density 60% of 7x7 cells. Leaf sway is a vertex shader on tile 8. Shadows are opt-in (VI_SHADOWS) until a quality setting exists (GDD 16.2: High and Ultra only).

D-13 (2026-12-06): Quality pass: vertex AO in chunk mesher (top faces by neighbour height, side bottoms darker), filmic tonemap with slight saturation and contrast, 0.1 s jump coyote time. Chest emblem is the owner's channel logo.

- D-14 (2026-12-06): Ground variety is procedural (per-vertex tint patches, dirt/clay/gravel patches, shader wildflowers). No new assets.
- D-15 (2026-12-06): Perf bisect (Linux llvmpipe, same frame loop): the TIME-driven sky shader forced a full sky radiance rebuild each frame (80 to 45 frames per 4 s). Fix: radiance cube 32 px, incremental process mode, cheaper cloud noise. Linux numbers only, not device FPS.
- D-16 (2026-12-06): QA builds (feature tag "qa") spawn 8 blocks out in the sea so water tests happen at once. Release builds are unchanged. Idle horizontal velocity is zeroed on floor to stop slope creep. QA log mem falls back to engine heap if /proc is unreadable.
- D-18 (2026-12-06): Ambient audio: wind (louder with height), forest loop (inland low ground), footsteps (sand/stone sets, 2.1 m stride). All CC0, logged in ASSETS.md. Not heard on a device yet.
- D-19 (2026-12-06): M6 review fixes (see docs/CLAUDE_REVIEW_M6.md): inventory layout is stacked and scrolls for portrait; hand recipes use station 'hand'; conifers wide at bottom; trees skip hills; tree layout changed by the new hash.
- D-21 (2026-12-06): Visual pass, no added draw calls: water shader (4-sine normals, sky reflection, glints, no depth read), grass speckle and block-edge darkening near the camera, per-block leaf tint, thin 12-edge target frame, blob shadow under the player (hidden when sun shadows are on), held axe grip 110 deg, slightly stronger sun, cloud shading. All Linux llvmpipe looks, no device numbers yet.
- D-22 (2026-12-06): Physics hunt (40 headless walks): no fall-through or jitter. 5 of 40 got stuck on mountain flanks that rise 2 blocks per column (21 to 24 percent of land cells near the beach). A 2-block auto-step breaks the GDD test "2-block wall blocks a single jump", so it was reverted. Open: smooth flanks in terrain_gen or leave for climbing. Water exit works: swim to the ledge, jump at the wall to hop out.
