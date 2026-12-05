class_name TerrainWorld
extends Node3D
## Streams terrain chunks around a focus node. Meshing runs on one worker thread (GDD 17).
## LOD: columns within NEAR_RADIUS get full collision; farther ones are visual only.

const SIZE: int = ChunkMesher.SIZE
const NEAR_RADIUS: int = 6
const VIEW_RADIUS: int = 14
const MAX_APPLY_PER_FRAME: int = 3

var focus: Node3D
var chunks: Dictionary = {}
var _requested: Dictionary = {}
var _thread: Thread = Thread.new()
var _mutex: Mutex = Mutex.new()
var _sem: Semaphore = Semaphore.new()
var _jobs: Array[Vector3i] = []
var _done: Array[Dictionary] = []
var _quit: bool = false
var _material: StandardMaterial3D
var _last_center: Vector2i = Vector2i(1 << 30, 1 << 30)

func _ready() -> void:
	TerrainGen.setup()
	_material = StandardMaterial3D.new()
	_material.vertex_color_use_as_albedo = true
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	_thread.start(_worker)

func _exit_tree() -> void:
	_mutex.lock()
	_quit = true
	_mutex.unlock()
	_sem.post()
	_thread.wait_to_finish()

func _process(_delta: float) -> void:
	if focus != null:
		var c: Vector2i = chunk_of(focus.global_position)
		if c != _last_center:
			_last_center = c
			_queue_around(c)
	_apply_results()

## Chunk column coordinates containing a world position.
static func chunk_of(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / SIZE), floori(p.z / SIZE))

## Number of chunk columns currently loaded.
func loaded_count() -> int:
	return chunks.size()

## True when every column within the radius of the focus is loaded and no jobs are pending.
func is_settled() -> bool:
	_mutex.lock()
	var pending: int = _jobs.size() + _done.size()
	_mutex.unlock()
	return pending == 0 and not _requested.has("busy")

func _queue_around(c: Vector2i) -> void:
	var wanted: Array[Vector3i] = []
	for dx: int in range(-VIEW_RADIUS, VIEW_RADIUS + 1):
		for dz: int in range(-VIEW_RADIUS, VIEW_RADIUS + 1):
			var d2: int = dx * dx + dz * dz
			if d2 > VIEW_RADIUS * VIEW_RADIUS:
				continue
			var key: Vector2i = Vector2i(c.x + dx, c.y + dz)
			var near: int = 1 if d2 <= NEAR_RADIUS * NEAR_RADIUS else 0
			if chunks.has(key):
				continue
			if _requested.has(key):
				continue
			_requested[key] = true
			wanted.append(Vector3i(key.x, key.y, near * 1000000 + d2))
	wanted.sort_custom(func(a: Vector3i, b: Vector3i) -> bool: return (a.z % 1000000) < (b.z % 1000000))
	_mutex.lock()
	_jobs.clear()
	for w: Vector3i in wanted:
		_jobs.append(w)
	_mutex.unlock()
	# Anything requested but no longer wanted is dropped from the map so it can be asked again later.
	var keep: Dictionary = {}
	for w2: Vector3i in wanted:
		keep[Vector2i(w2.x, w2.y)] = true
	for k: Variant in _requested.keys():
		if not keep.has(k) and not chunks.has(k):
			_requested.erase(k)
	# Unload far columns.
	for k2: Variant in chunks.keys():
		var kk: Vector2i = k2
		if (kk - c).length_squared() > (VIEW_RADIUS + 2) * (VIEW_RADIUS + 2):
			(chunks[kk] as Node).queue_free()
			chunks.erase(kk)
			_requested.erase(kk)
	_sem.post()

func _worker() -> void:
	while true:
		_sem.wait()
		while true:
			_mutex.lock()
			if _quit:
				_mutex.unlock()
				return
			if _jobs.is_empty():
				_mutex.unlock()
				break
			var job: Vector3i = _jobs.pop_front()
			_mutex.unlock()
			var near: bool = (job.z % 1000000) <= NEAR_RADIUS * NEAR_RADIUS
			var data: Dictionary = ChunkMesher.build(job.x, job.y, near)
			data["key"] = Vector2i(job.x, job.y)
			_mutex.lock()
			_done.append(data)
			_mutex.unlock()

func _apply_results() -> void:
	var batch: Array[Dictionary] = []
	_mutex.lock()
	while not _done.is_empty() and batch.size() < MAX_APPLY_PER_FRAME:
		batch.append(_done.pop_front())
	_mutex.unlock()
	for data: Dictionary in batch:
		_add_chunk(data)

func _add_chunk(data: Dictionary) -> void:
	var key: Vector2i = data["key"]
	if chunks.has(key) or (data["verts"] as PackedVector3Array).is_empty():
		return
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = data["verts"]
	arrays[Mesh.ARRAY_NORMAL] = data["normals"]
	arrays[Mesh.ARRAY_COLOR] = data["colors"]
	arrays[Mesh.ARRAY_INDEX] = data["indices"]
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _material
	mi.position = Vector3(key.x * SIZE, 0, key.y * SIZE)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var faces: PackedVector3Array = data["faces"]
	if not faces.is_empty():
		var body: StaticBody3D = StaticBody3D.new()
		var cs: CollisionShape3D = CollisionShape3D.new()
		var shape: ConcavePolygonShape3D = ConcavePolygonShape3D.new()
		shape.set_faces(faces)
		cs.shape = shape
		body.add_child(cs)
		mi.add_child(body)
	add_child(mi)
	chunks[key] = mi
