extends SceneTree
## Module 3 walk test: the player walks over the real terrain; checks collision, speed and crossing time.

func _initialize() -> void:
	var island: Node3D = (load("res://scenes/world/m3_island.tscn") as PackedScene).instantiate()
	root.add_child(island)
	for i: int in 600:
		await physics_frame
		if (island.player as Player).is_physics_processing():
			break
	var p: Player = island.player
	print("physics started, pos ", p.global_position)
	var inp: InputState = island.input_state
	var rig: CameraRig = island.rig
	var fails: int = 0
	var yaw: float = 0.0
	# Find the yaw that heads east (+X).
	var best: float = -1.0
	for y: float in [0.0, 90.0, 180.0, 270.0]:
		rig._yaw = y
		rig._yaw_goal = y
		var s: Vector3 = p.global_position
		inp.touch_move = Vector2(0, -1)
		for i: int in 10:
			await physics_frame
		var dx: float = p.global_position.x - s.x
		inp.touch_move = Vector2.ZERO
		for i: int in 20:
			await physics_frame
		if dx > best:
			best = dx
			yaw = y
	print("east yaw ", yaw)
	rig._yaw = yaw
	rig._yaw_goal = yaw
	var start: Vector3 = p.global_position
	var path3d: float = 0.0
	var last: Vector3 = start
	var min_clear: float = 999.0
	inp.touch_move = Vector2(0, -1)
	var steps: int = 60 * 45
	for i: int in steps:
		inp.touch_move = Vector2(sin(i / 45.0) * 0.6, -1) # weave a little so dense forest trunks can be passed
		await physics_frame
		var pos: Vector3 = p.global_position
		path3d += pos.distance_to(last)
		last = pos
		var ground: float = float(TerrainGen.height_at(floori(pos.x), floori(pos.z))) + 1.0
		min_clear = minf(min_clear, pos.y - ground)
	var dist: float = p.global_position.x - start.x
	var secs: float = steps / 60.0
	print("walked x ", dist, " in ", secs, " s; speed ", dist / secs, " path3d ", path3d, " end ", p.global_position)
	if min_clear < -0.6:
		print("FAIL fell into terrain, min clearance ", min_clear)
		fails += 1
	else:
		print("PASS stayed on terrain, min clearance ", min_clear)
	if dist < 50.0:
		print("FAIL did not progress")
		fails += 1
	else:
		print("PASS progressed")
	print("FAILS ", fails)
	quit(1 if fails > 0 else 0)
