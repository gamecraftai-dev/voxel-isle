extends SceneTree
## Module 2 headless tests. Run: godot --headless --path . -s tests/test_m2.gd
## Exit code 0 only if every check passes.

var arena: Node3D
var player: Player
var rig: CameraRig
var ctl: TouchControls
var inp: InputState
var passed: int = 0
var failed: int = 0

func check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		passed += 1
		print("PASS  ", name, "  ", detail)
	else:
		failed += 1
		print("FAIL  ", name, "  ", detail)

func frames(n: int) -> void:
	for i: int in n:
		await physics_frame

func place(pos: Vector3, yaw_deg: float = 0.0) -> void:
	if player.is_crouching:
		player._set_crouch(false)
	inp.touch_move = Vector2.ZERO
	inp.jump_held = false
	inp.sprint_held = false
	inp.crouch_held = false
	player.global_position = pos
	player.velocity = Vector3.ZERO
	player.stamina = Player.MAX_STAMINA
	rig._yaw = yaw_deg
	rig._yaw_goal = yaw_deg

func flat_speed() -> float:
	return Vector2(player.velocity.x, player.velocity.z).length()

func touch(index: int, pos: Vector2, pressed: bool) -> void:
	var e: InputEventScreenTouch = InputEventScreenTouch.new()
	e.index = index
	e.position = pos
	e.pressed = pressed
	ctl._input(e)

func drag(index: int, pos: Vector2, rel: Vector2) -> void:
	var e: InputEventScreenDrag = InputEventScreenDrag.new()
	e.index = index
	e.position = pos
	e.relative = rel
	ctl._input(e)

func _initialize() -> void:
	var scene: PackedScene = load("res://scenes/world/m2_arena.tscn")
	arena = scene.instantiate()
	root.add_child(arena)
	await frames(2)
	player = arena.player
	rig = arena.rig
	ctl = arena.controls
	inp = arena.input_state
	ctl.view_size = Vector2(1280, 720)
	ctl.relayout()
	await test_movement()
	await test_jump_and_steps()
	await test_crouch()
	await test_water()
	await test_camera()
	await test_touch()
	await test_layout()
	print("RESULT  passed=%d failed=%d" % [passed, failed])
	quit(1 if failed > 0 else 0)

func test_movement() -> void:
	place(Vector3(0, 0.05, 0))
	await frames(30)
	check("spawn settles on floor", player.is_on_floor() and absf(player.global_position.y) < 0.1, "y=%.3f" % player.global_position.y)
	var z0: float = player.global_position.z
	inp.touch_move = Vector2(0, -1)
	await frames(60)
	check("walk speed 2.0", absf(flat_speed() - 2.0) < 0.1, "v=%.2f" % flat_speed())
	check("walk moves forward (-Z)", player.global_position.z < z0 - 1.5, "dz=%.2f" % (player.global_position.z - z0))
	inp.sprint_held = true
	await frames(30)
	check("sprint 1.6x walk", absf(flat_speed() - Player.WALK_SPEED * 1.6) < 0.15, "v=%.2f" % flat_speed())
	check("sprint drains stamina", player.stamina < 100.0 - 5.0, "stamina=%.1f" % player.stamina)
	inp.sprint_held = false
	inp.touch_move = Vector2.ZERO
	await frames(130)
	check("stamina regenerates after delay", player.stamina > 95.0, "stamina=%.1f" % player.stamina)
	# Camera-relative movement: yaw +90 means forward is -X.
	place(Vector3(0, 0.05, 0), 90.0)
	await frames(10)
	inp.touch_move = Vector2(0, -1)
	await frames(40)
	check("movement follows camera yaw", player.velocity.x < -1.8 and absf(player.velocity.z) < 0.2, "v=%s" % str(player.velocity))
	inp.touch_move = Vector2.ZERO
	# Keyboard fallback.
	place(Vector3(0, 0.05, 0))
	Input.action_press("move_forward")
	await frames(40)
	check("keyboard fallback moves", player.velocity.z < -1.8, "vz=%.2f" % player.velocity.z)
	Input.action_release("move_forward")
	await frames(20)
	# Terminal velocity.
	place(Vector3(20, 200, 25))
	var min_vy: float = 0.0
	for i: int in 240:
		await physics_frame
		min_vy = minf(min_vy, player.velocity.y)
	check("terminal velocity capped", min_vy >= -Player.TERMINAL_VELOCITY - 0.01, "min_vy=%.2f" % min_vy)

