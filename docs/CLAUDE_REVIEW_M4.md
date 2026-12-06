# Claude review of Module 4 code: findings and decisions (2026-12-06)
Source: the M4 review pack (8 source files) reviewed by Claude on the owner's free account. Every claim was checked against the code first. This review does not replace the owner's approval.
| # | Claim | Verdict | Action |
|---|---|---|---|
| 1 | Dropped chunk/LOD jobs never rebuild (keys stay in the requested maps) | Valid, by reading the code | Fixed: keys released and queues cleared before wanted is computed (Claude's suggested order would not work, since wanted skips requested keys). The regression test passes both with and without the fix on the fast headless worker, so it does NOT prove the fix |
| 2 | Edit during an in-flight chunk build is lost | Valid | Fixed: rebuild is queued for requested chunks too |
| 3 | Collapse does not re-check support after the 0.5 s delay | Valid | Fixed: find_floating runs again when the timer fires |
| 4 | Chunk save not atomic | Valid | Fixed: write .tmp, then rename (test: no .tmp left) |
| 5 | LOD tiles built under detailed terrain; cull test never true | Valid observation (the cull is dead code). No tile is wholly inside the detailed radius, so a real fix needs a hole in the tile mesh | DEFERRED until draw calls are measured on a phone. Removed the dead "+ 0.0" |
| 6 | Placement ignores player body width | Valid | Fixed: box overlap with Player.RADIUS and body height |
| 7 | Stale rebuild results re-create unloaded chunks; rebuilds always get collision | Valid | Fixed: stale results dropped; rebuild jobs carry their distance |
| 8 | Main-thread mesh/collision spikes | Plausible, unmeasured | Applied a 4 ms per-frame budget (at least one mesh per frame). Effect not measured on a phone |
| Low | LOD int() truncation for negative heights | Valid | Fixed (floori) |
| Low | Shader inset below one pixel at distance | Rejected: atlas tiles are 128 px (inset about 1.9 px) and mipmaps are off | none |
| Low | Full hotbar gives no feedback | Valid, minor | DEFERRED (needs message UI, Module 6 inventory) |
| Low | load_all does not re-mesh built chunks | Fine: it runs before streaming starts | none |
| Not in pack | Save on Android pause | Claude was right, and the check found a bigger problem: save_all/load_all were never called by the game at all | Wired: load at island start, save on app pause and close request. NOT tested on a device. The hotbar is not saved (inventory is Module 6) |
## Correction to the M4 reports
The delivered M4 reports said "Terrain edits saved per chunk: DONE (Linux)". That was based on the headless save/load test only. The game did not call save or load. The status was PARTIAL, not DONE (Linux). It is wired in this commit and still has no device test.
