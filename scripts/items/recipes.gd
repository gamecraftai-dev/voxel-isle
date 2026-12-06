class_name Recipes
extends RefCounted
## Crafting and cooking recipes (GDD 10). The GDD gives times by class (10.4) and workbench tiers (10.3), not the
## ingredient lists: the lists below are team design decisions D-07 and can change.
## Fields: in (ingredient id -> count), out (id), qty, time (seconds, GDD 10.4), bench (0 none, 1 basic, 2 improved, 3 advanced),
## station ("hand", "bench" or "campfire"). Slots 3 by 3 grid recipes need bench 1 or higher except hand recipes (bench 0).

const LIST: Array[Dictionary] = [
	{"id": &"bandage", "in": {&"fiber": 2, &"hide": 1}, "out": &"bandage", "qty": 1, "time": 2.0, "bench": 0, "station": "hand"},
	{"id": &"splint", "in": {&"wood": 2, &"hide": 1}, "out": &"splint", "qty": 1, "time": 2.0, "bench": 0, "station": "hand"},
	{"id": &"torch", "in": {&"wood": 1, &"fiber": 1}, "out": &"torch", "qty": 1, "time": 2.0, "bench": 0, "station": "hand"},
	{"id": &"water_bottle", "in": {&"clay": 1}, "out": &"water_bottle", "qty": 1, "time": 2.0, "bench": 1, "station": "bench"},
	{"id": &"stone_axe", "in": {&"wood": 2, &"stone": 2, &"fiber": 1}, "out": &"stone_axe", "qty": 1, "time": 5.0, "bench": 1, "station": "bench"},
	{"id": &"stone_hatchet", "in": {&"wood": 1, &"stone": 2, &"fiber": 1}, "out": &"stone_hatchet", "qty": 1, "time": 5.0, "bench": 1, "station": "bench"},
	{"id": &"bone_club", "in": {&"bone": 3, &"fiber": 1}, "out": &"bone_club", "qty": 1, "time": 5.0, "bench": 1, "station": "bench"},
	{"id": &"healing_draught", "in": {&"berries": 3, &"water_bottle": 1}, "out": &"healing_draught", "qty": 1, "time": 2.0, "bench": 1, "station": "bench"},
	{"id": &"cooked_meat", "in": {&"raw_meat": 1}, "out": &"cooked_meat", "qty": 1, "time": 30.0, "bench": 0, "station": "campfire"},
	{"id": &"fish", "in": {&"raw_fish": 1}, "out": &"fish", "qty": 1, "time": 30.0, "bench": 0, "station": "campfire"},
]

## Recipe with the given id, or an empty dictionary.
static func find(id: StringName) -> Dictionary:
	for r: Dictionary in LIST:
		if r["id"] == id:
			return r
	return {}

## True when the inventory holds every ingredient and the station and bench tier are met.
static func can_craft(inv: Inventory, r: Dictionary, station: String, bench_tier: int) -> bool:
	if r.is_empty() or r["station"] != station or bench_tier < (r["bench"] as int):
		return false
	for k: Variant in (r["in"] as Dictionary).keys():
		if not inv.has_items(k as StringName, (r["in"] as Dictionary)[k] as int):
			return false
	return true
