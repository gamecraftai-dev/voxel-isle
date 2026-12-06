class_name TerrainWorld
extends Node3D
## Streams terrain around a focus node. Detailed 16x16 columns inside the render distance, coarse LOD tiles beyond (GDD 11.1).
## Meshing runs on one worker thread (GDD 17). Columns within NEAR_RADIUS get collision; all others are visual only.

const SIZE: int = ChunkMesher.SIZE
const NEAR_RADIUS: int = 3
const LOD_RADIUS_BLOCKS: int = 1100
const LOD_SIZE: int = LodMesher.TILE
const MAX_APPLY_PER_FRAME: int = 3
const APPLY_BUDGET_USEC: int = 4000 ## stop applying meshes after 4 ms in a frame (at least one is always applied)

var focus: Node3D
var chunks: Dictionary = {}
var lod_tiles: Dictionary = {}
## Render distance in chunks (GDD 11.1: 2 to 6). Settings will drive this; Medium default is 4.
var render_distance: int = 4
var _requested: Dictionary = {}
var _coll: Dictionary = {} ## chunk key -> true when that column was built with collision
var _lod_requested: Dictionary = {}
var _thread: Thread = Thread.new()
var _mutex: Mutex = Mutex.new()
var _sem: Semaphore = Semaphore.new()
var _jobs: Array[Vector3i] = []
var _lod_jobs: Array[Vector2i] = []
var _rebuild_jobs: Array[Vector3i] = []
var _done: Array[Dictionary] = []
var _busy: bool = false
var _quit: bool = false
var _material: Material
var _lod_material: StandardMaterial3D
var _last_center: Vector2i = Vector2i(1 << 30, 1 << 30)

func _ready() -> void:
	TerrainGen.setup()
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = load("res://assets/shaders/terrain_atlas.gdshader") as Shader
	sm.set_shader_parameter("atlas", load("res://assets/textures/atlas.png") as Texture2D)
	_material = sm
	_lod_material = StandardMaterial3D.new()
	_lod_material.vertex_color_use_as_albedo = true
	_lod_material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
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

## Number of detailed chunk columns currently loaded.
## True when the column under a world position is built and already has collision.
func has_ground(p: Vector3) -> bool:
	var k: Vector2i = chunk_of(p)
	return chunks.has(k) and _coll.get(k, false)

func loaded_count() -> int:
	return chunks.size()

## Number of far LOD tiles currently loaded.
func lod_count() -> int:
	return lod_tiles.size()

## Changes the render distance (clamped to 2..6) and refreshes what is loaded.
func set_render_distance(chunks_count: int) -> void:
	render_distance = clampi(chunks_count, 2, 6)
	_last_center = Vector2i(1 << 30, 1 << 30)

## Sets one block (AIR breaks it), then rebuilds the chunk and any neighbour chunk it touches. Returns the chunk key.
func edit_block(x: int, y: int, z: int, block: int) -> Vector2i:
	var key: Vector2i = BlockEdits.set_block(x, y, z, block)
	var lx: int = x - key.x * SIZE
	var lz: int = z - key.y * SIZE
	var touched: Array[Vector2i] = [key]
	if lx == 0:
		touched.append(key + Vector2i(-1, 0))
	if lx == SIZE - 1:
		touched.append(key + Vector2i(1, 0))
	if lz == 0:
		touched.append(key + Vector2i(0, -1))
	if lz == SIZE - 1:
		touched.append(key + Vector2i(0, 1))
	_mutex.lock()
	for k: Vector2i in touched:
		if (chunks.has(k) or _requested.has(k)) and not _has_rebuild(k):
			var d: Vector2i = k - _last_center if _last_center.x != (1 << 30) else Vector2i.ZERO
			_rebuild_jobs.append(Vector3i(k.x, k.y, d.x * d.x + d.y * d.y))
	_mutex.unlock()
	_sem.post()
	return key

func _has_rebuild(k: Vector2i) -> bool:
	for j: Vector3i in _rebuild_jobs:
		if j.x == k.x and j.y == k.y:
			return true
	return false

