extends SceneTree
## Evidence still: forest near the west shore with the third-person camera (Linux software render).
func _initialize() -> void:
	var island: Node3D = (load("res://scripts/world/m3_island.gd") as GDScript).new()
	island.persist_edits = false
	root.add_child(island)
	await create_timer(1.5).timeout
	TerrainGen.setup()
	var best: Dictionary = {}
	for cx: int in range(-150, -100):
		for cz: int in range(-4, 4):
			var t: Dictionary = TerrainGen.tree_in_cell(cx, cz)
			if not t.is_empty() and (best.is_empty() or (t["ground"] as int) > 8 and (best["ground"] as int) <= 8):
				best = t
	var p: Player = island.player
	p.global_position = Vector3(float(best["x"]) - 5.5, float(best["ground"]) + 1.5, float(best["z"]) + 0.5)
	p.velocity = Vector3.ZERO
	island.rig._yaw = 270.0
	island.rig._yaw_goal = 270.0
	await create_timer(5.0).timeout
	var out: String = OS.get_cmdline_user_args()[0]
	root.get_viewport().get_texture().get_image().save_png(out)
	print("tree at ", best, " player ", p.global_position, " chunks ", island.terrain.chunks.size())
	quit()
