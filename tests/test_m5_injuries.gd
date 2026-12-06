extends SceneTree
## Module 5 injuries and Lost Pack checks (GDD 9.6, 4.5), headless logic.
var fails: int = 0
func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		fails += 1
func _initialize() -> void:
	var st: SurvivalStats = SurvivalStats.new()
	st.start_bleeding()
	for i: int in 10:
		st.tick(1.0, {})
	check("bleeding drains 1 health per second (10 s -> 90)", is_equal_approx(st.health, 90.0))
	for i: int in 15:
		st.tick(1.0, {})
	check("bleeding stops after 20 s total (health 80)", is_equal_approx(st.health, 80.0) and st.bleed_left == 0.0)
	var s2: SurvivalStats = SurvivalStats.new()
	s2.health = 50.0
	s2.start_bleeding()
	s2.tick(5.0, {})
	check("no regeneration while bleeding", is_equal_approx(s2.health, 45.0))
	s2.bandage()
	check("bandage stops bleeding at once", s2.bleed_left == 0.0)
	s2.tick(10.0, {})
	check("regeneration resumes after bandage", is_equal_approx(s2.health, 46.0))
	var s3: SurvivalStats = SurvivalStats.new()
	s3.health = 5.0
	s3.start_bleeding()
	s3.tick(6.0, {})
	check("bleeding can kill with cause", not s3.alive and s3.cause == "bleeding")
	var s4: SurvivalStats = SurvivalStats.new()
	check("speed normal", s4.move_multiplier() == 1.0)
	s4.break_limb()
	check("broken limb slows 20 percent", is_equal_approx(s4.move_multiplier(), 0.8))
	s4.splint()
	check("splint restores speed", s4.move_multiplier() == 1.0)
	var bar: Hotbar = Hotbar.new()
	bar.slots[0]["block"] = TerrainGen.Block.PLANK
	bar.slots[0]["count"] = 10
	bar.slots[1]["block"] = TerrainGen.Block.GLASS
	bar.slots[1]["count"] = 1
	var dropped: Array[Dictionary] = LostPack.take_half(bar)
	check("half of 10 dropped, 5 left", (bar.slots[0]["count"] as int) == 5 and (dropped[0]["count"] as int) == 5)
	check("single item is dropped, slot emptied", (bar.slots[1]["count"] as int) == 0 and (bar.slots[1]["block"] as int) == 0)
	var pl: Node3D = Node3D.new()
	root.add_child(pl)
	pl.set_physics_process(true)
	await process_frame
	pl.global_position = Vector3(50, 0, 0)
	var pack: LostPack = LostPack.spawn(root, Vector3.ZERO, dropped, pl, bar)
	pack._physics_process(0.1)
	check("pack not collected from far away", is_instance_valid(pack) and not pack.is_queued_for_deletion())
	pl.global_position = Vector3(1, 0, 0)
	pack._physics_process(0.1)
	check("pack collected when near, items back", (bar.slots[0]["count"] as int) == 10 and pack.is_queued_for_deletion())
	var p2: LostPack = LostPack.spawn(root, Vector3.ZERO, dropped, pl, bar)
	pl.global_position = Vector3(50, 0, 0)
	p2._physics_process(LostPack.LIFETIME_SEC + 1.0)
	check("pack expires after 30 minutes", p2.is_queued_for_deletion())
	var inv2: Inventory = Inventory.new()
	inv2.add(&"wood", 5)
	inv2.add(&"torch", 1)
	var bar2: Hotbar = Hotbar.new()
	var d2: Array[Dictionary] = LostPack.take_half(bar2, inv2)
	check("item stacks halve too (5 -> 2 left, torch dropped)", inv2.count_of(&"wood") == 2 and inv2.count_of(&"torch") == 0 and d2.size() == 2)
	var pl3: Node3D = Node3D.new()
	root.add_child(pl3)
	pl3.set_physics_process(true)
	pl3.global_position = Vector3(30, 0, 0)
	var p3: LostPack = LostPack.spawn(root, Vector3.ZERO, d2, pl3, bar2)
	p3.inventory = inv2
	pl3.global_position = Vector3(1, 0, 0)
	p3._physics_process(0.1)
	check("item stacks return from the pack", inv2.count_of(&"wood") == 5 and inv2.count_of(&"torch") == 1)
	print("M5 injuries tests fails=", fails)
	quit(fails)
