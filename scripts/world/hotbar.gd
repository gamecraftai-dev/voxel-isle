class_name Hotbar
extends RefCounted
## Eight-slot block hotbar (GDD 11.3 blocks, M4 plan). Broken blocks stack here; placing takes one from the selected slot.

signal changed

const SLOTS: int = 8
const MAX_STACK: int = 64 ## GDD 8.9: materials and blocks stack to 64

## Per slot: {"block": int, "count": int}. block 0 means empty.
var slots: Array[Dictionary] = []
var selected: int = 0

func _init() -> void:
	for i: int in SLOTS:
		slots.append({"block": 0, "count": 0})

## Selects a slot (clamped to 0..7).
func select(index: int) -> void:
	selected = clampi(index, 0, SLOTS - 1)
	changed.emit()

## Adds one block to a matching stack or the first empty slot. Returns false when the bar is full.
func add(block: int) -> bool:
	for s: Dictionary in slots:
		if s["block"] == block and (s["count"] as int) < MAX_STACK:
			s["count"] = (s["count"] as int) + 1
			changed.emit()
			return true
	for s2: Dictionary in slots:
		if s2["block"] == 0:
			s2["block"] = block
			s2["count"] = 1
			changed.emit()
			return true
	return false

## Block id in the selected slot (0 when empty).
func selected_block() -> int:
	return slots[selected]["block"] as int

## Removes one block from the selected slot. Returns its id, or 0 when the slot is empty.
func take_selected() -> int:
	var s: Dictionary = slots[selected]
	var b: int = s["block"] as int
	if b == 0:
		return 0
	s["count"] = (s["count"] as int) - 1
	if (s["count"] as int) <= 0:
		s["block"] = 0
		s["count"] = 0
	changed.emit()
	return b

## Gives every slot a starting stack for tests and the first-play kit.
func fill_starter_kit() -> void:
	var kit: Array[int] = [TerrainGen.Block.PLANK, TerrainGen.Block.STONE_BRICK, TerrainGen.Block.GLASS, TerrainGen.Block.SANDSTONE]
	for i: int in kit.size():
		slots[i]["block"] = kit[i]
		slots[i]["count"] = 10
	changed.emit()
