class_name ChunkMesher
extends RefCounted
## Builds the mesh and collision faces for one 16 x 16 column of terrain (all vertical layers at once).
## Pure functions of the height function, safe to run on a worker thread.

const SIZE: int = 16
const PAD: int = SIZE + 2

## Returns {verts, normals, colors, indices, faces, quads} for the column at chunk coords (cx, cz).
static func build(cx: int, cz: int, with_collision: bool) -> Dictionary:
	var ox: int = cx * SIZE
	var oz: int = cz * SIZE
	var hs: PackedInt32Array = PackedInt32Array()
	hs.resize(PAD * PAD)
	for i: int in PAD:
		for j: int in PAD:
			hs[i * PAD + j] = TerrainGen.height_at(ox + i - 1, oz + j - 1)
	var out: Dictionary = {
		"verts": PackedVector3Array(), "normals": PackedVector3Array(), "colors": PackedColorArray(),
		"indices": PackedInt32Array(), "faces": PackedVector3Array(), "quads": 0, "area": 0.0, "uvs": PackedVector2Array(),
		"_hs": hs, "_ox": ox, "_oz": oz,
	}
	var tops: PackedInt32Array = PackedInt32Array()
	tops.resize(SIZE * SIZE)
	for x: int in SIZE:
		for z: int in SIZE:
			tops[x * SIZE + z] = TerrainGen.surface_block(hs[(x + 1) * PAD + z + 1], ox + x, oz + z)
	for z: int in SIZE:
		var x: int = 0
		while x < SIZE:
			var h: int = hs[(x + 1) * PAD + z + 1]
			var t: int = tops[x * SIZE + z]
			var run: int = 1
			while x + run < SIZE and hs[(x + run + 1) * PAD + z + 1] == h and tops[(x + run) * SIZE + z] == t:
				run += 1
			_quad(out, Vector3(x, h + 1, z), Vector3(run, 0, 0), Vector3(0, 0, 1), Vector3.UP, t, ox + x, oz + z, with_collision)
			x += run
	for x: int in SIZE:
		for z: int in SIZE:
			var h: int = hs[(x + 1) * PAD + z + 1]
			var t: int = tops[x * SIZE + z]
			_sides(out, hs, x, z, h, t, ox, oz, with_collision)
	TreeMesher.add(out, cx, cz, with_collision)
	return out

static func _sides(out: Dictionary, hs: PackedInt32Array, x: int, z: int, h: int, t: int, ox: int, oz: int, coll: bool) -> void:
	# Neighbours: +X, -X, +Z, -Z.
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for d: Vector2i in dirs:
		var hn: int = hs[(x + 1 + d.x) * PAD + z + 1 + d.y]
		if hn >= h:
			continue
		var low: int = hn + 1
		# Segments by depth: surface block [h], subsurface [h-3, h-1], stone below.
		_side_seg(out, x, z, d, h, h, low, t, 0, ox, oz, coll)
		_side_seg(out, x, z, d, h - 1, h - 3, low, t, 1, ox, oz, coll)
		_side_seg(out, x, z, d, h - 4, h - 4 - 4096, low, t, 2, ox, oz, coll)

## Emits one vertical strip for voxel heights between seg_low and seg_high (inclusive), clipped to [low, h].
static func _side_seg(out: Dictionary, x: int, z: int, d: Vector2i, seg_high: int, seg_low: int, low: int, top: int, depth_class: int, ox: int, oz: int, coll: bool) -> void:
	var y1: int = seg_high
	var y0: int = maxi(seg_low, low)
	if y1 < y0:
		return
	var block: int = TerrainGen.block_for_depth(top, 0 if depth_class == 0 else (1 if depth_class == 1 else 99))
	var height: float = float(y1 - y0 + 1)
	var base: Vector3
	var along: Vector3
	var normal: Vector3 = Vector3(d.x, 0, d.y)
	if d.x == 1:
		base = Vector3(x + 1, y0, z)
		along = Vector3(0, 0, 1)
	elif d.x == -1:
		base = Vector3(x, y0, z + 1)
		along = Vector3(0, 0, -1)
	elif d.y == 1:
		base = Vector3(x + 1, y0, z + 1)
		along = Vector3(-1, 0, 0)
	else:
		base = Vector3(x, y0, z)
		along = Vector3(1, 0, 0)
	_quad(out, base, along, Vector3(0, height, 0), normal, block, ox + x, oz + z, coll)

