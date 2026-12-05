extends Node
## Scripted Module 2 playthrough that saves screenshots. Run with a real (software) renderer:
## xvfb-run godot --path . res://tests/m2_playthrough.tscn

var arena: Node3D
var t: float = 0.0
var step: int = 0
var out_dir: String = "/tmp/shots/m2"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(out_dir)
	arena = load("res://scenes/world/m2_arena.tscn").instantiate()
	add_child(arena)

func _shot(label: String) -> void:
	var img: Image = get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [out_dir, label])
	print("shot ", label, " pos=", arena.player.global_position, " mode=", arena.player.mode)

func _physics_process(delta: float) -> void:
	t += delta
	var p: Player = arena.player
	var inp: InputState = arena.input_state
	if arena.player == null:
		return
	match step:
		0:
			if t > 1.0:
				inp.touch_move = Vector2(0, -1)
				step = 1
		1:
			if t > 2.5:
				_shot("01_walk")
				inp.sprint_held = true
				step = 2
		2:
			if t > 3.5:
				_shot("02_sprint")
				inp.sprint_held = false
				inp.touch_move = Vector2.ZERO
				inp.jump_held = true
				step = 3
		3:
			if t > 3.9:
				_shot("03_jump")
				inp.jump_held = false
				p.global_position = Vector3(14, 0.5, 6)
				p.velocity = Vector3.ZERO
				arena.rig._yaw = 180.0
				arena.rig._yaw_goal = 180.0
				step = 4
		4:
			if t > 6.0:
				inp.touch_move = Vector2(0, -1)
				step = 5
		5:
			if t > 7.0:
				_shot("04_swim")
				inp.touch_move = Vector2.ZERO
				inp.crouch_held = true
				step = 6
		6:
			if t > 8.3:
				_shot("05_dive")
				inp.crouch_held = false
				p.global_position = Vector3(-3, 0.05, -2)
				p.velocity = Vector3.ZERO
				inp.set_crouch(true)
				inp.set_crouch(false)
				arena.rig._yaw = 40.0
				arena.rig._yaw_goal = 40.0
				step = 7
		7:
			if t > 9.5:
				_shot("06_crouch")
				get_tree().quit()
