# Claude review of M6 (reply file CLAUDE_M6_REVIEW_REPLY-c8f53a63.md), decisions 2026-12-06
Claude read only the pack, not the code. Each claim was checked against the repo. Linux tests: m2 58/0, m3, m4_edits, m4_interact, m5_wire, m6_items, m6_trees all pass. Not device-tested.

| # | Claim | Decision | Reason |
|---|---|---|---|
| 1 | Broken tree blocks leave ghost faces | REJECTED | Edited chunks go through EditMesher, which skips AIR cells (edit_mesher.gd build). The plain ChunkMesher path has no edits. New test checks a broken leaf changes the quad count. |
| 2 | Conifer crown inverted | APPLIED | Real: wide at the top. Fixed (r = depth*2/layers). Test added (wide bottom, narrow top). |
| 3 | Fiber drop is a parity pattern | APPLIED | Real. New TerrainGen.mix3 hash used for drops and tree placement. Test checks there is no checkerboard. The island's tree layout changed with the new hash (same density 60 percent). |
| 4 | Crafting defaults to bench tier 1 | APPLIED | Default tier 0, new station "hand" for hand recipes, test that a fresh queue cannot craft the stone axe. m3_island already set tier 0. |
| 5 | Inventory overlay does not fit 720x1280 | APPLIED | Confirmed by a render (recipe column clipped). Layout now stacked: tabs, grid in a ScrollContainer, actions, recipes in a ScrollContainer. Re-rendered at 720x1280, everything fits. |
| 6 | Use removes from the wrong stack | APPLIED | Real. Inventory.remove_at; Use passes the selected slot. Test added. |
| 7 | Determinism test can never fail | APPLIED | Real. Test now recomputes the position from the hash formula for a real cell index (no integer division on negatives). |
| 8 | Do-nothing consumables are consumed | APPLIED | Food, water, draught refused at full stats. |
| 9 | Calm strength in data ignored | DEFERRED | SurvivalStats uses a fixed 30 fear offset. Only calm_sec is used. Tidy when balancing items. |
| 10 | Stamina tonic consumed with no player | APPLIED | Refused when the player is not valid. |
| 11 | Stale player after respawn | REJECTED | Respawn moves the same Player and Stats are re-set (set_stats). Added is_instance_valid in Consumables only. |
| 12 | Grid rebuilt while closed | APPLIED | _refresh returns when the overlay is closed; it rebuilds on open. |
| 13 | Drop destroys a whole stack in one tap | DEFERRED | No world item exists yet (Module 12 era). Revisit when world items exist (confirm or one at a time). |
| 14 | Silent failures, "0 s" label | DEFERRED | Messages for full bag and failed use go with the UI text pass. |
| 15 | Trees clip into hills | APPLIED | Tree is skipped when any column under the 5x5 crown is more than 2 higher than the trunk base. Test added. |
| 16 | Tree mesher cost | PARTLY | Branch direction array hoisted to a const. Per-chunk tree block cache and logs-only collision DEFERRED until device numbers; no measured mesher problem. |
| 17 | Comments and dead code | APPLIED | Comments fixed (trunk 4 to 9, branch tuft), unused "bh" removed. |
| 18 | Smaller items | PARTLY | Empty-tree guard in test applied. Unbounded cache, ItemDB shared dictionary, test node _process: NOTED. |
