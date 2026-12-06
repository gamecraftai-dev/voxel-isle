class_name CraftingQueue
extends Node
## Runs crafting jobs over time (GDD 10.4: continues if the player walks away; pauses if the station is destroyed).
## Ingredients are taken when the job starts. The output is added when the timer ends; if the inventory is full it is kept
## until there is room.

signal finished(id: StringName)

var inv: Inventory
var station: String = "hand" ## "hand" until a Workbench or campfire exists
var bench_tier: int = 0
var station_alive: bool = true
var jobs: Array[Dictionary] = []

## Starts a recipe. Returns false (nothing taken) when it cannot be crafted now.
func start(recipe_id: StringName) -> bool:
	var r: Dictionary = Recipes.find(recipe_id)
	if not Recipes.can_craft(inv, r, station, bench_tier):
		return false
	for k: Variant in (r["in"] as Dictionary).keys():
		inv.remove(k as StringName, (r["in"] as Dictionary)[k] as int)
	jobs.append({"recipe": recipe_id, "left": r["time"] as float, "out": r["out"], "qty": r["qty"]})
	return true

func _process(delta: float) -> void:
	if jobs.is_empty() or not station_alive:
		return
	var j: Dictionary = jobs[0]
	j["left"] = (j["left"] as float) - delta
	if (j["left"] as float) > 0.0:
		return
	var rest: int = inv.add(j["out"] as StringName, j["qty"] as int)
	if rest > 0:
		j["qty"] = rest
		j["left"] = 0.0
		return
	jobs.pop_front()
	finished.emit(j["recipe"] as StringName)
