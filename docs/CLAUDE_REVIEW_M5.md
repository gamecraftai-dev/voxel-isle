# Claude review of M5 (reply file CLAUDE_M5_REVIEW_REPLY-2ab85384.md), decisions 2026-12-06
Each claim was checked against the code. Claude saw only the pack, not Player, Hotbar, BlockEdits or respawn.

| # | Claim | Decision | Reason |
|---|---|---|---|
| 1 | Column finishing late without collision stays that way until next chunk crossing | APPLIED | Real. _add_mesh now queues a collision rebuild when a no-collision column lands inside NEAR_RADIUS. New test tests/test_m4_latecoll.gd; it fails without the fix (checked). |
| 2 | Lost Pack holds stale player/hotbar refs | PARTLY | Respawn moves the same Player and the same Hotbar, so no stale object exists today. Added is_instance_valid guards only. No autoload lookup. |
| 3 | Dead player may collect own pack | REJECTED | Death calls set_physics_process(false) and the pack requires is_physics_processing(); test_m5_wire shows the pack survives death. |
| 4 | Worker reads BlockEdits while main writes | REJECTED | Every BlockEdits access is already guarded by its own mutex (block_edits.gd). |
| 5 | Stale mesh result can overwrite an edit | REJECTED | One worker thread runs jobs in order and rebuild jobs are queued after the edit, so a pre-edit result is applied before its rebuild and then replaced. No generation counter needed. |
| 6 | Mannequin hide misses nested meshes; leak on early return | APPLIED | find_children over the whole rig; model freed on the early return. Order (hide before attaching boxes) kept. |
| 7 | Pack lifetime depends on physics ticks; pack not saved | NOTED | Pausing the game also pauses the timer (intended, it is game time). Packs are not saved: quitting loses the pack. Open limitation, to decide with the save system. |
| 8 | Empty packs spawned | REJECTED | m3_island already skips the spawn when nothing is dropped. |
| 9 | Rounding harsher than half | KEPT | D-02, GDD 4.5 gives no rounding. |
| 10 | reset() leaves stale player flags | APPLIED | reset() clears stamina_regen_blocked and injury_speed_mult. |
| 11 | start_bleeding comment wrong | APPLIED | Comment now says wounds refresh, not add up. |
| 12 | Possible double death handling | REJECTED | Only the controller's died signal is connected (m3_island). |
| 13 | Job bookkeeping performance | DEFERRED | No measured problem. Revisit with phone numbers. |
| 14 | Placeholder ledger/tip text | NOTED | Listed as placeholder in the pack; kept on the open list. |