func test_jump_and_steps() -> void:
	place(Vector3(20, 0.05, 25))
	await frames(20)
	var y0: float = player.global_position.y
	var top: float = y0
	var fell: Array = []
	player.landed.connect(func(d: float) -> void: fell.append(d))
	inp.jump_held = true
	for i: int in 70:
		await physics_frame
		top = maxf(top, player.global_position.y)
		if i == 2:
			inp.jump_held = false
	check("jump height about 1.3 blocks", top - y0 > 1.15 and top - y0 < 1.45, "h=%.2f" % (top - y0))
	check("only one jump (no double jump)", top - y0 < 1.5)
	check("landing signal fired", fell.size() >= 1, "fall=%s" % str(fell))
	# 1-block step is jumpable.
	place(Vector3(-6, 0.05, -2.5))
	await frames(10)
	inp.touch_move = Vector2(0, -1)
	inp.jump_held = true
	await frames(5)
	inp.jump_held = false
	await frames(80)
	inp.touch_move = Vector2.ZERO
	await frames(20)
	check("jump onto 1-block step", absf(player.global_position.y - 1.0) < 0.1 and player.global_position.z < -4.0, "pos=%s" % str(player.global_position))
	# 2-block wall cannot be climbed by one jump.
	place(Vector3(-6, 0.05, -9.0))
	await frames(10)
	inp.touch_move = Vector2(0, -1)
	inp.jump_held = true
	await frames(5)
	inp.jump_held = false
	await frames(80)
	inp.touch_move = Vector2.ZERO
	await frames(20)
	check("2-block wall blocks a single jump", player.global_position.y < 0.2, "y=%.2f" % player.global_position.y)

func test_crouch() -> void:
	place(Vector3(20, 0.05, 25))
	await frames(20)
	inp.set_crouch(true)
	inp.set_crouch(false)
	await frames(2)
	check("crouch toggles on tap", player.is_crouching)
	check("crouch collider is half height", is_equal_approx(player._shape.height, Player.CROUCH_HEIGHT), "h=%.2f" % player._shape.height)
	inp.touch_move = Vector2(0, -1)
	await frames(60)
	check("crouch speed half of walk", absf(flat_speed() - Player.WALK_SPEED * 0.5) < 0.1, "v=%.2f" % flat_speed())
	inp.touch_move = Vector2.ZERO
	inp.set_crouch(true)
	inp.set_crouch(false)
	await frames(2)
	check("crouch toggles back off", not player.is_crouching)
	# Low tunnel: ceiling bottom at 1.2 blocks.
	place(Vector3(-9, 0.05, 8), 90.0)
	await frames(10)
	inp.touch_move = Vector2(0, -1)
	await frames(120)
	var x_standing: float = player.global_position.x
	check("standing player cannot enter low tunnel", x_standing > -10.8, "x=%.2f" % x_standing)
	inp.touch_move = Vector2.ZERO
	place(Vector3(-9, 0.05, 8), 90.0)
	inp.set_crouch(true)
	inp.set_crouch(false)
	await frames(10)
	inp.touch_move = Vector2(0, -1)
	await frames(240)
	inp.touch_move = Vector2.ZERO
	check("crouching player enters low tunnel", player.global_position.x < -12.5, "x=%.2f" % player.global_position.x)
	inp.set_crouch(true)
	inp.set_crouch(false)
	await frames(5)
	check("cannot stand up under a ceiling", player.is_crouching)

