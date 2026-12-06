class_name LodMesher
extends RefCounted
## Far terrain tile: a coarse heightmap mesh (GDD 11.1 LOD meshes beyond the render distance). No collision.

const TILE: int = 256
const STRIDE: int = 8
const CELLS: int = TILE / STRIDE
const SKIRT: float = 12.0
const SINK: float = 1.5

## Returns {verts, normals, colors, indices, quads} for the tile at tile coords (tx, tz).
static func build(tx: int, tz: int) -> Dictionary:
	var ox: int = tx * TILE
	var oz: int = tz * TILE
	var n: int = CELLS + 1
	var hs: PackedFloat32Array = PackedFloat32Array()
	hs.resize(n * n)
	for i: int in n:
		for j: int in n:
			hs[i * n + j] = float(TerrainGen.height_at(ox + i * STRIDE, oz + j * STRIDE)) + 1.0 - SINK
	var verts: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var colors: PackedColorArray = PackedColorArray()
	var idx: PackedInt32Array = PackedInt32Array()
	for i: int in n:
		for j: int in n:
			var h: float = hs[i * n + j]
			verts.append(Vector3(i * STRIDE, h, j * STRIDE))
			var hx: float = hs[mini(i + 1, n - 1) * n + j] - hs[maxi(i - 1, 0) * n + j]
			var hz: float = hs[i * n + mini(j + 1, n - 1)] - hs[i * n + maxi(j - 1, 0)]
			normals.append(Vector3(-hx, 2.0 * STRIDE, -hz).normalized())
			var wx: int = ox + i * STRIDE
			var wz: int = oz + j * STRIDE
			var top: int = TerrainGen.surface_block(floori(h + SINK - 1.0), wx, wz)
			var lc: Color = TerrainGen.BLOCK_COLORS[top]
			var tn: Color = TerrainGen.tint_at(top, float(wx), float(wz))
			colors.append(Color(clampf(lc.r * tn.r, 0.0, 1.0), clampf(lc.g * tn.g, 0.0, 1.0), clampf(lc.b * tn.b, 0.0, 1.0)))
	for i: int in CELLS:
		for j: int in CELLS:
			var a: int = i * n + j
			var b: int = (i + 1) * n + j
			var c: int = (i + 1) * n + j + 1
			var d: int = i * n + j + 1
			# Godot front faces are clockwise seen from above the surface.
			idx.append_array(PackedInt32Array([a, b, c, a, c, d]))
	var quads: int = CELLS * CELLS
	var base: int = verts.size()
	# Skirts on the four tile edges hide cracks between tiles of different detail.
	for e: int in 4:
		for k: int in n:
			var i2: int = k if e < 2 else (0 if e == 2 else CELLS)
			var j2: int = (0 if e == 0 else CELLS) if e < 2 else k
			var src: int = i2 * n + j2
			verts.append(verts[src] - Vector3(0, SKIRT, 0))
			normals.append(normals[src])
			colors.append(colors[src])
	for e: int in 4:
		for k: int in CELLS:
			var s0: int = e * n + k
			var t0: int = base + s0
			# Two-sided skirt (cheap): both windings.
			idx.append_array(PackedInt32Array([s0_top(e, k, n), t0, t0 + 1, s0_top(e, k, n), t0 + 1, s0_top(e, k + 1, n)]))
			idx.append_array(PackedInt32Array([s0_top(e, k, n), t0 + 1, t0, s0_top(e, k, n), s0_top(e, k + 1, n), t0 + 1]))
			quads += 2
	return {"verts": verts, "normals": normals, "colors": colors, "indices": idx, "quads": quads}

## Index of the top-surface vertex for skirt edge e at position k.
static func s0_top(e: int, k: int, n: int) -> int:
	var i2: int = k if e < 2 else (0 if e == 2 else CELLS)
	var j2: int = (0 if e == 0 else CELLS) if e < 2 else k
	return i2 * n + j2
