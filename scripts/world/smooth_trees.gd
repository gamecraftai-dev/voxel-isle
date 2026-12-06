class_name SmoothTrees
extends Node3D
## Natural low-poly trees for the smooth terrain (CR-10 draft). Same planting rule as the voxel trees (TerrainGen.tree_in_cell), drawn with one merged mesh (one draw call) per 112 m square.

const GROUP_CELLS: int = 16
const GROUP_SIZE: float = float(GROUP_CELLS * TerrainGen.TREE_CELL)

var focus: Node3D
var radius: float = 110.0
var tree_count: int = 0
var _groups: Dictionary = {} ## Vector2i -> Array[MeshInstance3D]
var _arrays: Array = []
var _meshes: Array[ArrayMesh] = []
var _material: ShaderMaterial
var _center: Vector2i = Vector2i(1 << 30, 1 << 30)

func _ready() -> void:
	_material = ShaderMaterial.new()
	_material.shader = load("res://assets/shaders/smooth_tree.gdshader") as Shader
	_meshes = [TreeMeshes._build_pine(), TreeMeshes._build_round(), TreeMeshes._build_birch(), TreeMeshes._build_palm(), TreeMeshes._build_rock()]
	for m: ArrayMesh in _meshes:
		var a: Array = m.surface_get_arrays(0)
		if a[Mesh.ARRAY_INDEX] == null:
			var seq: PackedInt32Array = PackedInt32Array()
			for i: int in range((a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()):
				seq.append(i)
			a[Mesh.ARRAY_INDEX] = seq
		_arrays.append(a)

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
				tree_count -= int(n.get_meta("trees", 0))
				n.queue_free()
			_groups.erase(k)
	for gx: int in range(c.x - reach, c.x + reach + 1):
		for gz: int in range(c.y - reach, c.y + reach + 1):
			if not _groups.has(Vector2i(gx, gz)):
				_groups[Vector2i(gx, gz)] = _build_group(gx, gz)

func _build_group(gx: int, gz: int) -> Array:
	var xf: Array[Array] = [[], [], [], [], []]
	for cx: int in range(gx * GROUP_CELLS, (gx + 1) * GROUP_CELLS):
		for cz: int in range(gz * GROUP_CELLS, (gz + 1) * GROUP_CELLS):
			if TerrainGen.in_clear_zone(float(cx * TerrainGen.TREE_CELL), float(cz * TerrainGen.TREE_CELL)):
				continue
			var t: Dictionary = TerrainGen.tree_in_cell(cx, cz)
			if t.is_empty():
				_add_rock(xf[4], cx, cz)
				continue
			var px: float = float(t["x"]) + 0.5
			var pz: float = float(t["z"]) + 0.5
			var hsh: int = TerrainGen.mix3(cx, cz, 77)
			var sc: float = 0.75 + float(t["top"] - t["ground"] - 4) * 0.09 + float(hsh % 100) / 400.0
			var yaw: float = float((hsh >> 8) % 360) * PI / 180.0
			var kind: int = _species(int(t["kind"]), float(t["ground"]), hsh)
			var basis: Basis = Basis(Vector3.UP, yaw).scaled(Vector3(sc, sc * (0.9 + float((hsh >> 4) % 20) / 100.0), sc))
			xf[kind].append(Transform3D(basis, Vector3(px, TerrainGen.height_f(px, pz) - 0.15, pz)))
	var out: Array[MeshInstance3D] = []
	var baked: MeshInstance3D = _bake(xf)
	if baked != null:
		add_child(baked)
		out.append(baked)
	return out

## Merges every instance of every species in a group into ONE mesh and one draw call (one material for all species).
func _bake(xf: Array[Array]) -> MeshInstance3D:
	var verts: PackedVector3Array = PackedVector3Array()
	var norms: PackedVector3Array = PackedVector3Array()
	var cols: PackedColorArray = PackedColorArray()
	var uvs: PackedVector2Array = PackedVector2Array()
	var idx: PackedInt32Array = PackedInt32Array()
	var count: int = 0
	for kind: int in range(5):
		var src: Array = _arrays[kind]
		var sv: PackedVector3Array = src[Mesh.ARRAY_VERTEX]
		var sn: PackedVector3Array = src[Mesh.ARRAY_NORMAL]
		var sc: PackedColorArray = src[Mesh.ARRAY_COLOR]
		var su: PackedVector2Array = src[Mesh.ARRAY_TEX_UV]
		var si: PackedInt32Array = src[Mesh.ARRAY_INDEX]
		for t: Transform3D in xf[kind]:
			var base: int = verts.size()
			verts.append_array(t * sv)
			norms.append_array(Transform3D(t.basis.orthonormalized(), Vector3.ZERO) * sn)
			cols.append_array(sc)
			uvs.append_array(su)
			var n0: int = idx.size()
			idx.append_array(si)
			for i: int in range(n0, idx.size()):
				idx[i] += base
			count += 1
	if count == 0:
		return null
	tree_count += count
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, _material)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.set_meta("trees", count)
	mi.visibility_range_end = radius + 40.0
	return mi

## Species by height and hash: palms on the low coast, conifers and oaks inland, some birch.
static func _species(k: int, ground: float, hsh: int) -> int:
	if ground < 7.0:
		return 3 if (hsh >> 3) % 3 != 0 else 1
	if ground > 60.0:
		return 0
	if k < 2:
		return 0
	return 2 if (hsh >> 11) % 3 == 0 else 1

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
	list.append(Transform3D(basis, Vector3(px, h - sc * (0.25 + minf(slope, 3.0) * 0.5), pz)))