## Adds a quad spanned by edge vectors a and b from origin o. Winding is chosen so the face points along n.
static func _quad(out: Dictionary, o: Vector3, a: Vector3, b: Vector3, n: Vector3, block: int, wx: int, wz: int, coll: bool) -> void:
	var verts: PackedVector3Array = out["verts"]
	var base_index: int = verts.size()
	var p0: Vector3 = o
	var p1: Vector3 = o + a
	var p2: Vector3 = o + a + b
	var p3: Vector3 = o + b
	var u1: Vector2 = Vector2(a.length(), 0)
	var u3: Vector2 = Vector2(0, b.length())
	if (a.cross(b)).dot(n) > 0.0:
		# Counter-clockwise seen from n: reverse so Godot's clockwise front face points along n.
		var tmp: Vector3 = p1
		p1 = p3
		p3 = tmp
		var tu: Vector2 = u1
		u1 = u3
		u3 = tu
	var uvs: PackedVector2Array = out["uvs"]
	uvs.append(Vector2(0, 0))
	uvs.append(u1)
	uvs.append(Vector2(a.length(), b.length()))
	uvs.append(u3)
	verts.append(p0)
	verts.append(p1)
	verts.append(p2)
	verts.append(p3)
	var jitter: float = float((wx * 73856093 ^ wz * 19349663) & 255) / 255.0 * 0.07 - 0.035
	# RGB is a light tint with per-column jitter; alpha carries the atlas tile index (0..15) for the terrain shader.
	var tint: float = clampf(0.96 + jitter * 1.5, 0.0, 1.0)
	var c: Color = Color(tint, tint, tint, float(block - 1) / 15.0)
	var normals: PackedVector3Array = out["normals"]
	var colors: PackedColorArray = out["colors"]
	var idx: PackedInt32Array = out["indices"]
	var vs: Array[Vector3] = [p0, p1, p2, p3]
	for i: int in 4:
		normals.append(n)
		var shade: float = _ao(out, vs[i], o, n)
		var tn: Color = Color.WHITE
		if out.has("_ox"):
			tn = TerrainGen.tint_at(block, float(out["_ox"] as int) + vs[i].x, float(out["_oz"] as int) + vs[i].z)
		colors.append(Color(c.r * shade * tn.r, c.g * shade * tn.g, c.b * shade * tn.b, c.a))
	idx.append(base_index)
	idx.append(base_index + 1)
	idx.append(base_index + 2)
	idx.append(base_index)
	idx.append(base_index + 2)
	idx.append(base_index + 3)
	if coll:
		var faces: PackedVector3Array = out["faces"]
		faces.append(p0)
		faces.append(p1)
		faces.append(p2)
		faces.append(p0)
		faces.append(p2)
		faces.append(p3)
	out["quads"] = (out["quads"] as int) + 1
	out["area"] = (out["area"] as float) + a.cross(b).length()

## Vertex ambient occlusion (CR-09 quality pass): 1.0 = open, lower = tucked into a corner. Costs no draw calls.
static func _ao(out: Dictionary, p: Vector3, o: Vector3, n: Vector3) -> float:
	if not out.has("_hs"):
		return 1.0
	var hs: PackedInt32Array = out["_hs"]
	if n.y > 0.5:
		var top_h: int = int(o.y) - 1
		var vx: int = int(p.x)
		var vz: int = int(p.z)
		var higher: int = 0
		for cell: Vector2i in [Vector2i(vx - 1, vz - 1), Vector2i(vx, vz - 1), Vector2i(vx - 1, vz), Vector2i(vx, vz)]:
			if cell.x < -1 or cell.y < -1 or cell.x > SIZE or cell.y > SIZE:
				continue
			if hs[(cell.x + 1) * PAD + cell.y + 1] > top_h:
				higher += 1
		return 1.0 - 0.13 * float(higher)
	return 0.80 if p.y <= o.y + 0.01 else 1.0
