class_name SmoothGrass
extends Node3D
## Grass tufts around the player for the smooth terrain (CR-10 draft): one MultiMesh per 16 m square, blades bend in the wind.

const GROUP: float = 40.0
const STEP: float = 0.55

var focus: Node3D
var radius: float = 40.0
var density: float = 1.0
var tuft_count: int = 0
var _groups: Dictionary = {} ## Vector2i -> MultiMeshInstance3D
var _mesh: ArrayMesh
var _material: ShaderMaterial
var _center: Vector2i = Vector2i(1 << 30, 1 << 30)

func _ready() -> void:
	_material = ShaderMaterial.new()
	_material.shader = load("res://assets/shaders/smooth_grass.gdshader") as Shader
	_mesh = _build_tuft()

func _process(_delta: float) -> void:
	if focus == null:
		return
	_material.set_shader_parameter("player_pos", focus.global_position)
	var c: Vector2i = Vector2i(floori(focus.global_position.x / GROUP), floori(focus.global_position.z / GROUP))
	if c == _center:
		return
	_center = c
	var reach: int = ceili(radius / GROUP)
	for k: Vector2i in _groups.keys():
		if absi(k.x - c.x) > reach or absi(k.y - c.y) > reach:
			tuft_count -= (_groups[k] as MultiMeshInstance3D).multimesh.instance_count
			(_groups[k] as Node).queue_free()
			_groups.erase(k)
	var built: int = 0
	for gx: int in range(c.x - reach, c.x + reach + 1):
		for gz: int in range(c.y - reach, c.y + reach + 1):
			if not _groups.has(Vector2i(gx, gz)) and built < 2:
				_groups[Vector2i(gx, gz)] = _build_group(gx, gz)
				built += 1
	if built >= 2:
		_center = Vector2i(1 << 30, 1 << 30)

## Build one group: jittered grid, only on gentle grass ground.
func _build_group(gx: int, gz: int) -> MultiMeshInstance3D:
	var xf: Array[Transform3D] = []
	var step: float = STEP / sqrt(density)
	var n: int = int(GROUP / step)
	for i: int in range(n):
		for j: int in range(n):
			var hsh: int = TerrainGen.mix3(gx * 64 + i, gz * 64 + j, 913)
			var px: float = float(gx) * GROUP + (float(i) + float(hsh % 100) / 100.0) * step
			var pz: float = float(gz) * GROUP + (float(j) + float((hsh >> 7) % 100) / 100.0) * step
			var h: float = TerrainGen.height_f(px, pz)
			if h < 3.2 or h > 130.0 or TerrainGen.volcano_t(px, pz) < 0.85:
				continue
			var bwg: Vector2 = TerrainGen.biome_w(px, pz)
			if bwg.x > 0.35 or bwg.y > 0.35:
				continue
			var slope: float = absf(TerrainGen.height_f(px + 1.5, pz) - h) + absf(TerrainGen.height_f(px, pz + 1.5) - h)
			if slope > 1.1:
				continue
			var sc: float = 0.7 + float((hsh >> 14) % 60) / 100.0
			var basis: Basis = Basis(Vector3.UP, float(hsh % 628) / 100.0).scaled(Vector3(sc, sc, sc))
			xf.append(Transform3D(basis, Vector3(px, h - 0.03, pz)))
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _mesh
	mm.instance_count = xf.size()
	for k: int in range(xf.size()):
		mm.set_instance_transform(k, xf[k])
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = _material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	tuft_count += xf.size()
	return mi

## Tuft of 5 curved blades, 10 triangles. Vertex colour alpha is blade height fraction for the wind.
static func _build_tuft() -> ArrayMesh:
	var verts: PackedVector3Array = PackedVector3Array()
	var norms: PackedVector3Array = PackedVector3Array()
	var cols: PackedColorArray = PackedColorArray()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	for b: int in range(5):
		var a: float = TAU * float(b) / 5.0 + rng.randf() * 0.5
		var d: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var side: Vector3 = Vector3(-d.z, 0.0, d.x)
		var hgt: float = 0.30 + rng.randf() * 0.25
		var lean: Vector3 = d * (0.08 + rng.randf() * 0.12)
		var base: Vector3 = d * 0.06
		var w: float = 0.035
		var tip: Vector3 = base + lean + Vector3(0, hgt, 0)
		var mid: Vector3 = base + lean * 0.3 + Vector3(0, hgt * 0.55, 0)
		var shade: float = 0.75 + rng.randf() * 0.5
		var gc: Color = Color(0.20, 0.45, 0.12) * shade
		var quads: Array = [[base - side * w, base + side * w, mid - side * w * 0.6, mid + side * w * 0.6, 0.0, 0.55], [mid - side * w * 0.6, mid + side * w * 0.6, tip, tip, 0.55, 1.0]]
		for q: Array in quads:
			var p0: Vector3 = q[0]
			var p1: Vector3 = q[1]
			var p2: Vector3 = q[2]
			var p3: Vector3 = q[3]
			var t0: float = q[4]
			var t1: float = q[5]
			for tri: Array in [[p0, p1, p2, t0, t0, t1], [p1, p3, p2, t0, t1, t1]]:
				for v: int in range(3):
					verts.append(tri[v])
					norms.append(Vector3.UP)
					var f: float = tri[3 + v]
					cols.append(Color(gc.r * (0.6 + 0.6 * f), gc.g * (0.6 + 0.6 * f), gc.b, f))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
