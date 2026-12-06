class_name SmoothTerrain
extends Node3D
## Smooth Surface Nets terrain around the focus (CR-10 draft). Near chunks have collision; far rings use bigger cells and none.

const RINGS: Array[Dictionary] = [
	{"scale": 1.0, "n": 16, "from": 0.0, "to": 48.0},
	{"scale": 2.0, "n": 32, "from": 48.0, "to": 128.0},
	{"scale": 4.0, "n": 64, "from": 128.0, "to": 320.0},
	{"scale": 8.0, "n": 64, "from": 320.0, "to": 704.0},
	{"scale": 16.0, "n": 64, "from": 704.0, "to": 1700.0},
	{"scale": 32.0, "n": 32, "from": 1700.0, "to": 3700.0},
	{"scale": 64.0, "n": 32, "from": 3700.0, "to": 11200.0},
]
const MAX_WORKERS: int = 2 ## chunk meshes built at the same time on the worker pool
const MAX_APPLY_PER_FRAME: int = 3

var focus: Node3D
var chunks: Dictionary = {} ## Vector4i(ring, cx, cy, cz) -> MeshInstance3D
var build_ms_total: float = 0.0
var build_count: int = 0
var verts_total: int = 0
var tris_total: int = 0
var _material: ShaderMaterial
var _center: Vector2i = Vector2i(1 << 30, 1 << 30)
var _queue: Array[Vector4i] = []
var _inflight: Dictionary = {} ## Vector4i -> {task:int, data:Dictionary, ms:float}
var _col_columns: Dictionary = {}

func _ready() -> void:
	_material = ShaderMaterial.new()
	_material.shader = load("res://assets/shaders/smooth_terrain.gdshader") as Shader
	var vc: PackedVector2Array = PackedVector2Array()
	for v: Vector3 in TerrainGen.VOLCANOES:
		vc.append(Vector2(v.x, v.z))
	_material.set_shader_parameter("volcanoes", vc)
	_material.set_shader_parameter("volcano_r", TerrainGen.VOLCANO_R)

func _process(_delta: float) -> void:
	if focus == null:
		return
	var c: Vector2i = Vector2i(floori(focus.global_position.x / 16.0), floori(focus.global_position.z / 16.0))
	if c != _center:
		_center = c
		_plan()
	_collect_done()
	while not _queue.is_empty() and _inflight.size() < MAX_WORKERS:
		_launch(_queue.pop_front())

## True when the near chunk column under a world position has collision.
func has_ground(p: Vector3) -> bool:
	var cx: int = floori(p.x / 16.0)
	var cz: int = floori(p.z / 16.0)
	return _col_columns.has(Vector2i(cx, cz))

## True when nothing is waiting to be built.
func is_settled() -> bool:
	return _queue.is_empty() and _inflight.is_empty()

func _plan() -> void:
	var fp: Vector3 = focus.global_position
	var want: Dictionary = {}
	for r: int in range(RINGS.size()):
		var sc: float = RINGS[r]["scale"]
		var size: float = float(RINGS[r]["n"]) * sc
		var from: float = RINGS[r]["from"]
		var to: float = RINGS[r]["to"]
		var gx0: int = floori((fp.x - to) / size)
		var gx1: int = floori((fp.x + to) / size)
		var gz0: int = floori((fp.z - to) / size)
		var gz1: int = floori((fp.z + to) / size)
		for gx: int in range(gx0, gx1 + 1):
			for gz: int in range(gz0, gz1 + 1):
				var cx: float = (float(gx) + 0.5) * size
				var cz: float = (float(gz) + 0.5) * size
				var d: float = maxf(absf(cx - fp.x), absf(cz - fp.z))
				if d >= to + size * 0.5 or d + size * 0.5 <= from:
					continue
				if TerrainGen.height_f(cx, cz) < -30.0 and r > 1 and not TerrainGen.near_islet(cx, cz, size):
					continue
				var hmin: float = 1.0e9
				var hmax: float = -1.0e9
				for a: int in range(3):
					for b: int in range(3):
						var h: float = TerrainGen.height_f((float(gx) + float(a) * 0.5) * size, (float(gz) + float(b) * 0.5) * size)
						hmin = minf(hmin, h)
						hmax = maxf(hmax, h)
				var y0: int = floori((hmin - 3.0 * sc) / size)
				var y1: int = floori((hmax + 3.0 * sc) / size)
				for gy: int in range(y0, y1 + 1):
					want[Vector4i(r, gx, gy, gz)] = true
	for k: Vector4i in chunks.keys():
		if not want.has(k):
			(chunks[k] as MeshInstance3D).queue_free()
			chunks.erase(k)
			if k.x == 0:
				_col_columns.erase(Vector2i(k.y, k.w))
	_queue.clear()
	var todo: Array[Vector4i] = []
	for k: Vector4i in want.keys():
		if not chunks.has(k) and not _inflight.has(k):
			todo.append(k)
	todo.sort_custom(func(a: Vector4i, b: Vector4i) -> bool: return _dist(a, fp) < _dist(b, fp))
	_queue = todo

