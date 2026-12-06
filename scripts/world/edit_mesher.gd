class_name EditMesher
extends RefCounted
## Voxel mesher for chunks that touch player edits (GDD 11.5). Emits one quad per exposed block face.
## Only cells near the surface or next to an edit are visited, so cost stays small. Safe on the worker thread.

const SIZE: int = ChunkMesher.SIZE
const DIRS: Array[Vector3i] = [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]

## Block at a world cell using a region snapshot of edits.
static func _block(snap: Dictionary, x: int, y: int, z: int) -> int:
	var v: Variant = snap.get(Vector3i(x, y, z))
	if v != null:
		return v as int
	return TerrainGen.block_at(x, y, z)

## Same result layout as ChunkMesher.build, using block edits from the snapshot.
static func build(cx: int, cz: int, snap: Dictionary, with_collision: bool) -> Dictionary:
	var ox: int = cx * SIZE
	var oz: int = cz * SIZE
	var out: Dictionary = {
		"verts": PackedVector3Array(), "normals": PackedVector3Array(), "colors": PackedColorArray(),
		"indices": PackedInt32Array(), "faces": PackedVector3Array(), "quads": 0, "area": 0.0, "uvs": PackedVector2Array(),
	}
	var cells: Dictionary = {}
	for x: int in SIZE:
		for z: int in SIZE:
			var h: int = TerrainGen.height_at(ox + x, oz + z)
			var low: int = h
			for d: Vector3i in DIRS:
				if d.y == 0:
					low = mini(low, TerrainGen.height_at(ox + x + d.x, oz + z + d.z) + 1)
			for y: int in range(low, h + 1):
				cells[Vector3i(ox + x, y, oz + z)] = true
	for tc: Vector3i in TreeMesher.cells_in_chunk(cx, cz):
		cells[tc] = true
	for p: Vector3i in snap.keys():
		for dx: int in range(-1, 2):
			for dy: int in range(-1, 2):
				for dz: int in range(-1, 2):
					var q: Vector3i = p + Vector3i(dx, dy, dz)
					if q.x >= ox and q.x < ox + SIZE and q.z >= oz and q.z < oz + SIZE:
						cells[q] = true
	for c: Vector3i in cells.keys():
		var b: int = _block(snap, c.x, c.y, c.z)
		if b == TerrainGen.Block.AIR:
			continue
		for d: Vector3i in DIRS:
			if _block(snap, c.x + d.x, c.y + d.y, c.z + d.z) == TerrainGen.Block.AIR:
				_face(out, c, d, b, ox, oz, with_collision)
	return out

## Adds the face of cell c that points along d.
static func _face(out: Dictionary, c: Vector3i, d: Vector3i, block: int, ox: int, oz: int, coll: bool) -> void:
	var x: float = c.x - ox
	var y: float = c.y
	var z: float = c.z - oz
	var o: Vector3
	var a: Vector3
	var b: Vector3
	if d.y == 1:
		o = Vector3(x, y + 1, z)
		a = Vector3(1, 0, 0)
		b = Vector3(0, 0, 1)
	elif d.y == -1:
		o = Vector3(x, y, z)
		a = Vector3(1, 0, 0)
		b = Vector3(0, 0, 1)
	elif d.x == 1:
		o = Vector3(x + 1, y, z)
		a = Vector3(0, 0, 1)
		b = Vector3(0, 1, 0)
	elif d.x == -1:
		o = Vector3(x, y, z)
		a = Vector3(0, 0, 1)
		b = Vector3(0, 1, 0)
	elif d.z == 1:
		o = Vector3(x, y, z + 1)
		a = Vector3(1, 0, 0)
		b = Vector3(0, 1, 0)
	else:
		o = Vector3(x, y, z)
		a = Vector3(1, 0, 0)
		b = Vector3(0, 1, 0)
	out["_ox"] = ox
	out["_oz"] = oz
	ChunkMesher._quad(out, o, a, b, Vector3(d), block, c.x, c.z, coll)
