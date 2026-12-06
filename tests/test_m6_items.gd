extends SceneTree
## Module 6 logic checks: inventory, consumables, recipes, crafting queue (GDD 8, 10).
var fails: int = 0
func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		fails += 1
func _initialize() -> void:
	var inv: Inventory = Inventory.new()
	check("add 70 wood -> stacks of 64 and 6", inv.add(&"wood", 70) == 0 and inv.count_of(&"wood") == 70 and (inv.slots[0]["count"] as int) == 64 and (inv.slots[1]["count"] as int) == 6)
	check("food stacks to 16", inv.add(&"berries", 20) == 0 and (inv.slots[2]["count"] as int) == 16 and (inv.slots[3]["count"] as int) == 4)
	check("tools do not stack", inv.add(&"torch", 2) == 0 and inv.count_of(&"torch") == 2 and (inv.slots[4]["count"] as int) == 1)
	check("unknown item rejected", inv.add(&"nope", 1) == 1)
	check("remove too many changes nothing", not inv.remove(&"wood", 71) and inv.count_of(&"wood") == 70)
	check("remove 66 wood", inv.remove(&"wood", 66) and inv.count_of(&"wood") == 4)
	var full: Inventory = Inventory.new()
	var left: int = full.add(&"wood", Inventory.SIZE * 64 + 5)
	check("full inventory returns leftover 5", left == 5)
	var sp: Inventory = Inventory.new()
	sp.add(&"stone", 9)
	check("split 9 -> 5 and 4", sp.split(0) and (sp.slots[0]["count"] as int) == 5 and (sp.slots[1]["count"] as int) == 4)
	sp.move(1, 0)
	check("drag merges same item", (sp.slots[0]["count"] as int) == 9 and sp.slots[1]["id"] == &"")
	check("tab filter", sp.indices_for_tab("materials").size() == 1 and sp.indices_for_tab("food").is_empty())
	# consumables
	var st: SurvivalStats = SurvivalStats.new()
	var ci: Inventory = Inventory.new()
	ci.add(&"berries", 2)
	st.hunger = 50.0
	check("berries +10 hunger", Consumables.use(ci, &"berries", st, null) and is_equal_approx(st.hunger, 60.0) and ci.count_of(&"berries") == 1)
	ci.add(&"bandage", 1)
	check("bandage refused when not bleeding, not consumed", not Consumables.use(ci, &"bandage", st, null) and ci.count_of(&"bandage") == 1)
	st.start_bleeding()
	check("bandage stops bleeding", Consumables.use(ci, &"bandage", st, null) and st.bleed_left == 0.0 and ci.count_of(&"bandage") == 0)
	ci.add(&"splint", 1)
	st.break_limb()
	check("splint fixes limb", Consumables.use(ci, &"splint", st, null) and not st.limb_broken)
	ci.add(&"cooked_meat", 1)
	st.health = 50.0
	st.hunger = 20.0
	Consumables.use(ci, &"cooked_meat", st, null)
	for i: int in 10:
		st.tick(1.0, {})
	check("cooked meat: +40 hunger (minus drain) and +10 health over 10 s", st.hunger > 55.0 and st.health >= 59.9 and st.health <= 61.1)
	ci.add(&"healing_draught", 1)
	st.health = 10.0
	Consumables.use(ci, &"healing_draught", st, null)
	for i: int in 5:
		st.tick(1.0, {})
	check("healing draught +50 over 5 s", is_equal_approx(st.health, 60.0))
	ci.add(&"calm_tea", 1)
	st.fear = 85.0
	Consumables.use(ci, &"calm_tea", st, null)
	check("calm tea lowers felt fear by 30 (85 -> 55, no stamina block)", is_equal_approx(st.fear_value(), 55.0) and not st.fear_blocks_stamina())
	st.tick(181.0, {"fear_target": 85.0})
	check("calm tea ends after 3 minutes", is_equal_approx(st.fear_value(), st.fear) and st.calm_left == 0.0)
	ci.add(&"swim_charm", 1)
	Consumables.use(ci, &"swim_charm", st, null)
	var ox: float = st.oxygen
	st.tick(10.0, {"underwater": true})
	check("swim charm: no oxygen drain for 90 s", is_equal_approx(st.oxygen, ox))
	for i4: int in 85:
		st.tick(1.0, {"underwater": true})
	check("oxygen drains again after the charm", st.oxygen < ox)
	check("dead player cannot use items", (func() -> bool:
		var d: SurvivalStats = SurvivalStats.new()
		d.hurt(1000.0, "test")
		var i2: Inventory = Inventory.new()
		i2.add(&"berries", 1)
		return not Consumables.use(i2, &"berries", d, null)).call())
	# recipes and queue
	var ri: Inventory = Inventory.new()
	check("cannot craft without ingredients", not Recipes.can_craft(ri, Recipes.find(&"bandage"), "hand", 0))
	ri.add(&"fiber", 2)
	ri.add(&"hide", 1)
	check("can craft bandage by hand", Recipes.can_craft(ri, Recipes.find(&"bandage"), "hand", 0))
	check("axe needs a workbench", not Recipes.can_craft(ri, Recipes.find(&"stone_axe"), "bench", 0))
	var q: CraftingQueue = CraftingQueue.new()
	q.inv = ri
	q.bench_tier = 0
	root.add_child(q)
	check("start takes ingredients", q.start(&"bandage") and ri.count_of(&"fiber") == 0 and ri.count_of(&"bandage") == 0)
	q._process(1.0)
	check("not finished after 1 s", ri.count_of(&"bandage") == 0)
	q.station_alive = false
	q._process(5.0)
	check("paused while station destroyed", ri.count_of(&"bandage") == 0)
	q.station_alive = true
	q._process(1.1)
	check("bandage ready after 2 s total", ri.count_of(&"bandage") == 1 and q.jobs.is_empty())
	ri.add(&"raw_meat", 1)
	q.station = "campfire"
	check("cooking runs 30 s", q.start(&"cooked_meat"))
	q._process(29.0)
	check("meat not done at 29 s", ri.count_of(&"cooked_meat") == 0)
	q._process(1.1)
	check("meat done at 30 s", ri.count_of(&"cooked_meat") == 1)
	var tiny: Inventory = Inventory.new()
	for i3: int in Inventory.SIZE:
		tiny.slots[i3]["id"] = &"torch"
		tiny.slots[i3]["count"] = 1
	var q2: CraftingQueue = CraftingQueue.new()
	q2.inv = tiny
	q2.jobs.append({"recipe": &"bandage", "left": 0.1, "out": &"bandage", "qty": 1})
	q2._process(1.0)
	check("output kept while inventory is full", q2.jobs.size() == 1)
	tiny.remove(&"torch", 1)
	q2._process(0.1)
	check("output delivered once there is room", q2.jobs.is_empty() and tiny.count_of(&"bandage") == 1)
	check("log drops wood, stone drops stone, grass nothing", ItemDB.drop_for_block(TerrainGen.Block.LOG, Vector3i.ZERO) == &"wood" and ItemDB.drop_for_block(TerrainGen.Block.STONE, Vector3i.ZERO) == &"stone" and ItemDB.drop_for_block(TerrainGen.Block.GRASS, Vector3i.ZERO) == &"")
	var fib: int = 0
	for i5: int in 100:
		if ItemDB.drop_for_block(TerrainGen.Block.LEAVES, Vector3i(i5, 5, 3)) == &"fiber":
			fib += 1
	var run: int = 0
	var worst: int = 0
	var prev: bool = false
	for i6: int in 100:
		var f: bool = ItemDB.drop_for_block(TerrainGen.Block.LEAVES, Vector3i(i6, 5, 3)) == &"fiber"
		run = run + 1 if (i6 > 0 and f == prev) else 1
		worst = maxi(worst, run)
		prev = f
	check("fiber drops are not a checkerboard (longest run %d)" % worst, worst >= 2 and worst < 12)
	check("leaves drop fiber about half the time (%d of 100)" % fib, fib > 30 and fib < 70)
	var fresh: CraftingQueue = CraftingQueue.new()
	var fi: Inventory = Inventory.new()
	fi.add(&"wood", 4)
	fi.add(&"stone", 4)
	fi.add(&"fiber", 4)
	fresh.inv = fi
	check("a fresh queue cannot craft the stone axe (no workbench)", not fresh.start(&"stone_axe"))
	var ui: Inventory = Inventory.new()
	ui.add(&"berries", 4)
	ui.slots[5]["id"] = &"berries"
	ui.slots[5]["count"] = 2
	check("remove_at takes from the chosen slot", ui.remove_at(0, 1) and (ui.slots[0]["count"] as int) == 3 and (ui.slots[5]["count"] as int) == 2)
	print("M6 item tests fails=", fails)
	quit(fails)
