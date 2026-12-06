class_name TreeMeshes
extends RefCounted
## Procedural tree, rock and foliage-card meshes for SmoothTrees (CR-10 draft). Vertex colour alpha is sway weight; UV (-1,-1) marks solid faces, UV 0..1 marks leaf cards.


static func _ring_tube(st: TreeBuf, y0: float, y1: float, r0: float, r1: float, sides: int, col: Color, sway: float) -> void:
	for i: int in range(sides):
		var a0: float = TAU * float(i) / float(sides)
		var a1: float = TAU * float(i + 1) / float(sides)
		var p00: Vector3 = Vector3(cos(a0) * r0, y0, sin(a0) * r0)
		var p10: Vector3 = Vector3(cos(a1) * r0, y0, sin(a1) * r0)
		var p01: Vector3 = Vector3(cos(a0) * r1, y1, sin(a0) * r1)
		var p11: Vector3 = Vector3(cos(a1) * r1, y1, sin(a1) * r1)
		var shade: float = 0.85 + 0.3 * float(i % 2)
		_tri(st, p00, p01, p10, col * shade, sway)
		_tri(st, p10, p01, p11, col * shade, sway)

static func _cone(st: TreeBuf, y0: float, h: float, r: float, sides: int, col: Color) -> void:
	var tip: Vector3 = Vector3(0, y0 + h, 0)
	for i: int in range(sides):
		var a0: float = TAU * float(i) / float(sides)
		var a1: float = TAU * float(i + 1) / float(sides)
		var b0: Vector3 = Vector3(cos(a0) * r, y0, sin(a0) * r)
		var b1: Vector3 = Vector3(cos(a1) * r, y0, sin(a1) * r)
		var shade: float = 0.8 + 0.35 * float(i % 3) / 2.0
		_tri(st, b0, tip, b1, col * shade, 1.0)
		_tri(st, b0, b1, Vector3(0, y0, 0), col * 0.55, 1.0)

static func _blob(st: TreeBuf, center: Vector3, rad: Vector3, col: Color) -> void:
	var seg: int = 6
	var rows: int = 3
	for r: int in range(rows):
		var v0: float = PI * float(r) / float(rows)
		var v1: float = PI * float(r + 1) / float(rows)
		for i: int in range(seg):
			var a0: float = TAU * float(i) / float(seg)
			var a1: float = TAU * float(i + 1) / float(seg)
			var p00: Vector3 = center + Vector3(sin(v0) * cos(a0) * rad.x, cos(v0) * rad.y, sin(v0) * sin(a0) * rad.z)
			var p10: Vector3 = center + Vector3(sin(v0) * cos(a1) * rad.x, cos(v0) * rad.y, sin(v0) * sin(a1) * rad.z)
			var p01: Vector3 = center + Vector3(sin(v1) * cos(a0) * rad.x, cos(v1) * rad.y, sin(v1) * sin(a0) * rad.z)
			var p11: Vector3 = center + Vector3(sin(v1) * cos(a1) * rad.x, cos(v1) * rad.y, sin(v1) * sin(a1) * rad.z)
			var top: float = 0.7 + 0.45 * (0.5 + 0.5 * cos((v0 + v1) * 0.5))
			var c: Color = col * top * (0.9 + 0.2 * float((i + r) % 2))
			if r > 0:
				_tri(st, p00, p10, p01, c, 1.0)
			if r < rows - 1:
				_tri(st, p10, p11, p01, c, 1.0)

static func _tri(st: TreeBuf, a: Vector3, b: Vector3, c: Vector3, col: Color, sway: float) -> void:
	var n: Vector3 = (b - a).cross(c - a).normalized()
	for v: Vector3 in [a, b, c]:
		st.verts.append(v)
		st.norms.append(n)
		st.cols.append(Color(col.r, col.g, col.b, sway))
		st.uvs.append(Vector2(-1.0, -1.0))

static func _finish(st: TreeBuf) -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = st.verts
	arrays[Mesh.ARRAY_NORMAL] = st.norms
	arrays[Mesh.ARRAY_COLOR] = st.cols
	arrays[Mesh.ARRAY_TEX_UV] = st.uvs
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

