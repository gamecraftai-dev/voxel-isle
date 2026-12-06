extends SceneTree
## Promo capture driver (QA tooling, not part of the game). Run with Godot Movie Maker:
## VI_SCEN=beach|swim|peak godot --path . --write-movie out.avi --fixed-fps 30 --resolution 1920x1080 --script tools/promo/promo.gd
## It only sets the same inputs a player would, except "peak", which moves the player to the highest terrain column.

var island: Node3D
var player: Player
var inp: InputState
var rig: CameraRig

func _wait(sec: float) -> void:
	await create_timer(sec, true, true).timeout

func _face(dir: Vector3) -> void:
	var y: float = rad_to_deg(atan2(-dir.x, -dir.z))
	rig._yaw = y
	rig._yaw_goal = y

func _dir_to_sea() -> Vector3:
	var o: Vector3 = player.global_position
	var best: Vector3 = Vector3.RIGHT
	var best_d: float = 1e9
	for a: int in 24:
		var d: Vector3 = Vector3(cos(a * TAU / 24.0), 0.0, sin(a * TAU / 24.0))
		for s: int in range(4, 700, 4):
			if TerrainGen.height_at(int(o.x + d.x * s), int(o.z + d.z * s)) < -2:
				if s < best_d:
					best_d = s
					best = d
				break
	return best

func _initialize() -> void:
	island = (load("res://scenes/world/m3_island.tscn") as PackedScene).instantiate()
	root.add_child(island)
	for i: int in 900:
		await physics_frame
		if island.player.is_physics_processing():
			break
	player = island.player
	inp = island.input_state
	rig = island.rig
	await _wait(2.0)
	var scen: String = OS.get_environment("VI_SCEN")
	if scen == "beach":
		var t: float = 0.0
		while t < 4.0:
			rig._yaw_goal += 0.5
			rig._yaw = rig._yaw_goal
			t += 1.0 / 30.0
			await process_frame
		var d: Vector3 = -_dir_to_sea()
		_face(d)
		inp.touch_move = Vector2(0, -1)
		await _wait(4.0)
		inp.sprint_held = true
		await _wait(4.0)
		inp.sprint_held = false
		inp.touch_move = Vector2.ZERO
		await _wait(1.0)
	elif scen == "forest":
		for x: int in range(-1040, -900, 3):
			var h: int = TerrainGen.height_at(x, 0)
			if h >= 6 and h <= 25:
				player.global_position = Vector3(x + 0.5, h + 2.0, 0.5)
				break
		_face(Vector3(-1, 0, 0.1))
		await _wait(3.0)
		inp.touch_move = Vector2(0, -1)
		var t3: float = 0.0
		while t3 < 8.0:
			inp.touch_move = Vector2(sin(t3 * 0.9) * 0.5, -1)
			t3 += 1.0 / 30.0
			await process_frame
		inp.touch_move = Vector2.ZERO
	elif scen == "swim":
		_face(_dir_to_sea())
		inp.touch_move = Vector2(0, -1)
		inp.sprint_held = true
		var guard: float = 0.0
		while int(player.mode) < 2 and guard < 60.0:
			await _wait(0.25)
			guard += 0.25
		inp.sprint_held = false
		await _wait(6.0)
		inp.set_crouch(true)
		await _wait(5.0)
		inp.set_crouch(false)
		inp.touch_move = Vector2.ZERO
		await _wait(1.0)
	elif scen == "peak":
		var bx: int = 0
		var bz: int = 0
		var bh: int = -999
		for x: int in range(-1600, 1600, 16):
			for z: int in range(-1600, 1600, 16):
				var h: int = TerrainGen.height_at(x, z)
				if h > bh:
					bh = h
					bx = x
					bz = z
		print("PEAK ", bx, " ", bz, " h=", bh)
		player.global_position = Vector3(bx + 0.5, bh + 3.0, bz + 0.5)
		player.velocity = Vector3.ZERO
		await _wait(5.0)
		var t2: float = 0.0
		while t2 < 6.0:
			rig._yaw_goal += 0.6
			rig._yaw = rig._yaw_goal
			t2 += 1.0 / 30.0
			await process_frame
	quit()