func _dist(k: Vector4i, fp: Vector3) -> float:
	var size: float = float(RINGS[k.x]["n"]) * float(RINGS[k.x]["scale"])
	return Vector2((float(k.y) + 0.5) * size - fp.x, (float(k.w) + 0.5) * size - fp.z).length()

## Starts a chunk mesh on the worker pool (SurfaceNets.build touches no scene nodes).
func _launch(k: Vector4i) -> void:
	var sc: float = RINGS[k.x]["scale"]
	var size: float = float(RINGS[k.x]["n"]) * sc
	var job: Dictionary = {"data": {}, "ms": 0.0}
	var org: Vector3 = Vector3(float(k.y) * size, float(k.z) * size, float(k.w) * size)
	var n: int = RINGS[k.x]["n"] as int
	job["task"] = WorkerThreadPool.add_task(func() -> void:
		var t0: int = Time.get_ticks_usec()
		job["data"] = SurfaceNets.build(org, sc, n)
		job["ms"] = float(Time.get_ticks_usec() - t0) / 1000.0)
	_inflight[k] = job

## Applies finished worker meshes, a few per frame.
func _collect_done() -> void:
	var applied: int = 0
	for k: Vector4i in _inflight.keys():
		if applied >= MAX_APPLY_PER_FRAME:
			break
		var job: Dictionary = _inflight[k]
		if not WorkerThreadPool.is_task_completed(job["task"] as int):
			continue
		WorkerThreadPool.wait_for_task_completion(job["task"] as int)
		_inflight.erase(k)
		build_ms_total += job["ms"] as float
		build_count += 1
		_apply(k, job["data"] as Dictionary)
		applied += 1

## Builds the mesh node and collision from a finished chunk.
func _apply(k: Vector4i, data: Dictionary) -> void:
	var sc: float = RINGS[k.x]["scale"]
	var size: float = float(RINGS[k.x]["n"]) * sc
	if data.is_empty():
		if k.x == 0:
			_col_columns[Vector2i(k.y, k.w)] = true
		return
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = data["verts"]
	arrays[Mesh.ARRAY_NORMAL] = data["norms"]
	arrays[Mesh.ARRAY_INDEX] = data["idx"]
	verts_total += (data["verts"] as PackedVector3Array).size()
	tris_total += (data["idx"] as PackedInt32Array).size() / 3
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, _material)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.custom_aabb = AABB(Vector3(float(k.y) * size, float(k.z) * size, float(k.w) * size), Vector3.ONE * size)
	add_child(mi)
	chunks[k] = mi
	if k.x == 0:
		var body: StaticBody3D = StaticBody3D.new()
		var shape: CollisionShape3D = CollisionShape3D.new()
		shape.shape = mesh.create_trimesh_shape()
		body.add_child(shape)
		mi.add_child(body)
		_col_columns[Vector2i(k.y, k.w)] = true
