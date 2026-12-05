extends Node
## Scripted clip for internal review: walk, sprint, jump, swim. Run with --write-movie under xvfb. Saves shots to /tmp/shots/m3.

var island: Node3D
var t: float = 0.0
var t0: float = -1.0
var shots: Dictionary = {1.8: "01_beach", 5.2: "02_sprint", 8.0: "03_jump", 12.5: "04_swim"}
var taken: Dictionary = {}
var teleported: bool = false

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots/m3")
	island = (load("res://scenes/world/m3_island.tscn") as PackedScene).instantiate()
	add_child(island)

func _process(delta: float) -> void:
	var p: Player = island.player
	if p == null or not p.is_physics_processing():
		return
	if t0 < 0.0:
		t0 = 0.0
		print("ACTION_START")
	t0 += delta
	var inp: InputState = island.input_state
	var rig: CameraRig = island.rig
	var a: float = t0
	if a < 2.0:
		rig._yaw = 0.0
		rig._yaw_goal = 0.0
	if a < 1.0:
		inp.touch_move = Vector2.ZERO
	elif a < 4.0:
		inp.touch_move = Vector2(0, -1)
	elif a < 7.0:
		inp.sprint_held = true
	if a >= 7.0 and a < 7.2 or a >= 8.6 and a < 8.8:
		inp.jump_held = true
	else:
		inp.jump_held = false
	if a >= 9.5 and not teleported:
		teleported = true
		inp.sprint_held = false
		p.global_position = Vector3(-1135.0, 2.0, 0.5)
		p.velocity = Vector3.ZERO
		rig._yaw = 90.0
		rig._yaw_goal = 90.0
	if a >= 9.5:
		inp.touch_move = Vector2(0, -1)
	for k: float in shots:
		if a >= k and not taken.has(k):
			taken[k] = true
			get_viewport().get_texture().get_image().save_png("/tmp/shots/m3/%s.png" % shots[k])
	if a >= 16.0:
		get_tree().quit()
