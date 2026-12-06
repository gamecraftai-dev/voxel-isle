class_name TerrainGen
extends RefCounted
## Seeded island terrain (GDD 2.2, 2.3). Heights come from noise only, so the same seed always gives the same island.
## Units: blocks. A block at integer height h fills y in [h, h+1). Sea level: water surface at y = 0.

enum Block { AIR, GRASS, DIRT, STONE, SAND, GRAVEL, SNOW, CLAY, LOG, LEAVES, PLANK, STONE_BRICK, GLASS, SANDSTONE }

const SEED: int = 20261205
const TREE_CELL: int = 7
const ISLAND_RADIUS: float = 7680.0 ## 5x width and length of the 1536 m island (owner VN 14:20)
const MIN_HEIGHT: int = -60
const MAX_HEIGHT: int = 720
const SEA_LEVEL: float = 0.0
const FREQ_MUL: float = 1.0
const VOLCANOES: Array[Vector3] = [Vector3(420.0, 0.0, -520.0), Vector3(-380.0, 0.0, 600.0), Vector3(1500.0, 0.0, 900.0), Vector3(-1300.0, 0.0, -1500.0), Vector3(900.0, 0.0, -1900.0), Vector3(3600.0, 0.0, 2500.0), Vector3(-3800.0, 0.0, 1800.0), Vector3(2400.0, 0.0, -4000.0), Vector3(-2500.0, 0.0, -3600.0), Vector3(300.0, 0.0, 4800.0), Vector3(5200.0, 0.0, -800.0)] ## x, z, radius is VOLCANO_R
const VOLCANO_R: float = 620.0
const VOLCANO_H: float = 540.0 ## cone height in metres (owner VN 15:30: huge volcanoes)
const ISLETS: Array[Vector3] = [Vector3(9115, 1848, 900), Vector3(6061, 6241, 160), Vector3(2146, 9562, 420), Vector3(-2877, 8422, 230), Vector3(-7611, 5685, 700), Vector3(-8763, 805, 140), Vector3(-8878, -4381, 520), Vector3(-5231, -7446, 300), Vector3(-119, -9599, 820), Vector3(4170, -7863, 190), Vector3(7846, -5176, 380), Vector3(9833, -1822, 260)] ## x, z, radius: islands of many sizes 1 to 3 km off the main coast, shapes bent by noise
const BLOCK_COLORS: Array[Color] = [
	Color(0, 0, 0),
	Color(0.30, 0.62, 0.28),
	Color(0.45, 0.32, 0.20),
	Color(0.52, 0.53, 0.56),
	Color(0.88, 0.82, 0.58),
	Color(0.50, 0.48, 0.46),
	Color(0.95, 0.97, 1.00),
	Color(0.62, 0.45, 0.38),
	Color(0.38, 0.27, 0.16),
	Color(0.20, 0.50, 0.18),
	Color(0.70, 0.52, 0.30),
	Color(0.45, 0.45, 0.48),
	Color(0.75, 0.88, 0.92),
	Color(0.82, 0.74, 0.50),
]

static var _cont: FastNoiseLite
static var _warp: FastNoiseLite
static var _detail: FastNoiseLite
static var _ridge: FastNoiseLite
static var _zone: FastNoiseLite
static var _mesa: FastNoiseLite
static var _river: FastNoiseLite
static var _low: FastNoiseLite
static var _peak: FastNoiseLite
static var _ready_flag: bool = false
const TREE_CACHE_MAX: int = 60000
static var _tree_cache: Dictionary = {}
static var _tree_mutex: Mutex = Mutex.new()

