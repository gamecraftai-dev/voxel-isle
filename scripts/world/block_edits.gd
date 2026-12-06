class_name BlockEdits
extends RefCounted
## Per-chunk block edit layer (GDD 11.5: terrain edits are saved per chunk). Edits override the generated terrain.
## All access is mutex-guarded because the mesh worker thread reads snapshots while the main thread edits.

const SIZE: int = 16
const SAVE_DIR: String = "user://edits"

static var _chunks: Dictionary = {}
static var _mutex: Mutex = Mutex.new()

## Chunk coordinate that contains a world block position.
static func chunk_key(x: int, z: int) -> Vector2i:
	return Vector2i(floori(float(x) / SIZE), floori(float(z) / SIZE))

## Block id at a world position, edits first, then generated terrain.
static func get_block(x: int, y: int, z: int) -> int:
	_mutex.lock()
	var edits: Dictionary = _chunks.get(chunk_key(x, z), {})
	var v: Variant = edits.get(Vector3i(x, y, z))
	_mutex.unlock()
	if v != null:
		return v as int
	return TerrainGen.block_at(x, y, z)

## True when the cell holds a player edit (a placed block, or a removed natural block).
static func is_edited(x: int, y: int, z: int) -> bool:
	_mutex.lock()
	var edits: Dictionary = _chunks.get(chunk_key(x, z), {})
	var found: bool = edits.has(Vector3i(x, y, z))
	_mutex.unlock()
	return found

## Sets a block (AIR removes it). Returns the chunk key that changed. Edits equal to the generated block are dropped.
static func set_block(x: int, y: int, z: int, block: int) -> Vector2i:
	var key: Vector2i = chunk_key(x, z)
	var natural: int = TerrainGen.block_at(x, y, z)
	_mutex.lock()
	var edits: Dictionary = _chunks.get(key, {})
	if block == natural:
		edits.erase(Vector3i(x, y, z))
	else:
		edits[Vector3i(x, y, z)] = block
	if edits.is_empty():
		_chunks.erase(key)
	else:
		_chunks[key] = edits
	_mutex.unlock()
	return key

## True when the chunk or any of its 8 neighbours holds edits (those chunks need the voxel mesher).
static func region_has_edits(cx: int, cz: int) -> bool:
	_mutex.lock()
	var found: bool = false
	for dx: int in range(-1, 2):
		for dz: int in range(-1, 2):
			if _chunks.has(Vector2i(cx + dx, cz + dz)):
				found = true
	_mutex.unlock()
	return found

## Copy of all edits in the 3x3 chunks around (cx, cz), keyed by world position.
static func region_snapshot(cx: int, cz: int) -> Dictionary:
	var snap: Dictionary = {}
	_mutex.lock()
	for dx: int in range(-1, 2):
		for dz: int in range(-1, 2):
			var edits: Dictionary = _chunks.get(Vector2i(cx + dx, cz + dz), {})
			snap.merge(edits)
	_mutex.unlock()
	return snap

## Number of chunks that hold edits.
static func edited_chunk_count() -> int:
	_mutex.lock()
	var n: int = _chunks.size()
	_mutex.unlock()
	return n

## Forgets every edit (used by tests and new games).
static func clear() -> void:
	_mutex.lock()
	_chunks.clear()
	_mutex.unlock()

## Writes one chunk's edits to its own file under SAVE_DIR. An empty chunk deletes its file.
static func save_chunk(key: Vector2i, dir: String = SAVE_DIR) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	var path: String = "%s/c_%d_%d.dat" % [dir, key.x, key.y]
	_mutex.lock()
	var edits: Dictionary = (_chunks.get(key, {}) as Dictionary).duplicate()
	_mutex.unlock()
	if edits.is_empty():
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
		return
	var tmp: String = path + ".tmp" # written first, then renamed, so a kill mid-write cannot truncate the real file
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("BlockEdits.save_chunk: cannot write %s (error %d)" % [tmp, FileAccess.get_open_error()])
		return
	f.store_var(edits)
	f.close()
	if DirAccess.rename_absolute(tmp, path) != OK:
		DirAccess.remove_absolute(path)
		DirAccess.rename_absolute(tmp, path)

## Saves every edited chunk. Returns the number of files written.
static func save_all(dir: String = SAVE_DIR) -> int:
	_mutex.lock()
	var keys: Array = _chunks.keys()
	_mutex.unlock()
	for k: Vector2i in keys:
		save_chunk(k, dir)
	return keys.size()

## Loads every chunk file from the save folder. Returns the chunk keys that were loaded.
static func load_all(dir: String = SAVE_DIR) -> Array[Vector2i]:
	var loaded: Array[Vector2i] = []
	if not DirAccess.dir_exists_absolute(dir):
		return loaded # first run: nothing saved yet, no error
	for fn: String in DirAccess.get_files_at(dir):
		if not fn.begins_with("c_") or not fn.ends_with(".dat"):
			continue
		var parts: PackedStringArray = fn.trim_suffix(".dat").split("_")
		if parts.size() != 3:
			push_warning("BlockEdits.load_all: skipped odd file name %s" % fn)
			continue
		var f: FileAccess = FileAccess.open("%s/%s" % [dir, fn], FileAccess.READ)
		if f == null:
			continue
		var data: Variant = f.get_var()
		f.close()
		if data is Dictionary:
			var key: Vector2i = Vector2i(int(parts[1]), int(parts[2]))
			_mutex.lock()
			_chunks[key] = data
			_mutex.unlock()
			loaded.append(key)
		else:
			push_error("BlockEdits.load_all: corrupt chunk file %s" % fn)
	return loaded
