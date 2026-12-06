class_name BlockInteraction
extends Node3D
## Aim, break and place (GDD 11, M4 plan). The crosshair is the screen centre. Hold ATTACK to break, press INTERACT to place.
## A translucent ghost box shows the cell where a block would be placed.

const REACH: float = 6.0
## Seconds to break each block by hand (index = TerrainGen.Block).
const BREAK_SECONDS: Array[float] = [0.0, 0.6, 0.6, 2.0, 0.5, 0.5, 0.4, 0.7, 1.5, 0.3, 1.0, 2.0, 0.4, 1.0]

var terrain: TerrainWorld
var input: InputState
var player: Node3D
var hotbar: Hotbar = Hotbar.new()
var target_cell: Vector3i = Vector3i.ZERO
var target_normal: Vector3i = Vector3i.ZERO
var has_target: bool = false
var break_progress: float = 0.0
var _ghost: MeshInstance3D

func _ready() -> void:
	_ghost = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3.ONE * 1.02
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(1, 1, 1, 0.35)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	box.material = mat
	_ghost.mesh = box
	_ghost.visible = false
	_ghost.top_level = true
	add_child(_ghost)

## Voxel ray walk (Amanatides and Woo). Returns {hit, cell, normal} for the first solid block within reach.
static func cast(origin: Vector3, dir: Vector3, reach: float) -> Dictionary:
	var d: Vector3 = dir.normalized()
	var cell: Vector3i = Vector3i(floori(origin.x), floori(origin.y), floori(origin.z))
	var step: Vector3i = Vector3i(signi(int(sign(d.x))), signi(int(sign(d.y))), signi(int(sign(d.z))))
	var t_max: Vector3 = Vector3(INF, INF, INF)
	var t_delta: Vector3 = Vector3(INF, INF, INF)
	for a: int in 3:
		if d[a] != 0.0:
			var next_edge: float = float(cell[a] + (1 if step[a] > 0 else 0))
			t_max[a] = (next_edge - origin[a]) / d[a]
			t_delta[a] = absf(1.0 / d[a])
	var normal: Vector3i = Vector3i.ZERO
	var t: float = 0.0
	while t <= reach:
		if BlockEdits.get_block(cell.x, cell.y, cell.z) != TerrainGen.Block.AIR:
			return {"hit": true, "cell": cell, "normal": normal}
		var axis: int = 0
		if t_max.y < t_max[axis]:
			axis = 1
		if t_max.z < t_max[axis]:
			axis = 2
		t = t_max[axis]
		cell[axis] += step[axis]
		t_max[axis] += t_delta[axis]
		normal = Vector3i.ZERO
		normal[axis] = -step[axis]
	return {"hit": false}

## Seconds needed to break a block type by hand.
static func break_time(block: int) -> float:
	if block < 0 or block >= BREAK_SECONDS.size():
		return 1.0
	return BREAK_SECONDS[block]

## Breaks the targeted block at once and stores it in the hotbar. Returns false when nothing is targeted or the bar is full.
func break_target() -> bool:
	if not has_target:
		return false
	var b: int = BlockEdits.get_block(target_cell.x, target_cell.y, target_cell.z)
	if not hotbar.add(b):
		return false
	terrain.edit_block(target_cell.x, target_cell.y, target_cell.z, TerrainGen.Block.AIR)
	has_target = false
	break_progress = 0.0
	return true

## Places the selected hotbar block in the cell in front of the targeted face. Returns false when it cannot.
func place_selected() -> bool:
	if not has_target or hotbar.selected_block() == 0:
		return false
	var c: Vector3i = target_cell + target_normal
	if BlockEdits.get_block(c.x, c.y, c.z) != TerrainGen.Block.AIR or _inside_player(c):
		return false
	terrain.edit_block(c.x, c.y, c.z, hotbar.take_selected())
	return true

func _inside_player(c: Vector3i) -> bool:
	if player == null:
		return false
	var p: Vector3 = player.global_position
	return c.x == floori(p.x) and c.z == floori(p.z) and (c.y == floori(p.y) or c.y == floori(p.y + 1.0))

## Refreshes the target from the camera and moves the ghost box.
func update_target(cam: Camera3D) -> void:
	var fwd: Vector3 = -cam.global_transform.basis.z
	var origin: Vector3 = cam.global_position
	if player != null:
		# Third person: start the ray where the view line passes the player's head, so the crosshair picks what is ahead of the player.
		origin += fwd * maxf((player.global_position + Vector3(0, 1.5, 0) - origin).dot(fwd), 0.0)
	var r: Dictionary = cast(origin, fwd, REACH)
	var hit: bool = r["hit"]
	if hit and (not has_target or r["cell"] != target_cell):
		break_progress = 0.0
	has_target = hit
	if hit:
		target_cell = r["cell"]
		target_normal = r["normal"]
	_ghost.visible = has_target and hotbar.selected_block() != 0
	if _ghost.visible:
		_ghost.global_position = Vector3(target_cell + target_normal) + Vector3(0.5, 0.5, 0.5)

func _process(delta: float) -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or terrain == null or input == null:
		return
	update_target(cam)
	if input.attack_held and has_target:
		var b: int = BlockEdits.get_block(target_cell.x, target_cell.y, target_cell.z)
		break_progress += delta / maxf(break_time(b), 0.05)
		if break_progress >= 1.0:
			break_target()
	else:
		break_progress = 0.0

## INTERACT places a block.
func on_interact() -> void:
	place_selected()
