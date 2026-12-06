class_name SmoothSeabed
extends Node3D
## Corals, algae, urchins and rocks on the sea floor around the player (CR-10 draft). One MultiMesh per kind per 64 m square. CC0 models from mint.gg, see docs/ASSETS.md.

const GROUP: float = 64.0
const CELL: float = 5.0
## name, min depth, max depth, chance percent, min scale, max scale
const KINDS: Array = [
	["table-coral", 2.0, 18.0, 9, 1.0, 2.2],
	["staghorn-coral", 2.0, 20.0, 9, 1.0, 2.0],
	["brain-coral", 3.0, 22.0, 6, 0.8, 1.6],
	["sea-fan-coral", 4.0, 30.0, 6, 1.0, 2.0],
	["green-algae-model", 2.0, 28.0, 14, 1.4, 3.2],
	["kelp-seaweed", 3.0, 30.0, 14, 1.6, 3.6],
	["sea-anemone", 2.0, 16.0, 4, 0.5, 1.0],
	["coral-reef-rock", 2.0, 40.0, 8, 1.0, 3.0],
	["purple-sea-urchin", 1.5, 15.0, 5, 0.3, 0.5],
]

var focus: Node3D
var radius: float = 64.0
var instance_count: int = 0
var _groups: Dictionary = {} ## Vector2i -> Array of MultiMeshInstance3D
var _meshes: Array[Mesh] = []
var _rest: Array[float] = [] ## model height offsets
var _center: Vector2i = Vector2i(1 << 30, 1 << 30)

func _ready() -> void:
	for k: Array in KINDS:
		var sc: Node = (load("res://assets/sea/%s.glb" % str(k[0])) as PackedScene).instantiate()
		var found: Mesh = null
		var stack: Array = [sc]
		while not stack.is_empty() and found == null:
			var c: Node = stack.pop_back()
			stack.append_array(c.get_children())
			if c is MeshInstance3D:
				found = (c as MeshInstance3D).mesh
		sc.free()
		_meshes.append(found)
		_rest.append(found.get_aabb().position.y if found != null else 0.0)

func _process(_delta: float) -> void:
	if focus == null:
		return
	var c: Vector2i = Vector2i(floori(focus.global_position.x / GROUP), floori(focus.global_position.z / GROUP))
	if c == _center:
		return
	_center = c
	var reach: int = ceili(radius / GROUP)
	for key: Vector2i in _groups.keys():
		if absi(key.x - c.x) > reach or absi(key.y - c.y) > reach:
			for n: Node in _groups[key]:
				instance_count -= (n as MultiMeshInstance3D).multimesh.instance_count
				n.queue_free()
			_groups.erase(key)
	for gx: int in range(c.x - reach, c.x + reach + 1):
		for gz: int in range(c.y - reach, c.y + reach + 1):
			if not _groups.has(Vector2i(gx, gz)):
				_groups[Vector2i(gx, gz)] = _build_group(gx, gz)

## Build one group: a jittered grid of candidate spots, each takes at most one kind by depth and chance.
func _build_group(gx: int, gz: int) -> Array:
	var lists: Array = []
	for k: int in range(KINDS.size()):
		lists.append([])
	var n: int = int(GROUP / CELL)
	for i: int in range(n):
		for j: int in range(n):
			var hsh: int = TerrainGen.mix3(gx * 40 + i, gz * 40 + j, 5151)
			var px: float = float(gx) * GROUP + (float(i) + float(hsh % 100) / 100.0) * CELL
			var pz: float = float(gz) * GROUP + (float(j) + float((hsh >> 7) % 100) / 100.0) * CELL
			var floor_y: float = TerrainGen.height_f(px, pz)
			var depth: float = -floor_y
			if depth < 1.5 or depth > 42.0:
				continue
			var slope: float = absf(TerrainGen.height_f(px + 1.5, pz) - floor_y) + absf(TerrainGen.height_f(px, pz + 1.5) - floor_y)
			if slope > 1.4:
				continue
			var roll: int = (hsh >> 14) % 100
			var acc: int = 0
			for k: int in range(KINDS.size()):
				var def: Array = KINDS[k]
				acc += int(def[3])
				if roll < acc:
					if depth >= float(def[1]) and depth <= float(def[2]):
						var sc: float = lerpf(float(def[4]), float(def[5]), float((hsh >> 21) % 100) / 100.0)
						var basis: Basis = Basis(Vector3.UP, float(hsh % 628) / 100.0).scaled(Vector3(sc, sc, sc))
						(lists[k] as Array).append(Transform3D(basis, Vector3(px, floor_y - _rest[k] * sc - 0.05, pz)))
					break
	var out: Array[MultiMeshInstance3D] = []
	for k: int in range(KINDS.size()):
		var list: Array = lists[k]
		if list.is_empty() or _meshes[k] == null:
			continue
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _meshes[k]
		mm.instance_count = list.size()
		for q: int in range(list.size()):
			mm.set_instance_transform(q, list[q] as Transform3D)
		var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = radius + 20.0
		add_child(mi)
		out.append(mi)
		instance_count += list.size()
	return out