static func _new_state() -> TreeBuf:
	return TreeBuf.new()

## Vertex buffers of a tree mesh under construction.
class TreeBuf:
	var verts: PackedVector3Array = PackedVector3Array()
	var norms: PackedVector3Array = PackedVector3Array()
	var cols: PackedColorArray = PackedColorArray()
	var uvs: PackedVector2Array = PackedVector2Array()

## Conifer: trunk and five tiers of drooping branches with needle clumps (about 330 triangles).
static func _build_pine() -> ArrayMesh:
	var st: TreeBuf = _new_state()
	var bark: Color = Color(0.30, 0.20, 0.12)
	_ring_tube(st, 0.0, 6.2, 0.26, 0.05, 6, bark, 0.0)
	var green: Color = Color(0.13, 0.36, 0.14)
	for t: int in range(5):
		var y: float = 1.5 + float(t) * 0.95
		var reach: float = 1.9 - float(t) * 0.30
		var n: int = 6 if t < 3 else 5
		for k: int in range(n):
			var ang: float = TAU * float(k) / float(n) + float(t) * 0.7
			var dir: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
			var a: Vector3 = Vector3(0, y, 0)
			var b: Vector3 = dir * reach + Vector3(0, y - 0.45, 0)
			_limb(st, a, b, 0.07, 0.03, bark)
			var side: Vector3 = Vector3(-dir.z, 0.0, dir.x) * (reach * 0.8)
			var tip: Vector3 = dir * reach + Vector3(0, y - 0.5, 0)
			var c: Color = green * (0.85 + 0.1 * float(t))
			_tri(st, a + Vector3(0, 0.12, 0), tip + side, tip - side, c, 1.0)
			_tri(st, a + Vector3(0, 0.12, 0), tip - side, tip + side, c * 0.6, 1.0)
			var mid: Vector3 = (a + tip) * 0.5 + Vector3(0, 0.3, 0)
			_tri(st, a + Vector3(0, 0.3, 0), mid + side * 0.7 + Vector3(0, 0.1, 0), mid - side * 0.7 + Vector3(0, 0.1, 0), c * 1.2, 1.0)
			_tri(st, mid, tip + side * 0.9, tip - side * 0.9, c * 1.1, 1.0)
	_cone(st, 5.2, 1.5, 0.45, 6, green * 1.3)
	return _finish(st)

## Tapered limb between two points (5 sides, 10 triangles).
static func _limb(st: TreeBuf, a: Vector3, b: Vector3, r0: float, r1: float, col: Color) -> void:
	var ax: Vector3 = (b - a).normalized()
	var u: Vector3 = ax.cross(Vector3.UP if absf(ax.y) < 0.95 else Vector3.RIGHT).normalized()
	var w: Vector3 = ax.cross(u).normalized()
	var sides: int = 5
	for i: int in range(sides):
		var a0: float = TAU * float(i) / float(sides)
		var a1: float = TAU * float(i + 1) / float(sides)
		var d0: Vector3 = u * cos(a0) + w * sin(a0)
		var d1: Vector3 = u * cos(a1) + w * sin(a1)
		var shade: float = 0.85 + 0.3 * float(i % 2)
		_tri(st, a + d0 * r0, b + d0 * r1, a + d1 * r0, col * shade, 0.0)
		_tri(st, a + d1 * r0, b + d0 * r1, b + d1 * r1, col * shade, 0.0)

