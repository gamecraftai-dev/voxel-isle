extends SceneTree
## Module 4 headless checks: voxel ray, hotbar, break and place on a live TerrainWorld.

var fails: int = 0

func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		fails += 1

func _initialize() -> void:
	TerrainGen.setup()
	BlockEdits.clear()
	var x: int = 100
	var z: int = 200
	var h: int = TerrainGen.height_at(x, z)
	var r: Dictionary = BlockInteraction.cast(Vector3(x + 0.5, h + 3.5, z + 0.5), Vector3.DOWN, 6.0)
	check("ray down hits the top block", r["hit"] == true and r["cell"] == Vector3i(x, h, z) and r["normal"] == Vector3i(0, 1, 0))
	var r2: Dictionary = BlockInteraction.cast(Vector3(x + 0.5, h + 30.5, z + 0.5), Vector3.DOWN, 6.0)
	check("ray out of reach misses", r2["hit"] == false)
	BlockEdits.set_block(x + 3, h + 20, z, TerrainGen.Block.PLANK)
	var r3: Dictionary = BlockInteraction.cast(Vector3(x + 0.5, h + 20.5, z + 0.5), Vector3.RIGHT, 6.0)
	BlockEdits.clear()
	check("side ray hits a wall with an X normal", r3["hit"] == true and (r3["normal"] as Vector3i).x == -1 and (r3["normal"] as Vector3i).y == 0)
	var hb: Hotbar = Hotbar.new()
	check("hotbar starts empty", hb.selected_block() == 0 and hb.take_selected() == 0)
	check("add stack", hb.add(TerrainGen.Block.DIRT) and hb.add(TerrainGen.Block.DIRT) and (hb.slots[0]["count"] as int) == 2)
	check("second type goes to next slot", hb.add(TerrainGen.Block.STONE) and (hb.slots[1]["block"] as int) == TerrainGen.Block.STONE)
	hb.select(0)
	check("take one", hb.take_selected() == TerrainGen.Block.DIRT and (hb.slots[0]["count"] as int) == 1)
	for i: int in 20:
		hb.add(i % 5 + 1 + 6)
	var full: Hotbar = Hotbar.new()
	for i: int in Hotbar.SLOTS:
		full.add(i + 1 if i < 7 else TerrainGen.Block.LEAVES)
	check("full bar refuses a new type", not full.add(TerrainGen.Block.LOG))
	var terrain: TerrainWorld = TerrainWorld.new()
	root.add_child(terrain)
	var focus: Node3D = Node3D.new()
	focus.position = Vector3(x + 0.5, h + 2.0, z + 0.5)
	root.add_child(focus)
	terrain.focus = focus
	var bi: BlockInteraction = BlockInteraction.new()
	bi.terrain = terrain
	bi.input = InputState.new()
	root.add_child(bi)
	bi.hotbar = Hotbar.new()
	for i: int in 400:
		await process_frame
		if terrain.is_settled() and terrain.loaded_count() > 5:
			break
	var before: int = terrain.loaded_count()
	bi.target_cell = Vector3i(x, h, z)
	bi.target_normal = Vector3i(0, 1, 0)
	bi.has_target = true
	var nat: int = TerrainGen.block_at(x, h, z)
	check("break succeeds", bi.break_target())
	check("block is gone", BlockEdits.get_block(x, h, z) == TerrainGen.Block.AIR)
	check("block went to hotbar", bi.hotbar.selected_block() == nat)
	for i: int in 400:
		await process_frame
		if terrain.is_settled():
			break
	check("chunk still loaded after rebuild", terrain.loaded_count() == before)
	bi.target_cell = Vector3i(x, h - 1, z)
	bi.target_normal = Vector3i(0, 1, 0)
	bi.has_target = true
	check("place back into the hole", bi.place_selected())
	check("placed block present", BlockEdits.get_block(x, h, z) == nat)
	check("placing the natural block cancels the edit", BlockEdits.edited_chunk_count() == 0)
	bi.hotbar.add(TerrainGen.Block.PLANK)
	bi.target_cell = Vector3i(x, h - 1, z)
	bi.target_normal = Vector3i(0, 1, 0)
	check("cannot place into a solid cell", not bi.place_selected())
	# Collapse: a 3-block tower on the ground loses its base and floats.
	BlockEdits.clear()
	var tx: int = x + 6
	var tz: int = z
	var th: int = TerrainGen.height_at(tx, tz)
	for i: int in 3:
		BlockEdits.set_block(tx, th + 1 + i, tz, TerrainGen.Block.PLANK)
	check("tower on ground is not floating", BlockInteraction.find_floating(Vector3i(tx + 1, th + 1, tz)).is_empty())
	BlockEdits.set_block(tx, th + 1, tz, TerrainGen.Block.AIR)
	var loose: Array[Vector3i] = BlockInteraction.find_floating(Vector3i(tx, th + 1, tz))
	check("tower without its base floats (2 blocks)", loose.size() == 2)
	bi.schedule_collapse(Vector3i(tx, th + 1, tz))
	await create_timer(0.3).timeout
	check("still there at 0.3 s", BlockEdits.get_block(tx, th + 2, tz) == TerrainGen.Block.PLANK)
	await create_timer(0.4).timeout
	check("gone after 0.5 s", BlockEdits.get_block(tx, th + 2, tz) == TerrainGen.Block.AIR and BlockEdits.get_block(tx, th + 3, tz) == TerrainGen.Block.AIR)
	print("M4 interaction tests: ", "ALL PASS" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
