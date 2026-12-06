extends Node
## Evidence run: walks the player over the island and samples FPS, draw calls and memory once per second.
## Args after "--": output path and duration in seconds. Numbers are Linux software-render numbers, not a phone.

var island: Node3D
var out_path: String = "/tmp/evidence/metrics.json"
var duration: float = 300.0
var elapsed: float = 0.0
var next_sample: float = 1.0
var samples: Array[Dictionary] = []
var peak_mem: int = 0
var started: bool = false

func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() > 0:
		out_path = args[0]
	if args.size() > 1:
		duration = float(args[1])
	DirAccess.make_dir_recursive_absolute(out_path.get_base_dir())
	island = (load("res://scenes/world/m3_island.tscn") as PackedScene).instantiate()
	island.persist_edits = false
	add_child(island)

func _process(delta: float) -> void:
	var p: Player = island.player
	if p == null or not p.is_physics_processing():
		return
	if not started:
		started = true
		island.input_state.touch_move = Vector2(0, -1)
		island.rig._yaw = 270.0
		island.rig._yaw_goal = 270.0
	elapsed += delta
	# Turn around every 40 s so the player stays on land and streams new chunks.
	var leg: int = int(elapsed / 40.0)
	var yaw: float = 270.0 if leg % 2 == 0 else 90.0
	island.rig._yaw = yaw
	island.rig._yaw_goal = yaw
	if elapsed >= next_sample:
		next_sample += 1.0
		var mem: int = int(Performance.get_monitor(Performance.MEMORY_STATIC))
		peak_mem = maxi(peak_mem, mem)
		samples.append({
			"t": elapsed,
			"fps": Performance.get_monitor(Performance.TIME_FPS),
			"draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			"mem_mb": mem / 1048576.0,
			"objects": Performance.get_monitor(Performance.OBJECT_COUNT),
			"chunks": island.terrain.loaded_count(),
		})
	if elapsed >= duration:
		_finish()

func _finish() -> void:
	var fps_vals: Array[float] = []
	var dc_max: float = 0.0
	for s: Dictionary in samples:
		fps_vals.append(s["fps"] as float)
		dc_max = maxf(dc_max, s["draw_calls"] as float)
	fps_vals.sort()
	var sum: float = 0.0
	for f: float in fps_vals:
		sum += f
	var summary: Dictionary = {
		"seconds": elapsed,
		"avg_fps": sum / maxf(1.0, fps_vals.size()),
		"min_fps": fps_vals[0] if fps_vals.size() > 0 else 0.0,
		"max_draw_calls": dc_max,
		"peak_static_mem_mb": peak_mem / 1048576.0,
		"samples": samples,
		"renderer": RenderingServer.get_video_adapter_name(),
		"note": "Linux software renderer, not an emulator, not a phone",
	}
	var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(summary))
	f.close()
	get_tree().quit()