## Broadleaf oak: forked trunk, five limbs, twigs and leaf-card crowns (about 450 triangles).
static func _build_round() -> ArrayMesh:
	var st: TreeBuf = _new_state()
	var bark: Color = Color(0.34, 0.24, 0.15)
	var green: Color = Color(0.20, 0.46, 0.12)
	_limb(st, Vector3(0, 0, 0), Vector3(0.1, 2.2, 0), 0.36, 0.22, bark)
	var fork: Vector3 = Vector3(0.1, 2.2, 0)
	for k: int in range(5):
		var ang: float = TAU * float(k) / 5.0 + 0.4
		var dir: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var mid: Vector3 = fork + dir * 0.9 + Vector3(0, 1.0 + 0.2 * float(k % 2), 0)
		_limb(st, fork, mid, 0.17, 0.10, bark)
		var tip: Vector3 = mid + dir * 0.7 + Vector3(0, 0.9, 0)
		_limb(st, mid, tip, 0.10, 0.05, bark)
		var tw: Vector3 = mid + Vector3(-dir.z, 0.7, dir.x) * 0.8
		_limb(st, mid, tw, 0.07, 0.04, bark)
		_cards(st, tip + Vector3(0, 0.5, 0), Vector3(1.5, 1.0, 1.5), 12, 0.75, green, 100 + k)
		_cards(st, tw + Vector3(0, 0.3, 0), Vector3(1.0, 0.7, 1.0), 6, 0.65, green * 1.1, 200 + k)
	_cards(st, fork + Vector3(0, 2.2, 0), Vector3(1.6, 1.0, 1.6), 14, 0.8, green, 300)
	return _finish(st)

## Birch: slim pale trunk with a few thin limbs and small light-green leaf clumps (about 300 triangles).
static func _build_birch() -> ArrayMesh:
	var st: TreeBuf = _new_state()
	var bark: Color = Color(0.82, 0.80, 0.74)
	var green: Color = Color(0.40, 0.62, 0.18)
	var top: Vector3 = Vector3(0.0, 5.0, 0.0)
	_limb(st, Vector3(0, 0, 0), top, 0.14, 0.05, bark)
	for k: int in range(6):
		var ang: float = TAU * float(k) / 6.0
		var dir: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var a: Vector3 = Vector3(0, 2.2 + float(k) * 0.45, 0)
		var b: Vector3 = a + dir * (0.9 + 0.1 * float(k % 3)) + Vector3(0, 0.8, 0)
		_limb(st, a, b, 0.05, 0.025, bark)
		_cards(st, b + Vector3(0, 0.2, 0), Vector3(0.9, 0.7, 0.9), 9, 0.5, green * (0.9 + 0.05 * float(k)), 400 + k)
	_cards(st, top + Vector3(0, 0.3, 0), Vector3(0.8, 0.8, 0.8), 8, 0.5, green * 1.1, 450)
	return _finish(st)

## Palm: curved trunk with ring bands and a crown of long drooping frond cards (about 150 triangles).
static func _build_palm() -> ArrayMesh:
	var st: TreeBuf = _new_state()
	var bark: Color = Color(0.45, 0.35, 0.25)
	var green: Color = Color(0.20, 0.50, 0.15)
	var prev: Vector3 = Vector3.ZERO
	var segs: int = 6
	for i: int in range(1, segs + 1):
		var t: float = float(i) / float(segs)
		var cur: Vector3 = Vector3(sin(t * 1.2) * 1.2, t * 6.0, 0.0)
		_limb(st, prev, cur, 0.22 - 0.08 * t + 0.03, 0.22 - 0.08 * t - 0.02 + 0.03 * float(i % 2), bark * (0.85 + 0.2 * float(i % 2)))
		prev = cur
	for k: int in range(9):
		var ang: float = TAU * float(k) / 9.0
		var dir: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var a: Vector3 = prev
		var b: Vector3 = a + dir * 2.4 + Vector3(0, 0.3, 0)
		var c2: Vector3 = b + dir * 1.2 + Vector3(0, -1.0, 0)
		var side: Vector3 = Vector3(-dir.z, 0.0, dir.x) * 0.55
		var c: Color = green * (0.9 + 0.05 * float(k % 3))
		_quad_card(st, a, b + side, b - side, a, Vector3.UP, c)
		_quad_card(st, b + side, c2 + side * 0.3, c2 - side * 0.3, b - side, Vector3.UP, c * 0.9)
	return _finish(st)

