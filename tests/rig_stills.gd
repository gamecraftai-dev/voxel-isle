extends SceneTree
## Renders the rigged humanoid in several animations to PNGs (visual check). Run with a display.
func _initialize() -> void:
	var m: Node3D = RiggedHumanoid.build()
	var ap: AnimationPlayer = RiggedHumanoid.animation_player(m)
	print("anims: ", ap.get_animation_list())
	var held: HeldTool = HeldTool.attach(m)
	var cam: Camera3D = Camera3D.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.6, 0.8, 0.95)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.9, 0.9, 0.9)
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	root.add_child(m)
	root.add_child(cam)
	cam.look_at_from_position(Vector3(1.6, 1.1, -2.6), Vector3(0, 0.9, 0))
	cam.current = true
	var names: Array = ["Idle", "Walk", "Sprint", "Swim_Fwd", "Jump", "Crouch_Idle", "Death01", "Sword_Attack"]
	var out: String = OS.get_cmdline_user_args()[0]
	for n: String in names:
		if not ap.has_animation(n):
			print("MISSING ", n)
			continue
		ap.play(n)
		ap.seek(0.3, true)
		await create_timer(0.2).timeout
		await process_frame
		root.get_viewport().get_texture().get_image().save_png("%s/rig_%s.png" % [out, n])
	quit()
