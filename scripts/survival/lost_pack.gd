class_name LostPack
extends Node3D
## Lost Pack dropped on death (GDD 4.5): half of the carried items, kept for 30 minutes at the death spot.

signal collected
signal expired

const LIFETIME_SEC: float = 1800.0 ## 30 minutes. Real time until day and night exist (module 9); see DESIGN_DECISIONS.
const PICKUP_RANGE: float = 1.6

var items: Array[Dictionary] = []
var player: Node3D
var hotbar: Hotbar
var inventory: Inventory ## optional: item stacks go back here
var age: float = 0.0

## Removes half of every stack (rounded up, so a single item is dropped) and returns the removed items.
static func take_half(bar: Hotbar, inv: Inventory = null) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if inv != null:
		for s0: Dictionary in inv.slots:
			var n0: int = s0["count"] as int
			if n0 <= 0:
				continue
			var drop0: int = (n0 + 1) / 2
			out.append({"id": s0["id"], "count": drop0})
			s0["count"] = n0 - drop0
			if (s0["count"] as int) <= 0:
				s0["id"] = &""
				s0["count"] = 0
		inv.changed.emit()
	for s: Dictionary in bar.slots:
		var n: int = s["count"] as int
		if n <= 0 or (s["block"] as int) == 0:
			continue
		var drop: int = (n + 1) / 2
		out.append({"block": s["block"], "count": drop})
		s["count"] = n - drop
		if (s["count"] as int) <= 0:
			s["block"] = 0
			s["count"] = 0
	bar.changed.emit()
	return out

## Creates a pack at a position holding the given items; it follows the player's pickup reach.
static func spawn(parent: Node, pos: Vector3, dropped: Array[Dictionary], p: Node3D, bar: Hotbar) -> LostPack:
	var pack: LostPack = LostPack.new()
	pack.items = dropped
	pack.player = p
	pack.hotbar = bar
	var mi: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3(0.5, 0.4, 0.35)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 0.38, 0.2)
	box.material = mat
	mi.mesh = box
	mi.position.y = 0.2
	pack.add_child(mi)
	parent.add_child(pack)
	pack.global_position = pos
	return pack

func _physics_process(delta: float) -> void:
	age += delta
	if age >= LIFETIME_SEC:
		expired.emit()
		queue_free()
		return
	if not is_instance_valid(player) or hotbar == null:
		return
	if player.is_physics_processing() and player.global_position.distance_to(global_position) <= PICKUP_RANGE:
		_collect()

func _collect() -> void:
	var left: Array[Dictionary] = []
	for it: Dictionary in items:
		var n: int = it["count"] as int
		if it.has("id"):
			n = inventory.add(it["id"] as StringName, n) if inventory != null else n
		else:
			while n > 0 and hotbar.add(it["block"] as int):
				n -= 1
		if n > 0:
			var rest: Dictionary = it.duplicate()
			rest["count"] = n
			left.append(rest)
	items = left
	if items.is_empty():
		collected.emit()
		queue_free()