## Builds the noise objects. Call once on the main thread before any worker uses the terrain.
static func setup() -> void:
	if _ready_flag:
		return
	_cont = _make_noise(SEED, 0.0015 * FREQ_MUL, 4, FastNoiseLite.FRACTAL_FBM)
	_warp = _make_noise(SEED + 1, 0.002, 2, FastNoiseLite.FRACTAL_FBM)
	_detail = _make_noise(SEED + 2, 0.02, 2, FastNoiseLite.FRACTAL_FBM)
	_ridge = _make_noise(SEED + 3, 0.0009 * FREQ_MUL, 2, FastNoiseLite.FRACTAL_RIDGED)
	_zone = _make_noise(SEED + 4, 0.0011, 2, FastNoiseLite.FRACTAL_FBM)
	_mesa = _make_noise(SEED + 5, 0.0013, 2, FastNoiseLite.FRACTAL_FBM)
	_river = _make_noise(SEED + 6, 0.0021, 2, FastNoiseLite.FRACTAL_FBM)
	_low = _make_noise(SEED + 7, 0.006, 3, FastNoiseLite.FRACTAL_FBM)
	_peak = _make_noise(SEED + 8, 0.0026, 3, FastNoiseLite.FRACTAL_RIDGED)
	_ready_flag = true

static func _make_noise(seed_value: int, freq: float, octaves: int, fractal: int) -> FastNoiseLite:
	var n: FastNoiseLite = FastNoiseLite.new()
	n.seed = seed_value
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX
	n.frequency = freq
	n.fractal_type = fractal as FastNoiseLite.FractalType
	n.fractal_octaves = octaves
	return n

## Areas kept free of trees and rocks (villages): x, z, radius. Set by the village node.
static var clear_zones: Array[Vector3] = []

## Distance to the nearest volcano centre in volcano radii (below 0.8 is the ash zone).
static func volcano_t(x: float, z: float) -> float:
	var best: float = 99.0
	for v: Vector3 in VOLCANOES:
		best = minf(best, Vector2(x - v.x, z - v.z).length() / VOLCANO_R)
	return best

## Biome weights at a world column: x is desert, y is frozen, the rest is green (CR-10 draft: about 1/4 desert, 1/4 ice, 1/2 forest).
static func biome_w(x: float, z: float) -> Vector2:
	var r: float = Vector2(x, z).length()
	var a: float = atan2(z, x) + 0.35 * sin(r / 900.0) + 0.2 * sin(x / 1300.0 + z / 700.0)
	var fade: float = smoothstep(1200.0, 2200.0, r)
	var d: float = smoothstep(0.0, 1.0, clampf((PI * 0.25 - absf(a - PI * 0.5)) / 0.2, 0.0, 1.0))
	var ang_i: float = absf(wrapf(a + PI * 0.5, -PI, PI))
	var i: float = smoothstep(0.0, 1.0, clampf((PI * 0.25 - ang_i) / 0.2, 0.0, 1.0))
	return Vector2(d, i) * fade

## True when a world position is within margin metres of a small island.
static func near_islet(x: float, z: float, margin: float) -> bool:
	for isl: Vector3 in ISLETS:
		if Vector2(x - isl.x, z - isl.y).length() < isl.z * 1.6 + margin:
			return true
	return false

## True when a world column lies inside a cleared area (villages and volcano ash).
static func in_clear_zone(x: float, z: float) -> bool:
	if volcano_t(x, z) < 0.8:
		return true
	for c: Vector3 in clear_zones:
		if Vector2(x - c.x, z - c.y).length() < c.z:
			return true
	return false

## Terrain surface height (top solid block) at a world column.
static func height_at(x: int, z: int) -> int:
	return clampi(int(floor(height_f(float(x), float(z)))), MIN_HEIGHT, MAX_HEIGHT)