func test_water() -> void:
	# Fall into the deep pool.
	place(Vector3(15, 1.0, 0))
	await frames(120)
	check("deep water: swim at surface", player.mode == Player.Mode.SWIM_SURFACE, "mode=%d y=%.2f" % [player.mode, player.global_position.y])
	check("floats with head above water", absf(player.global_position.y - (-0.3 - Player.SWIM_FLOAT_OFFSET)) < 0.3, "y=%.2f" % player.global_position.y)
	check("surface: head not underwater", not player.head_underwater)
	inp.touch_move = Vector2(1, 0)
	await frames(40)
	check("swim speed 0.5x walk", absf(flat_speed() - Player.WALK_SPEED * 0.5) < 0.1, "v=%.2f" % flat_speed())
	var st: float = player.stamina
	await frames(60)
	check("swimming drains stamina slowly", player.stamina < st and st - player.stamina < 6.0, "d=%.2f" % (st - player.stamina))
	inp.touch_move = Vector2.ZERO
	inp.crouch_held = true
	await frames(60)
	check("hold crouch to dive", player.mode == Player.Mode.SWIM_DIVE and player.head_underwater, "mode=%d y=%.2f" % [player.mode, player.global_position.y])
	check("dive stops on pool floor", player.global_position.y > -6.2, "y=%.2f" % player.global_position.y)
	inp.crouch_held = false
	inp.jump_held = true
	await frames(120)
	inp.jump_held = false
	await frames(30)
	check("hold jump to rise to the surface", player.mode == Player.Mode.SWIM_SURFACE and absf(player.global_position.y + 1.8) < 0.3, "y=%.2f mode=%d" % [player.global_position.y, player.mode])
	# Exit onto the shelf: swim to the wall at x=8 then press jump.
	place(Vector3(10, -1.8, 0), 90.0)
	await frames(10)
	inp.touch_move = Vector2(0, -1)
	await frames(100)
	inp.jump_held = true
	await frames(3)
	inp.jump_held = false
	await frames(60)
	inp.touch_move = Vector2.ZERO
	await frames(30)
	check("hop out of deep water onto shelf", player.global_position.x < 8.1 and absf(player.global_position.y + 1.0) < 0.15, "pos=%s mode=%d" % [str(player.global_position), player.mode])
	# Shallow shelf: wade at half speed.
	place(Vector3(7, -0.9, 6), 0.0)
	await frames(20)
	check("shallow water is wade mode", player.mode == Player.Mode.WADE, "mode=%d" % player.mode)
	inp.touch_move = Vector2(0, -1)
	await frames(30)
	check("wade speed half", absf(flat_speed() - Player.WALK_SPEED * 0.5) < 0.1, "v=%.2f" % flat_speed())
	inp.touch_move = Vector2.ZERO
	place(Vector3(0, 0.05, 0))
	await frames(10)

