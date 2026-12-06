extends Node
## Scripted evidence clip. Args after "--": mode (main or edge) and shot folder. Use with --write-movie under xvfb.
## main: walk, sprint, jump over streamed terrain. edge: walk from the beach into the sea and swim out.

var island: Node3D
var mode: String = "main"
var shots_dir: String = "/tmp/evidence/shots"
var t: float = 0.0
var started: bool = false
var taken: Dictionary = {}
var shot_times: Dictionary = {}

func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() > 0:
		mode = args[0]
	if args.size() > 1:
		shots_dir = args[1]
	DirAccess.make_dir_recursive_absolute(shots_dir)
	if mode == "main":
		shot_times = {2.0: "beach", 6.0: "sprint", 9.5: "jump", 15.0: "hillside"}
	elif mode == "build":
		shot_times = {2.5: "aim", 4.5: "breaking", 7.0: "broken", 9.0: "placed", 12.0: "tower"}
	else:
		shot_times = {3.0: "shore", 12.0: "wade", 20.0: "swim"}
	island = (load("res://scenes/world/m3_island.tscn") as PackedScene).instantiate()
	island.persist_edits = false
	add_child(island)

func _process(delta: float) -> void:
	var p: Player = island.player
	if p == null or not p.is_physics_processing():
		return
	if not started:
		started = true
		print("ACTION_START")
	t += delta
	var inp: InputState = island.input_state
	var rig: CameraRig = island.rig
	if mode == "build":
		_build_mode(inp, rig)
		return
	if mode == "main":
		rig._yaw = 0.0
		rig._yaw_goal = 0.0
		inp.touch_move = Vector2(0, -1) if t > 1.0 else Vector2.ZERO
		inp.sprint_held = t > 4.0 and t < 11.0
		inp.jump_held = (t > 8.0 and t < 8.2) or (t > 9.5 and t < 9.7)
		if t > 12.0:
			inp.sprint_held = false
			rig._yaw = 270.0
			rig._yaw_goal = 270.0
		var end: float = 18.0
		_shots()
		if t >= end:
			get_tree().quit()
	else:
		rig._yaw = 90.0
		rig._yaw_goal = 90.0
		inp.touch_move = Vector2(0, -1) if t > 1.0 else Vector2.ZERO
		_shots()
		if t >= 26.0:
			get_tree().quit()

func _shots() -> void:
	for k: float in shot_times:
		if t >= k and not taken.has(k):
			taken[k] = true
			get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [shots_dir, mode, shot_times[k]])

## build: aim at the ground, hold attack to break, place blocks, stack a small tower.
func _build_mode(inp: InputState, rig: CameraRig) -> void:
	rig._yaw = 270.0
	rig._yaw_goal = 270.0
	rig._pitch = -22.0
	rig._pitch_goal = -22.0
	inp.attack_held = (t > 3.5 and t < 6.5)
	if t > 7.2 and t < 7.3 and not taken.has("p1"):
		taken["p1"] = true
		island.interaction.on_interact()
	if t > 9.5 and t < 11.5:
		var n: int = int((t - 9.5) / 0.5)
		if not taken.has("t%d" % n):
			taken["t%d" % n] = true
			island.interaction.on_interact()
	_shots()
	if t >= 13.0:
		print("HOTBAR ", island.interaction.hotbar.slots)
		get_tree().quit()