## Continuous terrain height at a world position (the smooth surface the voxel heights are floored from).
static func height_f(fx: float, fz: float) -> float:
	var wx: float = fx + _warp.get_noise_2d(fx, fz) * 70.0
	var wz: float = fz + _warp.get_noise_2d(fx + 500.0, fz - 500.0) * 70.0
	var d: float = sqrt(wx * wx + wz * wz) / ISLAND_RADIUS
	var land: float = smoothstep(1.0, 0.58, d) # 0 at the sea, 1 inland
	# Rolling lowlands: gentle hills, a few metres high.
	var h: float = lerpf(-46.0, 4.0, smoothstep(0.0, 0.35, land)) + (_low.get_noise_2d(fx, fz) + 0.15) * 7.0 * land + _detail.get_noise_2d(fx, fz) * 1.4 * land
	# Mountain ranges: ridged noise inside the mountain zones.
	var zone: float = smoothstep(0.05, 0.45, _zone.get_noise_2d(fx, fz)) * smoothstep(0.35, 0.8, land)
	var ridge: float = (_peak.get_noise_2d(fx, fz) + 1.0) * 0.5
	h += zone * (14.0 + ridge * ridge * 105.0)
	# Plateaus and mesas: terraced flat tops with short cliffs.
	var mz: float = smoothstep(0.12, 0.42, _mesa.get_noise_2d(fx, fz)) * smoothstep(0.4, 0.8, land) * (1.0 - zone)
	if mz > 0.0:
		var step: float = 16.0
		var raw: float = h + mz * 34.0
		var t: float = raw / step
		var terr: float = (floorf(t) + smoothstep(0.7, 1.0, t - floorf(t))) * step
		h = lerpf(h, terr, mz)
	# Rivers and lakes: valleys carved below sea level where the river noise is near zero.
	var rv: float = 1.0 - smoothstep(0.0, 0.06, absf(_river.get_noise_2d(fx, fz)))
	h -= rv * (7.0 + 5.0 * (1.0 - zone)) * smoothstep(0.25, 0.6, land)
	# Volcanoes: a steep cone with a crater.
	for v: Vector3 in VOLCANOES:
		var r: float = Vector2(fx - v.x, fz - v.z).length() / VOLCANO_R
		if r < 1.0:
			var cone: float = VOLCANO_H * pow(1.0 - r, 1.5)
			var crater: float = smoothstep(0.1, 0.0, r) * 70.0
			h += cone - crater
	for isl: Vector3 in ISLETS:
		var q: float = 1.0 - Vector2(fx - isl.x, fz - isl.y).length() / (isl.z * (1.0 + 0.5 * _cont.get_noise_2d(fx + 900.0, fz - 300.0)))
		if q > 0.0:
			var ih: float = lerpf(-46.0, 22.0 + isl.z * 0.07, smoothstep(0.0, 0.55, q)) + _low.get_noise_2d(fx, fz) * 6.0 * q + _detail.get_noise_2d(fx, fz) * 1.5 * q
			h = maxf(h, ih)
	return clampf(h, float(MIN_HEIGHT), float(MAX_HEIGHT))

## Block type of the top surface for a column height.
static func surface_block(h: int, x: int = 0, z: int = 0) -> int:
	if h <= 2:
		return Block.SAND if h > -45 else Block.GRAVEL
	if h >= 215:
		return Block.SNOW
	if h >= 150:
		return Block.STONE
	var p: float = patch(x, z)
	if h >= 3 and h <= 8 and p > 0.55:
		return Block.CLAY # damp clay near the shore
	if h > 8 and p > 0.62:
		return Block.DIRT # bare earth patches
	if h > 14 and p < -0.66:
		return Block.GRAVEL # rocky outcrops
	return Block.GRASS

## Smooth deterministic 2D pattern in about [-1, 1] used for ground patches and tint (no noise object, thread safe).
static func patch(x: int, z: int) -> float:
	var fx: float = float(x)
	var fz: float = float(z)
	return clampf(sin(fx * 0.071 + sin(fz * 0.043) * 2.0) * 0.6 + sin(fz * 0.059 + sin(fx * 0.037) * 2.3) * 0.5 + sin((fx - fz) * 0.17) * 0.25, -1.0, 1.0)

