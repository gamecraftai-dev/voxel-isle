class_name SmoothTrees
extends Node3D
## Natural low-poly trees for the smooth terrain (CR-10 draft). Same planting rule as the voxel trees (TerrainGen.tree_in_cell), drawn with one MultiMesh per species per 112 m square.

const GROUP_CELLS: int = 16
const GROUP_SIZE: float = float(GROUP_CELLS * TerrainGen.TREE_CELL)

var focus: Node3D
var radius: float = 110.0
var tree_count: int = 0
var _groups: Dictionary = {} ## Vector2i -> Array[MultiMeshInstance3D]
var _meshes: Array[ArrayMesh] = []
var _material: ShaderMaterial
var _center: Vector2i = Vector2i(1 << 30, 1 << 30)

func _ready() -> void:
	_material = ShaderMaterial.new()
	_material.shader = load("res://assets/shaders/smooth_tree.gdshader") as Shader
	_meshes = [_build_pine(), _build_round(), _build_rock()]

func _process(_delta: float) -> void:
	if focus == null:
		return
	var c: Vector2i = Vector2i(floori(focus.global_position.x / GROUP_SIZE), floori(focus.global_position.z / GROUP_SIZE))
	if c == _center:
		return
	_center = c
	var reach: int = ceili(radius / GROUP_SIZE)
	for k: Vector2i in _groups.keys():
		if absi(k.x - c.x) > reach or absi(k.y - c.y) > reach:
			for n: Node in _groups[k]:
				tree_count -= (n as MultiMeshInstance3D).multimesh.instance_count
				n.queue_free()
			_groups.erase(k)
	for gx: int in range(c.x - reach, c.x + reach + 1):
		for gz: int in range(c.y - reach, c.y + reach + 1):
			if not _groups.has(Vector2i(gx, gz)):
				_groups[Vector2i(gx, gz)] = _build_group(gx, gz)

func _build_group(gx: int, gz: int) -> Array:
	var xf: Array[Array] = [[], [], []]
	for cx: int in range(gx * GROUP_CELLS, (gx + 1) * GROUP_CELLS):
		for cz: int in range(gz * GROUP_CELLS, (gz + 1) * GROUP_CELLS):
			var t: Dictionary = TerrainGen.tree_in_cell(cx, cz)
			if t.is_empty():
				_add_rock(xf[2], cx, cz)
				continue
			var px: float = float(t["x"]) + 0.5
			var pz: float = float(t["z"]) + 0.5
			var hsh: int = TerrainGen.mix3(cx, cz, 77)
			var sc: float = 0.75 + float(t["top"] - t["ground"] - 4) * 0.09 + float(hsh % 100) / 400.0
			var yaw: float = float((hsh >> 8) % 360) * PI / 180.0
			var kind: int = 0 if int(t["kind"]) < 2 else 1
			var basis: Basis = Basis(Vector3.UP, yaw).scaled(Vector3(sc, sc * (0.9 + float((hsh >> 4) % 20) / 100.0), sc))
			xf[kind].append(Transform3D(basis, Vector3(px, TerrainGen.height_f(px, pz) - 0.15, pz)))
	var out: Array[MultiMeshInstance3D] = []
	for kind: int in range(3):
		var list: Array = xf[kind]
		if list.is_empty():
			continue
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _meshes[kind]
		mm.instance_count = list.size()
		for i: int in range(list.size()):
			mm.set_instance_transform(i, list[i] as Transform3D)
		var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = _material
		add_child(mi)
		out.append(mi)
		tree_count += list.size()
	return out

## Scatter a rock in this cell: small stones on flat land, big outcrops on steep ground and mountains.
static func _add_rock(list: Array, cx: int, cz: int) -> void:
	var hsh: int = TerrainGen.mix3(cx, cz, 4242)
	var px: float = float(cx * TerrainGen.TREE_CELL) + float(hsh % 70) / 10.0
	var pz: float = float(cz * TerrainGen.TREE_CELL) + float((hsh >> 7) % 70) / 10.0
	var h: float = TerrainGen.height_f(px, pz)
	if h < 1.5:
		return
	var slope: float = absf(TerrainGen.height_f(px + 2.0, pz) - h) + absf(TerrainGen.height_f(px, pz + 2.0) - h)
	var chance: int = 6 + int(clampf(slope * 10.0, 0.0, 40.0)) + (14 if h > 60.0 else 0)
	if (hsh >> 14) % 100 >= chance:
		return
	var big: bool = slope > 1.2 or (hsh >> 20) % 12 == 0
	var sc: float = (2.2 + float((hsh >> 22) % 40) / 10.0) if big else (0.35 + float((hsh >> 22) % 60) / 40.0)
	var basis: Basis = Basis(Vector3.UP, float(hsh % 628) / 100.0).scaled(Vector3(sc * 1.2, sc * (0.7 + float((hsh >> 9) % 40) / 100.0), sc))
	list.append(Transform3D(basis, Vector3(px, h - sc * 0.25, pz)))

# --- mesh building -------------------------------------------------------------------------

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

static func _finish(st: TreeBuf) -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = st.verts
	arrays[Mesh.ARRAY_NORMAL] = st.norms
	arrays[Mesh.ARRAY_COLOR] = st.cols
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

## Broadleaf: forked trunk, five limbs with twigs and small crown clumps (about 330 triangles).
static func _build_round() -> ArrayMesh:
	var st: TreeBuf = _new_state()
	var bark: Color = Color(0.36, 0.25, 0.15)
	var green: Color = Color(0.24, 0.50, 0.14)
	_limb(st, Vector3(0, 0, 0), Vector3(0.1, 2.2, 0), 0.34, 0.22, bark)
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
		_blob(st, tip + Vector3(0, 0.5, 0), Vector3(1.15, 0.85, 1.15), green * (0.9 + 0.1 * float(k % 3)))
		_blob(st, tw + Vector3(0, 0.3, 0), Vector3(0.8, 0.6, 0.8), green * 1.1)
	_blob(st, fork + Vector3(0, 2.1, 0), Vector3(1.3, 0.9, 1.3), green)
	return _finish(st)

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
	return _finish(st)
