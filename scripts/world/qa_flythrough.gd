class_name QaFlythrough
extends Node3D
## QA and capture hook: a scripted camera flight over fixed waypoints, no player physics. Enabled by the qa feature with VI_FLY=1.

const WAYPOINTS: Array[Dictionary] = [
	{"name": "spawn_beach", "x": -6521.0, "z": 0.0, "up": 25.0},
	{"name": "village", "x": -5768.0, "z": 288.0, "up": 35.0},
	{"name": "forest_west", "x": -4200.0, "z": -1500.0, "up": 60.0},
	{"name": "volcano_west", "x": -3800.0, "z": 1800.0, "up": 260.0},
	{"name": "desert_south", "x": -500.0, "z": 4800.0, "up": 90.0},
	{"name": "volcano_desert", "x": 300.0, "z": 4800.0, "up": 300.0},
	{"name": "forest_east", "x": 4200.0, "z": 1500.0, "up": 80.0},
	{"name": "volcano_east", "x": 5200.0, "z": -800.0, "up": 300.0},
	{"name": "ice_north", "x": 600.0, "z": -4800.0, "up": 90.0},
	{"name": "volcano_ice", "x": 2400.0, "z": -4000.0, "up": 300.0},
	{"name": "islet_north", "x": -1093.0, "z": 8409.0, "up": 60.0},
	{"name": "sea_open", "x": 8800.0, "z": 600.0, "up": 20.0},
	{"name": "spawn_beach", "x": -6521.0, "z": 0.0, "up": 25.0},
]
const SPEED: float = 160.0 ## metres per second (about 2x a walking-pace drone shot)

var player: Node3D
var terrain: SmoothTerrain ## when set with VI_FLY_STEP=1 the flight steps one fixed frame at a time and waits for the terrain (movie capture)
var _step: bool = false
var _cam: Camera3D
var _i: int = 0
var _from: Vector3
var _t: float = 0.0

func _ready() -> void:
	for w: Dictionary in WAYPOINTS:
		print("VI_DBG TELEPORT %s x=%.0f z=%.0f" % [w["name"], w["x"], w["z"]])
	_step = OS.get_environment("VI_FLY_STEP") == "1"
	_cam = Camera3D.new()
	_cam.far = 6000.0
	add_child(_cam)
	_cam.make_current()
	player.set_physics_process(false)
	_from = _point(0)
	_cam.global_position = _from
	_mark(0)

func _point(i: int) -> Vector3:
	var w: Dictionary = WAYPOINTS[i]
	var h: float = maxf(TerrainGen.height_f(w["x"], w["z"]), 0.0)
	return Vector3(w["x"], h + float(w["up"]), w["z"])

func _mark(i: int) -> void:
	var p: Vector3 = _point(i)
	print("VI_DBG FLY waypoint=%d name=%s pos=(%.0f,%.0f,%.0f)" % [i, WAYPOINTS[i]["name"], p.x, p.y, p.z])

func _process(delta_real: float) -> void:
	if _i + 1 >= WAYPOINTS.size():
		return
	var delta: float = 1.0 / 30.0 if _step else delta_real
	var to: Vector3 = _point(_i + 1)
	var len: float = maxf(_from.distance_to(to), 1.0)
	_t += delta * SPEED / len
	var pos: Vector3 = _from.lerp(to, smoothstep(0.0, 1.0, minf(_t, 1.0)))
	pos.y = maxf(pos.y, TerrainGen.height_f(pos.x, pos.z) + 15.0)
	_cam.global_position = pos
	player.global_position = Vector3(pos.x, maxf(TerrainGen.height_f(pos.x, pos.z), 0.0) + 2.0, pos.z) # keeps the terrain streaming here
	if _step and terrain != null:
		var t0: int = Time.get_ticks_msec()
		while not terrain.is_settled() and Time.get_ticks_msec() - t0 < 60000:
			terrain._process(0.0)
			OS.delay_msec(4)
	var look: Vector3 = to + Vector3(0, -20.0, 0)
	if look.distance_to(pos) > 1.0:
		_cam.look_at(look)
	if _t >= 1.0:
		_i += 1
		_from = to
		_t = 0.0
		_mark(_i)
		if _i + 1 >= WAYPOINTS.size():
			print("VI_DBG FLY done")