## True when no jobs or results are pending.
func is_settled() -> bool:
	_mutex.lock()
	var pending: int = _jobs.size() + _lod_jobs.size() + _rebuild_jobs.size() + _done.size()
	var busy: bool = _busy
	_mutex.unlock()
	return pending == 0 and not busy

func _queue_around(c: Vector2i) -> void:
	var r: int = render_distance
	# Jobs not yet started are dropped below, so free their keys first or they would never be requested again.
	_mutex.lock()
	for w0: Vector3i in _jobs:
		_requested.erase(Vector2i(w0.x, w0.y))
	for t0: Vector2i in _lod_jobs:
		_lod_requested.erase(t0)
	_jobs.clear()
	_lod_jobs.clear()
	_mutex.unlock()
	var wanted: Array[Vector3i] = []
	for dx: int in range(-r, r + 1):
		for dz: int in range(-r, r + 1):
			var d2: int = dx * dx + dz * dz
			if d2 > r * r:
				continue
			var key: Vector2i = Vector2i(c.x + dx, c.y + dz)
			if chunks.has(key) or _requested.has(key):
				continue
			_requested[key] = true
			wanted.append(Vector3i(key.x, key.y, d2))
	_queue_collision_upgrades(c)
	wanted.sort_custom(func(a: Vector3i, b: Vector3i) -> bool: return a.z < b.z)
	var lod_wanted: Array[Vector2i] = []
	var lc: Vector2i = Vector2i(floori(focus.global_position.x / LOD_SIZE), floori(focus.global_position.z / LOD_SIZE))
	var lr: int = LOD_RADIUS_BLOCKS / LOD_SIZE + 1
	var inner: float = float(r * SIZE)
	for dx2: int in range(-lr, lr + 1):
		for dz2: int in range(-lr, lr + 1):
			var key2: Vector2i = Vector2i(lc.x + dx2, lc.y + dz2)
			var center: Vector2 = Vector2((key2.x + 0.5) * LOD_SIZE, (key2.y + 0.5) * LOD_SIZE)
			var dist: float = center.distance_to(Vector2(focus.global_position.x, focus.global_position.z))
			if dist > LOD_RADIUS_BLOCKS or dist < inner - LOD_SIZE * 0.5:
				continue
			if lod_tiles.has(key2) or _lod_requested.has(key2):
				continue
			_lod_requested[key2] = true
			lod_wanted.append(key2)
	_mutex.lock()
	for w: Vector3i in wanted:
		_jobs.append(w)
	for t: Vector2i in lod_wanted:
		_lod_jobs.append(t)
	_mutex.unlock()
	# Unload far columns and far tiles.
	for k: Variant in chunks.keys():
		var kk: Vector2i = k
		if (kk - c).length_squared() > (r + 2) * (r + 2):
			(chunks[kk] as Node).queue_free()
			chunks.erase(kk)
			_requested.erase(kk)
			_coll.erase(kk)
	for k2: Variant in _requested.keys():
		if not chunks.has(k2) and ((k2 as Vector2i) - c).length_squared() > (r + 2) * (r + 2):
			_requested.erase(k2)
	var fp: Vector2 = Vector2(focus.global_position.x, focus.global_position.z)
	for k3: Variant in lod_tiles.keys():
		var tk: Vector2i = k3
		var cen: Vector2 = Vector2((tk.x + 0.5) * LOD_SIZE, (tk.y + 0.5) * LOD_SIZE)
		if cen.distance_to(fp) > LOD_RADIUS_BLOCKS + LOD_SIZE * 2 or cen.distance_to(fp) < inner - LOD_SIZE * 1.5:
			(lod_tiles[tk] as Node).queue_free()
			lod_tiles.erase(tk)
			_lod_requested.erase(tk)
	_sem.post()