## Colour tint for a block at a world position: varied greens, earth, rock and sand tones.
static func tint_at(block: int, x: float, z: float) -> Color:
	var a: float = patch(int(x), int(z))
	var b: float = patch(int(z * 1.7) + 91, int(x * 1.3) - 47)
	match block:
		Block.GRASS:
			var c: Color = Color(0.82, 1.06, 0.78).lerp(Color(1.18, 1.08, 0.62), clampf(a * 0.8 + 0.4, 0.0, 1.0))
			return c.lerp(Color(0.62, 0.86, 0.68), clampf(b * 1.2 - 0.3, 0.0, 1.0))
		Block.LEAVES:
			return Color(0.80, 1.05, 0.72).lerp(Color(1.25, 1.10, 0.55), clampf(b * 0.9 + 0.2, 0.0, 1.0))
		Block.STONE:
			return Color(0.95, 0.92, 0.90).lerp(Color(0.74, 0.88, 0.72), clampf(a * 1.4, 0.0, 1.0)) # moss
		Block.DIRT:
			return Color(1.15, 0.95, 0.80).lerp(Color(0.80, 0.72, 0.68), clampf(b * 0.8 + 0.4, 0.0, 1.0))
		Block.SAND:
			return Color(1.0, 0.97, 0.92).lerp(Color(1.08, 0.95, 0.80), clampf(a * 0.8 + 0.4, 0.0, 1.0))
		Block.GRAVEL:
			return Color(0.95, 0.95, 1.0).lerp(Color(1.1, 1.0, 0.9), clampf(b * 0.8 + 0.4, 0.0, 1.0))
	return Color.WHITE

## Block type at depth below the surface (0 is the surface block).
static func block_for_depth(top: int, depth: int) -> int:
	if depth == 0:
		return top
	if top == Block.GRASS and depth <= 3:
		return Block.DIRT
	if top == Block.SAND and depth <= 3:
		return Block.SAND
	return Block.STONE

const BRANCH_DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]

## True when no column under the 5 x 5 crown is more than two blocks higher than the trunk base (no leaves inside hills).
static func _crown_clear(tx: int, tz: int, g: int) -> bool:
	for dx: int in range(-2, 3):
		for dz: int in range(-2, 3):
			if height_at(tx + dx, tz + dz) > g + 2:
				return false
	return true

## Tree planted in a 7 x 7 cell: {"x", "z", "ground", "top"} (top = highest log y) or an empty dictionary (GDD 11.2).
## About three cells in five hold a tree (dense forest), on grass between height 3 and 140. Cached; safe from worker threads.
static func tree_in_cell(cx: int, cz: int) -> Dictionary:
	var key: Vector2i = Vector2i(cx, cz)
	_tree_mutex.lock()
	var cached: Variant = _tree_cache.get(key)
	_tree_mutex.unlock()
	if cached != null:
		return cached as Dictionary
	var hsh: int = mix3(cx, cz, SEED)
	var tree: Dictionary = {}
	if hsh % 100 < 60:
		var tx: int = cx * TREE_CELL + 2 + (hsh >> 8) % 3
		var tz: int = cz * TREE_CELL + 2 + (hsh >> 14) % 3
		var g: int = height_at(tx, tz)
		var bw: Vector2 = biome_w(float(tx), float(tz))
		if bw.x < 0.25 and bw.y < 0.25 and _flat_enough(tx, tz) and g >= 3 and g <= 140 and surface_block(g, tx, tz) == Block.GRASS and _crown_clear(tx, tz, g):
			tree = {"x": tx, "z": tz, "ground": g, "top": g + 4 + (hsh >> 16) % 6, "kind": (hsh >> 20) % 4, "bdir": (hsh >> 24) % 4}
	_tree_mutex.lock()
	if _tree_cache.size() > TREE_CACHE_MAX:
		_tree_cache.clear() # bounded: entries are recomputed from the hash on demand
	_tree_cache[key] = tree
	_tree_mutex.unlock()
	return tree

## True when the ground is gentle enough for a tree (under 2.5 m rise over 2 m).
static func _flat_enough(x: int, z: int) -> bool:
	var h: float = height_f(float(x), float(z))
	return absf(height_f(float(x + 2), float(z)) - h) + absf(height_f(float(x), float(z + 2)) - h) <= 2.5

