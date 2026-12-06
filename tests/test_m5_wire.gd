extends SceneTree
## Module 5 wiring check: the island scene has stats, HUD and a death screen, and starvation kills and respawns.
var fails: int = 0
func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		fails += 1
func _initialize() -> void:
	var island = load("res://scripts/world/m3_island.gd").new()
	island.persist_edits = false
	root.add_child(island)
	await create_timer(0.5).timeout
	check("island has survival controller", island.survival != null and island.survival.stats.alive)
	check("no Lost Pack before any death", island.lost_pack == null)
	island.interaction.hotbar.slots[0]["count"] = 10
	island.survival.stats.hunger = 0.0
	island.survival.stats.health = 1.0
	await create_timer(1.0).timeout
	check("starvation kills", not island.survival.stats.alive and island.survival.stats.cause == "starvation")
	check("death spawns a Lost Pack with half the items", island.lost_pack != null and (island.interaction.hotbar.slots[0]["count"] as int) == 5)
	check("death screen visible with cause", island.death_screen.visible)
	island._on_respawn()
	check("respawn restores stats and hides screen", island.survival.stats.alive and island.survival.stats.health == 100.0 and not island.death_screen.visible)
	island.survival.fear_target = 100.0
	for i: int in 30:
		island.survival.stats.tick(1.0, {"fear_target": 100.0})
	island.survival._physics_process(0.016)
	check("fear 80+ blocks player stamina regen", island.player.stamina_regen_blocked)
	print("M5 wire tests fails=", fails)
	quit(fails)