func test_camera() -> void:
	rig.set_zoom(-100.0)
	check("zoom clamps at 2", is_equal_approx(rig.zoom_distance, 2.0))
	rig.set_zoom(100.0)
	check("zoom clamps at 14", is_equal_approx(rig.zoom_distance, 14.0))
	rig.set_zoom(6.0)
	rig.sensitivity = 5.0
	rig._yaw = 0.0
	rig._yaw_goal = 0.0
	rig.apply_look(Vector2(100, 0))
	var yaw5: float = rig._yaw
	rig._yaw = 0.0
	rig._yaw_goal = 0.0
	rig.sensitivity = 10.0
	rig.apply_look(Vector2(100, 0))
	check("sensitivity doubles turn rate", absf(rig._yaw) > absf(yaw5) * 1.9, "s5=%.1f s10=%.1f" % [yaw5, rig._yaw])
	rig.sensitivity = 5.0
	rig.apply_look(Vector2(0, -100000))
	check("pitch clamped to 80", absf(rig.pitch_degrees()) <= 80.01, "pitch=%.1f" % rig.pitch_degrees())
	rig._pitch = -15.0
	rig._pitch_goal = -15.0
	# Camera pulled in by a wall: player east of the 4x3x4 block at x -8..-4, camera behind toward -x.
	place(Vector3(-3.0, 0.05, -16), -90.0)
	await frames(30)
	check("camera moves closer when blocked", rig.current_distance() < 3.5, "d=%.2f zoom=%.1f" % [rig.current_distance(), rig.zoom_distance])
	place(Vector3(20, 0.05, 25), 0.0)
	await frames(30)
	check("camera at full zoom in open space", rig.current_distance() > 5.0, "d=%.2f" % rig.current_distance())
	rig.set_first_person(true)
	await frames(10)
	check("first-person camera at the eyes, model hidden", rig.current_distance() < 0.3 and not player._model.visible, "d=%.2f" % rig.current_distance())
	rig.set_first_person(false)
	await frames(10)
	check("third-person restored", player._model.visible and rig.current_distance() > 5.0)

func test_touch() -> void:
	place(Vector3(20, 0.05, 25))
	await frames(10)
	var jc: Dictionary = ctl.circle("joystick")
	var c: Vector2 = jc["center"]
	touch(0, c + Vector2(60, 0), true)
	check("joystick half deflection", absf(inp.touch_move.x - 60.0 / 110.0) < 0.02, "m=%s" % str(inp.touch_move))
	drag(0, c + Vector2(400, 0), Vector2(340, 0))
	check("joystick clamps to length 1", absf(inp.touch_move.length() - 1.0) < 0.01, "m=%s" % str(inp.touch_move))
	drag(0, c + Vector2(5, 0), Vector2(-395, 0))
	check("joystick dead zone", inp.touch_move == Vector2.ZERO)
	drag(0, c + Vector2(0, -110), Vector2(-5, -105))
	# Second finger on attack while the joystick is held.
	var attacks: Array = []
	inp.attack_pressed.connect(func() -> void: attacks.append(1))
	touch(1, (ctl.circle("attack")["center"] as Vector2), true)
	check("two fingers: joystick and attack at once", inp.touch_move.y < -0.9 and inp.attack_held and attacks.size() == 1)
	touch(2, (ctl.circle("jump")["center"] as Vector2), true)
	touch(3, (ctl.circle("sprint")["center"] as Vector2), true)
	check("four fingers: joystick, attack, jump, sprint", inp.jump_held and inp.sprint_held and inp.attack_held and inp.touch_move.y < -0.9)
	await frames(30)
	check("player runs and jumps from touch input", flat_speed() > 3.0, "v=%.2f" % flat_speed())
	touch(1, Vector2.ZERO, false)
	touch(2, Vector2.ZERO, false)
	touch(3, Vector2.ZERO, false)
	touch(0, Vector2.ZERO, false)
	check("release clears everything", inp.touch_move == Vector2.ZERO and not inp.attack_held and not inp.jump_held and not inp.sprint_held)
	# Crouch button taps toggle and hold dives.
	touch(4, (ctl.circle("crouch")["center"] as Vector2), true)
	touch(4, Vector2.ZERO, false)
	await frames(3)
	check("crouch button taps to crouch", player.is_crouching)
	touch(4, (ctl.circle("crouch")["center"] as Vector2), true)
	touch(4, Vector2.ZERO, false)
	await frames(3)
	check("crouch button taps to stand", not player.is_crouching)
	# Look drag on the right half, not from a button.
	inp.consume_look()
	touch(5, Vector2(900, 200), true)
	drag(5, Vector2(930, 200), Vector2(30, 0))
	touch(5, Vector2.ZERO, false)
	check("look drag on right half", inp.consume_look() == Vector2(30, 0))
	touch(6, (ctl.circle("attack")["center"] as Vector2), true)
	drag(6, (ctl.circle("attack")["center"] as Vector2) + Vector2(20, 0), Vector2(20, 0))
	touch(6, Vector2.ZERO, false)
	check("drag that starts on a button does not look", inp.consume_look() == Vector2.ZERO)
	touch(7, Vector2(100, 200), true)
	drag(7, Vector2(130, 200), Vector2(30, 0))
	touch(7, Vector2.ZERO, false)
	check("fixed joystick: touch on left half upper area does nothing", inp.consume_look() == Vector2.ZERO and inp.touch_move == Vector2.ZERO)
	# Pinch zoom.
	inp.consume_zoom()
	touch(8, Vector2(800, 200), true)
	touch(9, Vector2(1000, 200), true)
	drag(9, Vector2(900, 200), Vector2(-100, 0))
	var zoom_out: float = inp.consume_zoom()
	drag(9, Vector2(1100, 200), Vector2(200, 0))
	var zoom_in: float = inp.consume_zoom()
	touch(8, Vector2.ZERO, false)
	touch(9, Vector2.ZERO, false)
	check("pinch in zooms out, pinch out zooms in", zoom_out > 0.5 and zoom_in < -0.5, "out=%.2f in=%.2f" % [zoom_out, zoom_in])
	check("two-finger pinch does not rotate the camera", inp.consume_look() == Vector2.ZERO)
	# Floating joystick.
	ctl.configure(false, 1.0, 1.0, true)
	touch(10, Vector2(300, 500), true)
	drag(10, Vector2(360, 500), Vector2(60, 0))
	check("floating joystick centres on the touch", absf(inp.touch_move.x - 60.0 / 110.0) < 0.02, "m=%s" % str(inp.touch_move))
	touch(10, Vector2.ZERO, false)
	ctl.configure(false, 1.0, 1.0, false)