## Well mixed non-negative hash of three ints (plain odd multipliers only give a parity pattern in the low bits).
static func mix3(a: int, b: int, c: int) -> int:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ (c * 83492791)
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return h & 0x7fffffff

## LOG, LEAVES or AIR from a tree at a world cell above the ground. Trunk 4 to 9 logs, crown of leaves around the top.
static func tree_block(x: int, y: int, z: int) -> int:
	for cx: int in range(floori((x - 2) / float(TREE_CELL)), floori((x + 2) / float(TREE_CELL)) + 1):
		for cz: int in range(floori((z - 2) / float(TREE_CELL)), floori((z + 2) / float(TREE_CELL)) + 1):
			var t: Dictionary = tree_in_cell(cx, cz)
			if t.is_empty():
				continue
			var dx: int = x - (t["x"] as int)
			var dz: int = z - (t["z"] as int)
			var top: int = t["top"] as int
			var kind: int = t.get("kind", 0) as int
			if dx == 0 and dz == 0 and y > (t["ground"] as int) and y <= top:
				return Block.LOG
			# Side branch: two logs reaching out from the trunk at mid height, with a leaf tuft above its tip.
			var bd: Vector2i = BRANCH_DIRS[t.get("bdir", 0) as int]
			var by: int = (t["ground"] as int) + 1 + (top - (t["ground"] as int)) * 2 / 3
			if kind != 0 and y == by:
				if (dx == bd.x and dz == bd.y) or (dx == bd.x * 2 and dz == bd.y * 2):
					return Block.LOG
			if kind != 0 and (y == by or y == by + 1) and dx == bd.x * 2 and dz == bd.y * 2:
				return Block.LEAVES
			if kind == 2: # conical conifer-like crown: wide at the bottom, narrow at the top
				var layers: int = (top - (t["ground"] as int)) / 2
				var depth: int = top - y
				if depth >= 0 and depth <= layers:
					var r: int = clampi(depth * 2 / maxi(layers, 1), 0, 2)
					if absi(dx) <= r and absi(dz) <= r and not (r == 2 and absi(dx) == 2 and absi(dz) == 2) and not (dx == 0 and dz == 0 and y <= top):
						return Block.LEAVES
				if y == top + 1 and dx == 0 and dz == 0:
					return Block.LEAVES
				continue
			if kind == 3: # tall slim tree: narrow crown
				if y >= top - 2 and y <= top and absi(dx) + absi(dz) <= 1:
					return Block.LEAVES
				if y == top + 1 and dx == 0 and dz == 0:
					return Block.LEAVES
				continue
			if y == top - 1 or y == top:
				if absi(dx) <= 2 and absi(dz) <= 2 and not (absi(dx) == 2 and absi(dz) == 2):
					return Block.LEAVES
			elif y == top + 1 and absi(dx) + absi(dz) <= 1:
				return Block.LEAVES
	return Block.AIR

## Block type at a world position (AIR above the surface, except trees). No edits yet.
static func block_at(x: int, y: int, z: int) -> int:
	var h: int = height_at(x, z)
	if y > h:
		return tree_block(x, y, z) if y <= h + 24 else Block.AIR
	return block_for_depth(surface_block(h, x, z), h - y)

## QA-only spawn: a few blocks out in the sea, in front of the beach, so water and swimming are reached at once.
static func find_water_spawn() -> Vector3:
	var beach: Vector3 = find_spawn()
	return Vector3(beach.x - 8.0, SEA_LEVEL + 3.0, beach.z)

## Finds a beach spawn on the western shore: first dry column walking inland from the sea.
static func find_spawn() -> Vector3:
	var x: int = int(-ISLAND_RADIUS * 1.3)
	while x < 0:
		if height_at(x, 0) >= 1:
			return Vector3(x + 2.5, float(height_at(x + 2, 0)) + 1.2, 0.5)
		x += 1
	return Vector3(0.5, float(height_at(0, 0)) + 2.0, 0.5)
