extends SceneTree
## Regression checks for the Claude review fixes (dropped jobs, edits during build, atomic save).
var fails: int = 0
func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		fails += 1
func _initialize() -> void:
	TerrainGen.setup()
	BlockEdits.clear()
	var tw: TerrainWorld = TerrainWorld.new()
	var focus: Node3D = Node3D.new()
	root.add_child(focus)
	root.add_child(tw)
	tw.focus = focus
	focus.global_position = Vector3(500, 20, 500)
	await create_timer(0.3).timeout
	# Hop three times quickly so pending jobs are dropped, then stay.
	for i: int in 3:
		focus.global_position += Vector3(48, 0, 0)
		await create_timer(0.15).timeout
	var c: Vector2i = TerrainWorld.chunk_of(focus.global_position)
	var t0: int = Time.get_ticks_msec()
	while not tw.is_settled() and Time.get_ticks_msec() - t0 < 60000:
		await create_timer(0.2).timeout
	await create_timer(0.5).timeout
	var missing: int = 0
	var r: int = tw.render_distance
	for dx: int in range(-r, r + 1):
		for dz: int in range(-r, r + 1):
			if dx * dx + dz * dz <= r * r and not tw.chunks.has(c + Vector2i(dx, dz)):
				missing += 1
	check("no holes after dropped jobs (missing=%d)" % missing, missing == 0)
	var h: int = TerrainGen.height_at(c.x * 16 + 8, c.y * 16 + 8)
	tw.edit_block(c.x * 16 + 8, h, c.y * 16 + 8, TerrainGen.Block.AIR)
	await create_timer(1.0).timeout
	check("edit applied and settled", tw.is_settled() and BlockEdits.get_block(c.x * 16 + 8, h, c.y * 16 + 8) == TerrainGen.Block.AIR)
	var dir: String = "user://m4review_test"
	BlockEdits.save_all(dir)
	var tmp_left: bool = false
	for f0: String in DirAccess.get_files_at(dir):
		if f0.ends_with(".tmp"):
			tmp_left = true
	check("atomic save leaves no tmp file", not tmp_left and DirAccess.get_files_at(dir).size() >= 1)
	for f: String in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir + "/" + f)
	BlockEdits.clear()
	print("M4 review tests fails=", fails)
	quit(fails)
