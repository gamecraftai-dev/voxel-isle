class_name SmoothProps
extends Node3D
## Desert and frozen biome props (cacti, yucca, palms, snag, hoodoos; spruce, pines, snow boulders, drifts, icicles) scattered from the same hash rules as trees. One MultiMesh per prop kind per 96 m group (CR-10 draft).

const GROUP: float = 96.0
const CELL: float = 8.0
const DESERT: Array[Dictionary] = [
	{"file": "d_columnar-cactus", "h": 6.0, "w": 14},
	{"file": "d_saguaro", "h": 7.0, "w": 6},
	{"file": "d_barrel-cactus", "h": 1.0, "w": 18},
	{"file": "d_yucca", "h": 2.2, "w": 18},
	{"file": "d_date-palm-mature", "h": 9.0, "w": 6},
	{"file": "d_dead-desert-snag", "h": 4.5, "w": 10},
	{"file": "d_boulder-cluster", "h": 2.6, "w": 16},
	{"file": "d_hoodoo-trio", "h": 8.0, "w": 5},
]
const ICE: Array[Dictionary] = [
	{"file": "i_alpine-spruce", "h": 11.0, "w": 22},
	{"file": "i_snow-laden-spruce", "h": 10.0, "w": 22},
	{"file": "i_wind-flagged-spruce", "h": 8.0, "w": 10},
	{"file": "i_dwarf-mountain-pine", "h": 2.4, "w": 14},
	{"file": "i_snow-boulder", "h": 2.5, "w": 14},
	{"file": "i_snowbank-drift", "h": 1.4, "w": 12},
	{"file": "i_icicle-cluster", "h": 3.0, "w": 6},
]

var focus: Node3D
var radius: float = 150.0
var prop_count: int = 0
var _groups: Dictionary = {} ## Vector2i -> Array[MultiMeshInstance3D]
var _meshes: Dictionary = {} ## file -> {mesh, scale, lift}
var _vcol: StandardMaterial3D
var _center: Vector2i = Vector2i(1 << 30, 1 << 30)

func _ready() -> void:
	for d: Dictionary in DESERT:
		_load(d["file"] as String, d["h"] as float)
	for d2: Dictionary in ICE:
		_load(d2["file"] as String, d2["h"] as float)

## Loads one prop GLB and works out the scale that gives it the wanted height.
func _load(file: String, height: float) -> void:
	var scene: PackedScene = load("res://assets/props/%s.glb" % file) as PackedScene
	if scene == null:
		return
	var root: Node = scene.instantiate()
	var found: MeshInstance3D = _first_mesh(root)
	if found != null and found.mesh != null:
		var aabb: AABB = found.mesh.get_aabb()
		var s: float = height / maxf(aabb.size.y, 0.01)
		_meshes[file] = {"mesh": found.mesh, "scale": s, "lift": -aabb.position.y * s}
	root.free()

func _first_mesh(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n as MeshInstance3D
	for c: Node in n.get_children():
		var r: MeshInstance3D = _first_mesh(c)
		if r != null:
			return r
	return null

func _process(_delta: float) -> void:
	if focus == null:
		return
	var c: Vector2i = Vector2i(floori(focus.global_position.x / GROUP), floori(focus.global_position.z / GROUP))
	if c == _center:
		return
	_center = c
	var reach: int = ceili(radius / GROUP)
	for k: Vector2i in _groups.keys():
		if absi(k.x - c.x) > reach or absi(k.y - c.y) > reach:
			for n: Node in _groups[k]:
				prop_count -= int(n.get_meta("count", 0))
				n.queue_free()
			_groups.erase(k)
	for gx: int in range(c.x - reach, c.x + reach + 1):
		for gz: int in range(c.y - reach, c.y + reach + 1):
			if not _groups.has(Vector2i(gx, gz)):
				_groups[Vector2i(gx, gz)] = _build_group(gx, gz)

func _pick(table: Array[Dictionary], r: int) -> Dictionary:
	var total: int = 0
	for d: Dictionary in table:
		total += d["w"] as int
	var v: int = r % total
	for d: Dictionary in table:
		v -= d["w"] as int
		if v < 0:
			return d
	return table[0]

func _build_group(gx: int, gz: int) -> Array:
	var lists: Dictionary = {}
	var n: int = int(GROUP / CELL)
	for i: int in range(n):
		for j: int in range(n):
			var cx: int = gx * n + i
			var cz: int = gz * n + j
			var hsh: int = TerrainGen.mix3(cx, cz, 9191)
			if hsh % 100 >= 40:
				continue
			var px: float = (float(cx) + float((hsh >> 8) % 100) / 100.0) * CELL
			var pz: float = (float(cz) + float((hsh >> 15) % 100) / 100.0) * CELL
			var bw: Vector2 = TerrainGen.biome_w(px, pz)
			var table: Array[Dictionary] = []
			if bw.x > 0.5:
				table = DESERT
			elif bw.y > 0.5:
				table = ICE
			if table.is_empty() or TerrainGen.in_clear_zone(px, pz):
				continue
			var h: float = TerrainGen.height_f(px, pz)
			var sl: float = absf(TerrainGen.height_f(px + 2.0, pz) - h) + absf(TerrainGen.height_f(px, pz + 2.0) - h)
			if h < 2.0 or sl > 1.6:
				continue
			var d: Dictionary = _pick(table, hsh >> 20)
			var file: String = d["file"] as String
			if not _meshes.has(file):
				continue
			var m: Dictionary = _meshes[file]
			var sc: float = (m["scale"] as float) * (0.8 + float((hsh >> 3) % 50) / 100.0)
			var basis: Basis = Basis(Vector3.UP, float(hsh % 628) / 100.0).scaled(Vector3(sc, sc, sc))
			if not lists.has(file):
				lists[file] = []
			(lists[file] as Array).append(Transform3D(basis, Vector3(px, h + (m["lift"] as float) * (sc / (m["scale"] as float)) - 0.1 - 0.1 * (d["h"] as float), pz)))
	var out: Array[MultiMeshInstance3D] = []
	for file: String in lists.keys():
		var list: Array = lists[file]
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = (_meshes[file] as Dictionary)["mesh"] as Mesh
		mm.instance_count = list.size()
		for k: int in range(list.size()):
			mm.set_instance_transform(k, list[k] as Transform3D)
		var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mi.multimesh = mm
		if file != "d_saguaro":
			mi.material_override = _vcol_material()
		mi.visibility_range_end = radius + 30.0
		mi.set_meta("count", list.size())
		add_child(mi)
		prop_count += list.size()
		out.append(mi)
	return out

## Shared material that shows the vertex colours baked into the prop GLBs.
func _vcol_material() -> StandardMaterial3D:
	if _vcol == null:
		_vcol = StandardMaterial3D.new()
		_vcol.vertex_color_use_as_albedo = true
		_vcol.roughness = 0.9
	return _vcol