## Leaf cards: n randomly oriented quads (2 triangles each) filling an ellipsoid. UV 0..1 drives the leaf pattern in the shader.
static func _cards(st: TreeBuf, center: Vector3, rad: Vector3, n: int, size: float, col: Color, seed_v: int) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_v
	for i: int in range(n):
		var dirv: Vector3 = Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.6, 1), rng.randf_range(-1, 1)).normalized()
		var pos: Vector3 = center + dirv * rad * pow(rng.randf(), 0.5)
		var nrm: Vector3 = Vector3(rng.randf_range(-1, 1), rng.randf_range(0.2, 1.0), rng.randf_range(-1, 1)).normalized()
		var u: Vector3 = nrm.cross(Vector3.UP).normalized()
		if u.length() < 0.1:
			u = Vector3.RIGHT
		var v: Vector3 = nrm.cross(u).normalized()
		var sz: float = size * rng.randf_range(0.8, 1.25)
		var c: Color = col * rng.randf_range(0.8, 1.15) * (0.75 + 0.35 * clampf((pos.y - center.y) / maxf(rad.y, 0.1) * 0.5 + 0.5, 0.0, 1.0))
		var p0: Vector3 = pos - u * sz - v * sz
		var p1: Vector3 = pos + u * sz - v * sz
		var p2: Vector3 = pos + u * sz + v * sz
		var p3: Vector3 = pos - u * sz + v * sz
		_quad_card(st, p0, p1, p2, p3, nrm, c)

static func _quad_card(st: TreeBuf, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, nrm: Vector3, c: Color) -> void:
	var corners: Array = [[p0, Vector2(0, 0)], [p1, Vector2(1, 0)], [p2, Vector2(1, 1)], [p0, Vector2(0, 0)], [p2, Vector2(1, 1)], [p3, Vector2(0, 1)]]
	for k: Array in corners:
		st.verts.append(k[0])
		st.norms.append(nrm)
		st.cols.append(Color(c.r, c.g, c.b, 1.0))
		st.uvs.append(k[1])

## Faceted boulder: a jittered low sphere in grey tones (about 48 triangles).
static func _build_rock() -> ArrayMesh:
	var st: TreeBuf = _new_state()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 9
	var seg: int = 6
	var rows: int = 4
	var grid: Array = []
	for r: int in range(rows + 1):
		var row: Array = []
		var v: float = PI * float(r) / float(rows)
		for i: int in range(seg):
			var a: float = TAU * float(i) / float(seg)
			var j: float = 0.78 + rng.randf() * 0.4
			if r == 0 or r == rows:
				j = 1.0
			row.append(Vector3(sin(v) * cos(a), cos(v) * 0.8, sin(v) * sin(a)) * j)
		grid.append(row)
	var base: Color = Color(0.42, 0.40, 0.37)
	for r: int in range(rows):
		for i: int in range(seg):
			var i1: int = (i + 1) % seg
			var p00: Vector3 = grid[r][i]
			var p10: Vector3 = grid[r][i1]
			var p01: Vector3 = grid[r + 1][i]
			var p11: Vector3 = grid[r + 1][i1]
			var c: Color = base * (0.8 + rng.randf() * 0.4)
			if r > 0:
				_tri(st, p00, p10, p01, c, 0.0)
			if r < rows - 1:
				_tri(st, p10, p11, p01, c * 1.05, 0.0)
	for q: int in range(0, st.verts.size(), 3):
		var cen: Vector3 = (st.verts[q] + st.verts[q + 1] + st.verts[q + 2]) / 3.0
		var nn: Vector3 = (st.verts[q + 1] - st.verts[q]).cross(st.verts[q + 2] - st.verts[q])
		if nn.dot(cen) < 0.0:
			var tmp: Vector3 = st.verts[q + 1]
			st.verts[q + 1] = st.verts[q + 2]
			st.verts[q + 2] = tmp
		var fixed_n: Vector3 = (st.verts[q + 1] - st.verts[q]).cross(st.verts[q + 2] - st.verts[q]).normalized()
		for w: int in range(3):
			st.norms[q + w] = fixed_n
	for q: int in range(st.uvs.size()):
		st.uvs[q] = Vector2(-2.0, -2.0)
	return _finish(st)
