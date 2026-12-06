class_name TreeMesher
extends RefCounted
## Adds the exposed faces of tree blocks (logs and leaves, GDD 11.2) that lie inside one 16 x 16 column. Worker-thread safe.

## World cells of all tree blocks inside the chunk column (cx, cz).
static func cells_in_chunk(cx: int, cz: int) -> Array[Vector3i]:
	var out: Array[Vector3i] = []
	var s: int = ChunkMesher.SIZE
	var ox: int = cx * s
	var oz: int = cz * s
	var c0x: int = floori((ox - 2) / float(TerrainGen.TREE_CELL))
	var c1x: int = floori((ox + s + 1) / float(TerrainGen.TREE_CELL))
	var c0z: int = floori((oz - 2) / float(TerrainGen.TREE_CELL))
	var c1z: int = floori((oz + s + 1) / float(TerrainGen.TREE_CELL))
	for gx: int in range(c0x, c1x + 1):
		for gz: int in range(c0z, c1z + 1):
			var t: Dictionary = TerrainGen.tree_in_cell(gx, gz)
			if t.is_empty():
				continue
			var tx: int = t["x"] as int
			var tz: int = t["z"] as int
			var top: int = t["top"] as int
			for dx: int in range(-2, 3):
				for dz: int in range(-2, 3):
					var x: int = tx + dx
					var z: int = tz + dz
					if x < ox or x >= ox + s or z < oz or z >= oz + s:
						continue
					for y: int in range((t["ground"] as int) + 1, top + 2):
						if TerrainGen.tree_block(x, y, z) != TerrainGen.Block.AIR:
							out.append(Vector3i(x, y, z))
	return out

## Appends the faces of every tree block in the column that touches air, into the mesh dictionary.
static func add(out: Dictionary, cx: int, cz: int, coll: bool) -> void:
	var ox: int = cx * ChunkMesher.SIZE
	var oz: int = cz * ChunkMesher.SIZE
	for c: Vector3i in cells_in_chunk(cx, cz):
		var b: int = TerrainGen.block_at(c.x, c.y, c.z)
		for d: Vector3i in EditMesher.DIRS:
			if TerrainGen.block_at(c.x + d.x, c.y + d.y, c.z + d.z) == TerrainGen.Block.AIR:
				EditMesher._face(out, c, d, b, ox, oz, coll)
