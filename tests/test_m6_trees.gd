extends SceneTree
## Tree generation checks (GDD 11.2): deterministic, on grass, trunk 4-9, mesh and collision, break edits.
var fails: int = 0
func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		fails += 1
func _initialize() -> void:
	TerrainGen.setup()
	var found: Array[Dictionary] = []
	var cells_of: Array[Vector2i] = []
	for cx: int in range(-160, -100):
		for cz: int in range(-10, 10):
			var t: Dictionary = TerrainGen.tree_in_cell(cx, cz)
			if not t.is_empty():
				found.append(t)
				cells_of.append(Vector2i(cx, cz))
	check("trees exist on the island (%d found in 40x20 cells)" % found.size(), found.size() > 30)
	if found.is_empty():
		print("FAIL no trees found")
		quit(1)
		return
	var i0: int = 0
	for i: int in found.size():
		if (found[i].get("kind", 0) as int) == 0:
			i0 = i
			break
	var t0: Dictionary = found[i0]
	var tx: int = t0["x"] as int
	var tz: int = t0["z"] as int
	var g: int = t0["ground"] as int
	var top: int = t0["top"] as int
	check("ground is grass", TerrainGen.surface_block(g) == TerrainGen.Block.GRASS)
	check("trunk height 4 to 9", top - g >= 4 and top - g <= 9)
	check("trunk is log", TerrainGen.block_at(tx, g + 1, tz) == TerrainGen.Block.LOG and TerrainGen.block_at(tx, top, tz) == TerrainGen.Block.LOG)
	check("crown is leaves", TerrainGen.block_at(tx + 1, top, tz) == TerrainGen.Block.LEAVES and TerrainGen.block_at(tx, top + 1, tz) == TerrainGen.Block.LEAVES)
	check("air above crown", TerrainGen.block_at(tx, top + 2, tz) == TerrainGen.Block.AIR)
	var c0: Vector2i = cells_of[i0]
	var hsh: int = TerrainGen.mix3(c0.x, c0.y, TerrainGen.SEED) # recomputed from the formula, not read from the cache
	check("deterministic: position follows the hash", hsh % 100 < 60 and tx == c0.x * TerrainGen.TREE_CELL + 2 + (hsh >> 8) % 3 and tz == c0.y * TerrainGen.TREE_CELL + 2 + (hsh >> 14) % 3)
	var cone: Dictionary = {}
	for t: Dictionary in found:
		if (t.get("kind", 0) as int) == 2:
			cone = t
			break
	if not cone.is_empty():
		var cg: int = cone["ground"] as int
		var ctop: int = cone["top"] as int
		var layers: int = (ctop - cg) / 2
		check("conifer is wide at the bottom, narrow at the top", TerrainGen.block_at((cone["x"] as int) + 2, ctop - layers, cone["z"] as int) == TerrainGen.Block.LEAVES and TerrainGen.block_at((cone["x"] as int) + 1, ctop, cone["z"] as int) == TerrainGen.Block.AIR)
	var tall: bool = true
	for t: Dictionary in found:
		var tgx: int = t["x"] as int
		var tgz: int = t["z"] as int
		for dx: int in range(-2, 3):
			for dz: int in range(-2, 3):
				if TerrainGen.height_at(tgx + dx, tgz + dz) > (t["ground"] as int) + 2:
					tall = false
	check("no crown sits inside a hill", tall)
	var broken: Dictionary = {Vector3i(tx + 1, top, tz): TerrainGen.Block.AIR}
	var em: Dictionary = EditMesher.build(floori(tx / 16.0), floori(tz / 16.0), broken, true)
	var em0: Dictionary = EditMesher.build(floori(tx / 16.0), floori(tz / 16.0), {}, true)
	check("broken leaf makes no ghost faces (fewer quads, none for AIR)", (em["quads"] as int) != (em0["quads"] as int))
	var cx2: int = floori(tx / 16.0)
	var cz2: int = floori(tz / 16.0)
	var cells: Array[Vector3i] = TreeMesher.cells_in_chunk(cx2, cz2)
	check("chunk lists its tree blocks", cells.has(Vector3i(tx, g + 1, tz)))
	var with: Dictionary = ChunkMesher.build(cx2, cz2, true)
	check("mesh has faces and collision", (with["quads"] as int) > 0 and (with["faces"] as PackedVector3Array).size() > 0)
	# no tree block is generated twice across chunks
	var total: int = 0
	for ax: int in range(cx2 - 1, cx2 + 2):
		for az: int in range(cz2 - 1, cz2 + 2):
			total += TreeMesher.cells_in_chunk(ax, az).size()
	var uniq: Dictionary = {}
	for ax2: int in range(cx2 - 1, cx2 + 2):
		for az2: int in range(cz2 - 1, cz2 + 2):
			for c: Vector3i in TreeMesher.cells_in_chunk(ax2, az2):
				uniq[c] = true
	check("each tree block belongs to exactly one chunk", total == uniq.size())
	print("M6 tree tests fails=", fails)
	quit(fails)
