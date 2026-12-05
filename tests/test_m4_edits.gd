extends SceneTree
## Module 4 headless checks: edit layer, edit mesher, per-chunk save and load.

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
	var natural: int = TerrainGen.block_at(x, h, z)
	check("natural top is solid", natural != TerrainGen.Block.AIR)
	var plain: Dictionary = ChunkMesher.build(6, 12, true)
	var key: Vector2i = BlockEdits.set_block(x, h, z, TerrainGen.Block.AIR)
	check("chunk key", key == Vector2i(6, 12))
	check("break gives air", BlockEdits.get_block(x, h, z) == TerrainGen.Block.AIR)
	check("neighbour untouched", BlockEdits.get_block(x + 1, h, z) == TerrainGen.block_at(x + 1, h, z))
	var snap: Dictionary = BlockEdits.region_snapshot(6, 12)
	var m: Dictionary = EditMesher.build(6, 12, snap, true)
	check("edit mesh has quads", (m["quads"] as int) > 0)
	check("indices multiple of 6", (m["indices"] as PackedInt32Array).size() % 6 == 0)
	check("collision faces match quads", (m["faces"] as PackedVector3Array).size() == (m["quads"] as int) * 6)
	var m0: Dictionary = EditMesher.build(6, 12, {}, true)
	check("pit adds faces (5 new walls/floor net +4 or more)", (m["quads"] as int) >= (m0["quads"] as int) + 4)
	print("plain greedy quads ", plain["quads"], " voxel quads untouched ", m0["quads"], " with pit ", m["quads"])
	BlockEdits.set_block(x, h + 1, z, TerrainGen.Block.PLANK)
	check("place on air", BlockEdits.get_block(x, h + 1, z) == TerrainGen.Block.PLANK)
	BlockEdits.set_block(x, h + 1, z, TerrainGen.Block.AIR)
	check("restoring natural drops the edit", BlockEdits.get_block(x, h + 1, z) == TerrainGen.Block.AIR)
	BlockEdits.set_block(x, h, z, natural)
	check("full undo leaves no edited chunks", BlockEdits.edited_chunk_count() == 0)
	BlockEdits.set_block(x, h, z, TerrainGen.Block.AIR)
	BlockEdits.set_block(-5, TerrainGen.height_at(-5, -5), -5, TerrainGen.Block.AIR)
	check("two edited chunks", BlockEdits.edited_chunk_count() == 2)
	var dir: String = "user://test_edits"
	check("save writes 2 files", BlockEdits.save_all(dir) == 2)
	BlockEdits.clear()
	check("cleared", BlockEdits.get_block(x, h, z) == natural)
	var loaded: Array[Vector2i] = BlockEdits.load_all(dir)
	check("load reads 2 chunks", loaded.size() == 2)
	check("edit survives save and load", BlockEdits.get_block(x, h, z) == TerrainGen.Block.AIR)
	check("region_has_edits next to edit", BlockEdits.region_has_edits(5, 12))
	check("far chunk has no edits", not BlockEdits.region_has_edits(40, 40))
	for fn: String in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir + "/" + fn)
	print("M4 edit tests: ", "ALL PASS" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
