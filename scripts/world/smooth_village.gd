class_name SmoothVillage
extends Node3D
## One abandoned old-style village (stone, timber, thatch; no cement or brick) placed on the flattest ground near a search centre (CR-10/CR-11 draft). Built while the player is near.

## model, offset x, offset z, yaw degrees, scale, foundation (house footprint box)
const PIECES: Array = [
	["medieval_town-well", 0.0, 0.0, 0.0, 1.0, false],
	["medieval_thatched-cottage", 9.0, -6.0, 200.0, 1.0, true],
	["medieval_timber-house-small", -10.0, -5.0, 160.0, 1.0, true],
	["medieval_timber-house-medium", -2.0, 12.0, 20.0, 1.0, true],
	["medieval_farmhouse-and-barn", 17.0, 9.0, 255.0, 1.0, true],
	["andean_stone-dwelling", -15.0, 8.0, 100.0, 1.0, true],
	["andean_stone-granary", 8.0, 15.0, 330.0, 1.0, true],
	["andean_raised-storehouse", -9.0, 18.0, 10.0, 1.0, false],
	["medieval_hay-bale", 5.0, -2.0, 30.0, 1.0, false],
	["medieval_hay-bale", 6.5, -1.0, 80.0, 1.0, false],
	["medieval_barrel", 2.0, 3.0, 0.0, 1.0, false],
	["medieval_crate-stack", -4.0, 3.0, 40.0, 1.0, false],
	["medieval_hand-cart", 3.0, -4.0, 70.0, 1.0, false],
	["medieval_chicken-coop", 14.0, -3.0, 300.0, 1.0, false],
	["medieval_fence-run", -6.0, -10.0, 90.0, 1.0, false],
	["medieval_fence-run", -6.0, -14.0, 90.0, 1.0, false],
	["andean_stone-corral-wall", 10.0, 22.0, 0.0, 1.0, false],
	["medieval_dead-tree", -18.0, -2.0, 120.0, 1.0, false],
	["medieval_oak-tree", 20.0, -12.0, 0.0, 1.3, false],
	["viking_stone-cairn", 0.0, -12.0, 0.0, 1.0, false],
]

var focus: Node3D
var site: Vector3 = Vector3.ZERO
var search_center: Vector2 = Vector2(-6200.0, 0.0)
var search_radius: float = 500.0
var built: bool = false

func _ready() -> void:
	site = find_site(search_center, search_radius)
	TerrainGen.clear_zones.append(Vector3(site.x, site.z, 30.0))

## Flattest land spot (height 6 to 40 m, no water) on a coarse grid around the centre.
static func find_site(center: Vector2, radius: float) -> Vector3:
	var best: Vector3 = Vector3(center.x, 0.0, center.y)
	var best_score: float = 1e9
	var step: float = 24.0
	var n: int = int(radius / step)
	for i: int in range(-n, n + 1):
		for j: int in range(-n, n + 1):
			var x: float = center.x + float(i) * step
			var z: float = center.y + float(j) * step
			var h: float = TerrainGen.height_f(x, z)
			if h < 6.0 or h > 40.0:
				continue
			var lo: float = h
			var hi: float = h
			for a: int in range(8):
				var ang: float = TAU * float(a) / 8.0
				var hh: float = TerrainGen.height_f(x + cos(ang) * 26.0, z + sin(ang) * 26.0)
				lo = minf(lo, hh)
				hi = maxf(hi, hh)
			if lo < 3.0:
				continue
			var score: float = hi - lo
			if score < best_score:
				best_score = score
				best = Vector3(x, h, z)
	return best

func _process(_delta: float) -> void:
	if focus == null:
		return
	var d: float = Vector2(focus.global_position.x - site.x, focus.global_position.z - site.z).length()
	if d < 260.0 and not built:
		_build()
	elif d > 420.0 and built:
		for c: Node in get_children():
			c.queue_free()
		built = false

func _build() -> void:
	built = true
	var base_h: float = TerrainGen.height_f(site.x, site.z)
	for p: Array in PIECES:
		var res: PackedScene = load("res://assets/village/%s.glb" % str(p[0])) as PackedScene
		var node: Node3D = res.instantiate() as Node3D
		var x: float = site.x + float(p[1])
		var z: float = site.z + float(p[2])
		var yaw: float = deg_to_rad(float(p[3]))
		var sc: float = float(p[4])
		var aabb: AABB = _aabb_of(node)
		var low: float = 1e9
		var half: Vector3 = aabb.size * 0.5 * sc
		var rot: Basis = Basis(Vector3.UP, yaw)
		for cx: float in [-1.0, 0.0, 1.0]:
			for cz: float in [-1.0, 0.0, 1.0]:
				var off: Vector3 = rot * Vector3(cx * half.x, 0.0, cz * half.z)
				low = minf(low, TerrainGen.height_f(x + off.x, z + off.z))
		var y: float = low - 0.12 if bool(p[5]) else TerrainGen.height_f(x, z) - 0.04
		node.transform = Transform3D(rot.scaled(Vector3(sc, sc, sc)), Vector3(x, y, z))
		add_child(node)
		if bool(p[5]):
			var fb: MeshInstance3D = MeshInstance3D.new()
			var bm: BoxMesh = BoxMesh.new()
			bm.size = Vector3(aabb.size.x * sc * 1.02, 1.6, aabb.size.z * sc * 1.02)
			fb.mesh = bm
			var mat: StandardMaterial3D = StandardMaterial3D.new()
			mat.albedo_color = Color(0.40, 0.37, 0.33)
			mat.roughness = 1.0
			fb.material_override = mat
			fb.transform = Transform3D(rot, Vector3(x, y - 0.7, z) + rot * Vector3(aabb.get_center().x * sc, 0.0, aabb.get_center().z * sc))
			add_child(fb)

## Combined bounding box of all meshes under a node, in the node's local space.
static func _aabb_of(root: Node3D) -> AABB:
	var result: AABB = AABB()
	var first: bool = true
	var stack: Array = [root]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		stack.append_array(c.get_children())
		if c is MeshInstance3D:
			var mi: MeshInstance3D = c as MeshInstance3D
			var t: Transform3D = mi.transform
			var par: Node = mi.get_parent()
			while par != null and par != root.get_parent() and par is Node3D:
				t = (par as Node3D).transform * t
				par = par.get_parent()
			var bb: AABB = t * mi.mesh.get_aabb()
			result = bb if first else result.merge(bb)
			first = false
	return result
