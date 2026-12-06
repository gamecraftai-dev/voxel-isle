class_name Inventory
extends RefCounted
## Player inventory grid, 6 columns on phones (GDD 14.5). Stack limits come from ItemDB (GDD 8.9).

signal changed

const COLUMNS: int = 6
const ROWS: int = 6 ## 36 slots; GDD gives no total, see DESIGN_DECISIONS D-06
const SIZE: int = COLUMNS * ROWS

## Per slot: {"id": StringName, "count": int}. Empty slot has id &"" and count 0.
var slots: Array[Dictionary] = []

func _init() -> void:
	for i: int in SIZE:
		slots.append({"id": &"", "count": 0})

## Adds items, filling matching stacks first. Returns how many did not fit.
func add(id: StringName, count: int) -> int:
	if not ItemDB.has(id) or count <= 0:
		return count
	var left: int = count
	var limit: int = ItemDB.stack_of(id)
	for s: Dictionary in slots:
		if left <= 0:
			break
		if s["id"] == id and (s["count"] as int) < limit:
			var put: int = mini(limit - (s["count"] as int), left)
			s["count"] = (s["count"] as int) + put
			left -= put
	for s2: Dictionary in slots:
		if left <= 0:
			break
		if s2["id"] == &"":
			var put2: int = mini(limit, left)
			s2["id"] = id
			s2["count"] = put2
			left -= put2
	if left != count:
		changed.emit()
	return left

## Total count of an item across all slots.
func count_of(id: StringName) -> int:
	var n: int = 0
	for s: Dictionary in slots:
		if s["id"] == id:
			n += s["count"] as int
	return n

## True when at least count of the item is held.
func has_items(id: StringName, count: int) -> bool:
	return count_of(id) >= count

## Removes count of an item (later slots first). Returns false and changes nothing when not enough is held.
## Removes count items from one slot (the selected one). Returns false, changing nothing, if the slot holds fewer.
func remove_at(index: int, count: int) -> bool:
	if index < 0 or index >= SIZE or count <= 0 or (slots[index]["count"] as int) < count:
		return false
	var s: Dictionary = slots[index]
	s["count"] = (s["count"] as int) - count
	if (s["count"] as int) <= 0:
		s["id"] = &""
		s["count"] = 0
	changed.emit()
	return true

func remove(id: StringName, count: int) -> bool:
	if count <= 0 or count_of(id) < count:
		return false
	var left: int = count
	for i: int in range(SIZE - 1, -1, -1):
		var s: Dictionary = slots[i]
		if s["id"] != id:
			continue
		var take: int = mini(s["count"] as int, left)
		s["count"] = (s["count"] as int) - take
		left -= take
		if (s["count"] as int) <= 0:
			s["id"] = &""
			s["count"] = 0
		if left <= 0:
			break
	changed.emit()
	return true

## Moves half of a stack (rounded down, at least 1 when the stack has 2 or more) to the first empty slot. Returns false if impossible.
func split(index: int) -> bool:
	var s: Dictionary = slots[index]
	var n: int = s["count"] as int
	if n < 2:
		return false
	for t: Dictionary in slots:
		if t["id"] == &"":
			var half: int = n / 2
			t["id"] = s["id"]
			t["count"] = half
			s["count"] = n - half
			changed.emit()
			return true
	return false

## Swaps two slots, or merges them when they hold the same item (drag and drop, GDD 14.5).
func move(from_i: int, to_i: int) -> void:
	if from_i == to_i:
		return
	var a: Dictionary = slots[from_i]
	var b: Dictionary = slots[to_i]
	if a["id"] != &"" and a["id"] == b["id"]:
		var room: int = ItemDB.stack_of(a["id"]) - (b["count"] as int)
		var m: int = mini(room, a["count"] as int)
		b["count"] = (b["count"] as int) + m
		a["count"] = (a["count"] as int) - m
		if (a["count"] as int) <= 0:
			a["id"] = &""
			a["count"] = 0
	else:
		var tid: Variant = a["id"]
		var tc: Variant = a["count"]
		a["id"] = b["id"]
		a["count"] = b["count"]
		b["id"] = tid
		b["count"] = tc
	changed.emit()

## Removes a whole slot and returns its contents (drop, GDD 14.5).
func drop_slot(index: int) -> Dictionary:
	var s: Dictionary = slots[index]
	var out: Dictionary = {"id": s["id"], "count": s["count"]}
	s["id"] = &""
	s["count"] = 0
	changed.emit()
	return out

## Indices of slots whose item belongs to the tab (all non-empty slots for "all").
func indices_for_tab(tab: String) -> Array[int]:
	var out: Array[int] = []
	for i: int in SIZE:
		var id: StringName = slots[i]["id"]
		if id != &"" and (tab == "all" or ItemDB.category_of(id) == tab):
			out.append(i)
	return out