func _worker() -> void:
	while true:
		_sem.wait()
		while true:
			_mutex.lock()
			if _quit:
				_mutex.unlock()
				return
			var data: Dictionary = {}
			var chunk_job: Vector3i = Vector3i.ZERO
			var lod_job: Vector2i = Vector2i.ZERO
			var kind: int = 0
			var rebuild: bool = false
			if not _rebuild_jobs.is_empty():
				chunk_job = _rebuild_jobs.pop_front()
				kind = 1
				rebuild = true
			elif not _jobs.is_empty():
				chunk_job = _jobs.pop_front()
				kind = 1
			elif not _lod_jobs.is_empty():
				lod_job = _lod_jobs.pop_front()
				kind = 2
			_busy = kind != 0
			_mutex.unlock()
			if kind == 0:
				break
			if kind == 1:
				var coll: bool = chunk_job.z <= NEAR_RADIUS * NEAR_RADIUS
				if BlockEdits.region_has_edits(chunk_job.x, chunk_job.y):
					data = EditMesher.build(chunk_job.x, chunk_job.y, BlockEdits.region_snapshot(chunk_job.x, chunk_job.y), coll)
				else:
					data = ChunkMesher.build(chunk_job.x, chunk_job.y, coll)
				data["key"] = Vector2i(chunk_job.x, chunk_job.y)
				data["lod"] = false
				data["coll"] = coll
				data["replace"] = rebuild
			else:
				data = LodMesher.build(lod_job.x, lod_job.y)
				data["key"] = lod_job
				data["lod"] = true
			_mutex.lock()
			_done.append(data)
			_busy = false
			_mutex.unlock()

func _apply_results() -> void:
	var start: int = Time.get_ticks_usec()
	var applied: int = 0
	while applied < MAX_APPLY_PER_FRAME and (applied == 0 or Time.get_ticks_usec() - start < APPLY_BUDGET_USEC):
		_mutex.lock()
		var data: Dictionary = {} if _done.is_empty() else _done.pop_front()
		_mutex.unlock()
		if data.is_empty():
			return
		_add_mesh(data)
		applied += 1

func _add_mesh(data: Dictionary) -> void:
	var key: Vector2i = data["key"]
	var is_lod: bool = data["lod"]
	var store: Dictionary = lod_tiles if is_lod else chunks
	var replace: bool = data.get("replace", false)
	var still_wanted: bool = (_lod_requested.has(key) or lod_tiles.has(key)) if is_lod else (_requested.has(key) or chunks.has(key))
	if not still_wanted:
		return # unloaded while it was being built
	if store.has(key):
		if not replace:
			return
		(store[key] as Node).queue_free()
		store.erase(key)
	if (data["verts"] as PackedVector3Array).is_empty():
		return
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = data["verts"]
	arrays[Mesh.ARRAY_NORMAL] = data["normals"]
	arrays[Mesh.ARRAY_COLOR] = data["colors"]
	arrays[Mesh.ARRAY_INDEX] = data["indices"]
	if not is_lod:
		arrays[Mesh.ARRAY_TEX_UV] = data["uvs"]
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _lod_material if is_lod else _material
	var span: int = LOD_SIZE if is_lod else SIZE
	mi.position = Vector3(key.x * span, 0, key.y * span)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not is_lod:
		_coll[key] = data.get("coll", false)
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
	store[key] = mi
	if not is_lod and not data.get("coll", false) and _last_center.x != (1 << 30):
		var dd: Vector2i = key - _last_center # finished late while the player is already close: add collision now
		if dd.x * dd.x + dd.y * dd.y <= NEAR_RADIUS * NEAR_RADIUS:
			_mutex.lock()
			if not _has_rebuild(key):
				_rebuild_jobs.append(Vector3i(key.x, key.y, dd.x * dd.x + dd.y * dd.y))
			_mutex.unlock()
			_sem.post()

## Columns first built far away have no collision; rebuild them once the player is within NEAR_RADIUS.
func _queue_collision_upgrades(c: Vector2i) -> void:
	_mutex.lock()
	for k: Variant in chunks.keys():
		var kk: Vector2i = k
		var d: Vector2i = kk - c
		var d2: int = d.x * d.x + d.y * d.y
		if d2 <= NEAR_RADIUS * NEAR_RADIUS and not _coll.get(kk, false) and not _has_rebuild(kk):
			_rebuild_jobs.append(Vector3i(kk.x, kk.y, d2))
	_mutex.unlock()
