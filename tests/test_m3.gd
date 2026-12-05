extends SceneTree
## Module 3 headless checks: determinism, shape of the island, mesher output, streaming.

var fails: int = 0

func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		fails += 1

func _initialize() -> void:
	TerrainGen.setup()
	var a: int = TerrainGen.height_at(100, 200)
	check("deterministic height", a == TerrainGen.height_at(100, 200))
	check("centre is land", TerrainGen.height_at(0, 0) > 0)
	check("far edge is deep sea", TerrainGen.height_at(1700, 0) < -20 and TerrainGen.height_at(0, -1700) < -20)
	var maxh: int = -999
	var land: int = 0
	var total: int = 0
	for x: int in range(-1536, 1536, 24):
		for z: int in range(-1536, 1536, 24):
			var h: int = TerrainGen.height_at(x, z)
			maxh = maxi(maxh, h)
			total += 1
			if h > 0:
				land += 1
	print("max height ", maxh, " land fraction ", float(land) / total)
	check("peak reaches 280 (GDD 2.2)", TerrainGen.height_at(-844, 20) == 280)
	check("no column above 280", maxh <= 280)
	check("land fraction 25-70%", float(land) / total > 0.25 and float(land) / total < 0.7)
	var spawn: Vector3 = TerrainGen.find_spawn()
	print("spawn ", spawn)
	check("spawn above sea", spawn.y > 1.0)
	var m: Dictionary = ChunkMesher.build(0, 0, true)
	check("mesh has quads", (m["quads"] as int) > 0)
	check("indices multiple of 6", (m["indices"] as PackedInt32Array).size() % 6 == 0)
	check("collision faces match quads", (m["faces"] as PackedVector3Array).size() == (m["quads"] as int) * 6)
	var m2: Dictionary = ChunkMesher.build(0, 0, false)
	check("no collision when far", (m2["faces"] as PackedVector3Array).is_empty())
	# Worst-case chunk (mountain) quad count.
	var worst: int = 0
	var t0: int = Time.get_ticks_msec()
	var n: int = 0
	for cx: int in range(-90, 90, 6):
		for cz: int in range(-90, 90, 6):
			var q: Dictionary = ChunkMesher.build(cx, cz, true)
			worst = maxi(worst, q["quads"] as int)
			n += 1
	var ms: float = float(Time.get_ticks_msec() - t0) / n
	print("worst quads ", worst, " avg ms/chunk ", ms)
	check("worst chunk under 3000 quads", worst < 3000)
	# Mesh winding: top face normal agrees with geometric normal.
	var vs: PackedVector3Array = m["verts"]
	var ns: PackedVector3Array = m["normals"]
	var ix: PackedInt32Array = m["indices"]
	var ok: bool = true
	for i: int in range(0, ix.size(), 3):
		var p0: Vector3 = vs[ix[i]]
		var p1: Vector3 = vs[ix[i + 1]]
		var p2: Vector3 = vs[ix[i + 2]]
		# Godot front faces are clockwise: geometric normal by (p1-p0)x(p2-p0) points away from the front.
		var g: Vector3 = (p1 - p0).cross(p2 - p0).normalized()
		if g.dot(ns[ix[i]]) > -0.99:
			ok = false
			break
	check("winding matches normals", ok)
	# Streaming.
	var w: TerrainWorld = TerrainWorld.new()
	root.add_child(w)
	var f: Node3D = Node3D.new()
	f.position = spawn
	root.add_child(f)
	w.focus = f
	for i: int in 600:
		await process_frame
		if w.is_settled() and w.loaded_count() > 40:
			break
	print("loaded ", w.loaded_count(), " lod ", w.lod_count())
	check("streaming loaded columns (render distance 4)", w.loaded_count() > 40 and w.loaded_count() < 70)
	check("far LOD tiles loaded", w.lod_count() > 30)
	var before: int = w.loaded_count()
	f.position = spawn + Vector3(400, 0, 0)
	for i: int in 600:
		await process_frame
		if w.is_settled():
			break
	check("streaming follows focus", w.chunks.has(TerrainWorld.chunk_of(f.position)))
	check("old columns unloaded", w.loaded_count() < 70)
	w.queue_free()
	await process_frame
	print("FAILS ", fails)
	quit(1 if fails > 0 else 0)
