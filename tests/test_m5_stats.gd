extends SceneTree
## Module 5 survival stat tests (headless).
var fails: int = 0
func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		fails += 1
func _init() -> void:
	var s: SurvivalStats = SurvivalStats.new()
	for i: int in 250:
		s.tick(0.1, {})
	check("hunger drops 1 per 25 s at rest", is_equal_approx(s.hunger, 99.0))
	check("thirst drops 1 per 18 s at rest (25 s -> 1)", is_equal_approx(s.thirst, 99.0))
	var a: SurvivalStats = SurvivalStats.new()
	for i: int in 200:
		a.tick(0.125, {"active": true})
	check("active drains twice as fast", is_equal_approx(a.hunger, 98.0))
	var h: SurvivalStats = SurvivalStats.new()
	h.hunger = 0.0
	for i: int in 100:
		h.tick(0.1, {})
	check("starving drains 2 hp/s (10 s -> -20)", absf(h.health - 80.0) < 0.5)
	var o: SurvivalStats = SurvivalStats.new()
	for i: int in 300:
		o.tick(0.1, {"underwater": true})
	check("oxygen drains 1/s underwater", absf(o.oxygen - 70.0) < 0.5)
	o.oxygen = 0.0
	var hp0: float = o.health
	for i: int in 20:
		o.tick(0.1, {"underwater": true})
	check("drowning drains 5 hp/s", absf(hp0 - o.health - 10.0) < 0.5)
	for i: int in 40:
		o.tick(0.1, {})
	check("oxygen refills at surface", o.oxygen > 50.0)
	var r: SurvivalStats = SurvivalStats.new()
	r.health = 50.0
	for i: int in 160:
		r.tick(0.125, {})
	check("regen 1 hp per 10 s (20 s -> +2)", absf(r.health - 52.0) < 0.5)
	var c: SurvivalStats = SurvivalStats.new()
	c.warmth = 20.0
	c.tick(10.0, {"warmth_target": 20.0})
	check("cold below 30 drains health", c.health < 100.0)
	var f: SurvivalStats = SurvivalStats.new()
	f.tick(15.0, {"fear_target": 90.0})
	check("fear rises toward target", f.fear > 55.0 and f.fear_vignette() and not f.fear_blocks_stamina())
	f.tick(20.0, {"fear_target": 90.0})
	check("fear 80+ blocks stamina regen", f.fear_blocks_stamina())
	var d: SurvivalStats = SurvivalStats.new()
	d.hurt(150.0, "test")
	check("death records cause", (not d.alive) and d.cause == "test")
	var w: SurvivalStats = SurvivalStats.new()
	w.hunger = 10.0
	w.consume(40.0, 40.0)
	check("consume clamps and adds", w.hunger == 50.0 and w.thirst == 100.0)
	print("M5 stats tests fails=", fails)
	quit(fails)