func test_layout() -> void:
	var views: Array[Vector2] = [Vector2(1280, 720), Vector2(1600, 720), Vector2(1920, 886), Vector2(1180, 720)]
	var all_ok: bool = true
	var detail: String = ""
	for view: Vector2 in views:
		for left: bool in [false, true]:
			for s: float in [0.7, 1.0, 1.3]:
				var l: Dictionary = TouchLayout.compute(view, left, s, s)
				var names: Array = l.keys()
				for i: int in names.size():
					var a: Dictionary = l[names[i]]
					var ac: Vector2 = a["center"]
					var ar: float = a["radius"]
					if ac.x - ar < 0 or ac.y - ar < 0 or ac.x + ar > view.x or ac.y + ar > view.y:
						all_ok = false
						detail += " offscreen:%s@%s,%s,%.1f" % [names[i], str(view), left, s]
					for j: int in range(i + 1, names.size()):
						var b: Dictionary = l[names[j]]
						if ac.distance_to(b["center"]) < ar + (b["radius"] as float):
							all_ok = false
							detail += " overlap:%s/%s@%s,%s,%.1f" % [names[i], names[j], str(view), left, s]
	check("layout: no overlap and all on screen (4 views, both hands, 3 scales)", all_ok, detail)
	var r: Dictionary = TouchLayout.compute(Vector2(1280, 720), false, 1.0, 1.0)
	var l2: Dictionary = TouchLayout.compute(Vector2(1280, 720), true, 1.0, 1.0)
	check("left-handed layout mirrors horizontally", absf((r["attack"]["center"] as Vector2).x + (l2["attack"]["center"] as Vector2).x - 1280.0) < 0.01 and (r["joystick"]["center"] as Vector2).x < 640.0 and (l2["joystick"]["center"] as Vector2).x > 640.0)
	check("look area flips with handedness", TouchLayout.in_look_area(Vector2(1280, 720), false, Vector2(900, 100)) and TouchLayout.in_look_area(Vector2(1280, 720), true, Vector2(300, 100)) and not TouchLayout.in_look_area(Vector2(1280, 720), true, Vector2(900, 100)))
