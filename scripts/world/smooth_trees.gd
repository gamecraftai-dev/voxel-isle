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
	_meshes = [TreeMeshes._build_pine(), TreeMeshes._build_round(), TreeMeshes._build_birch(), TreeMeshes._build_palm(), TreeMeshes._build_rock()]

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
	var out: Array[MultiMeshInstance3D] = []
	for kind: int in range(5):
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
	list.append(Transform3D(basis, Vector3(px, h - sc * 0.25, pz)))

