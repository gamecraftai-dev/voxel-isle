class_name BlockInteraction
extends Node3D
## Aim, break and place (GDD 11, M4 plan). The crosshair is the screen centre. Hold ATTACK to break, press INTERACT to place.
## A translucent ghost box shows the cell where a block would be placed.

const REACH: float = 6.0
const COLLAPSE_DELAY: float = 0.5
const MAX_COLLAPSE: int = 400
## Seconds to break each block by hand (index = TerrainGen.Block).
const BREAK_SECONDS: Array[float] = [0.0, 0.6, 0.6, 2.0, 0.5, 0.5, 0.4, 0.7, 1.5, 0.3, 1.0, 2.0, 0.4, 1.0]

signal block_broken(block: int, cell: Vector3i)

var terrain: TerrainWorld
var input: InputState
var player: Node3D
var hotbar: Hotbar = Hotbar.new()
var target_cell: Vector3i = Vector3i.ZERO
var target_normal: Vector3i = Vector3i.ZERO
var has_target: bool = false
var break_progress: float = 0.0
var held: HeldTool
var _ghost: MeshInstance3D
var _clean: bool = false

func _ready() -> void:
	_ghost = MeshInstance3D.new()
	_ghost.mesh = _frame_mesh()
	_ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ghost.visible = false
	_ghost.top_level = true
	_clean = OS.get_environment("VI_CLEAN") == "1" # promo capture runs: no target frame
	add_child(_ghost)

## Thin white frame around the targeted block: 12 edge bars in one mesh (no filled cube hiding the player behind it).
static func _frame_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	var bar: BoxMesh = BoxMesh.new()
	var half: float = 0.51
	var w: float = 0.03
	for axis: int in 3:
		var size: Vector3 = Vector3(w, w, w)
		size[axis] = 1.02 + w
		bar.size = size
		for i: int in 4:
			var o: Vector3 = Vector3.ZERO
			o[(axis + 1) % 3] = half if i % 2 == 0 else -half
			o[(axis + 2) % 3] = half if i < 2 else -half
			st.append_from(bar, 0, Transform3D(Basis.IDENTITY, o))
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(1, 1, 1)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	st.set_material(mat)
	return st.commit()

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
	var broken: Vector3i = target_cell
	terrain.edit_block(broken.x, broken.y, broken.z, TerrainGen.Block.AIR)
	has_target = false
	break_progress = 0.0
	schedule_collapse(broken)
	block_broken.emit(b, broken)
	return true

## Finds placed blocks that lost their support next to a broken cell and removes them after 0.5 s (GDD 11.5).
func schedule_collapse(broken: Vector3i) -> void:
	var loose: Array[Vector3i] = find_floating(broken)
	if loose.is_empty():
		return
	get_tree().create_timer(COLLAPSE_DELAY).timeout.connect(_collapse.bind(broken))

func _collapse(broken: Vector3i) -> void:
	if not is_instance_valid(terrain):
		return
	# Support is checked again now, so a block placed during the delay can save the cluster.
	for c: Vector3i in find_floating(broken):
		terrain.edit_block(c.x, c.y, c.z, TerrainGen.Block.AIR)

## Placed blocks next to `broken` that touch no natural, unedited solid block, found by a bounded flood fill.
static func find_floating(broken: Vector3i) -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	var seen: Dictionary = {}
	for d: Vector3i in EditMesher.DIRS:
		var start: Vector3i = broken + d
		if seen.has(start) or not BlockEdits.is_edited(start.x, start.y, start.z):
			continue
		if BlockEdits.get_block(start.x, start.y, start.z) == TerrainGen.Block.AIR:
			continue
		var comp: Array[Vector3i] = [start]
		var queue: Array[Vector3i] = [start]
		seen[start] = true
		var grounded: bool = false
		while not queue.is_empty() and comp.size() <= MAX_COLLAPSE:
			var cur: Vector3i = queue.pop_back()
			for d2: Vector3i in EditMesher.DIRS:
				var n: Vector3i = cur + d2
				if BlockEdits.is_edited(n.x, n.y, n.z):
					if BlockEdits.get_block(n.x, n.y, n.z) != TerrainGen.Block.AIR and not seen.has(n):
						seen[n] = true
						comp.append(n)
						queue.append(n)
				elif TerrainGen.block_at(n.x, n.y, n.z) != TerrainGen.Block.AIR:
					grounded = true
		if not grounded and comp.size() <= MAX_COLLAPSE:
			result.append_array(comp)
	return result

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
	var r: float = Player.RADIUS
	return c.x + 1 > p.x - r and c.x < p.x + r and c.z + 1 > p.z - r and c.z < p.z + r and c.y + 1 > p.y and c.y < p.y + player.body_height()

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
	_ghost.visible = has_target and hotbar.selected_block() != 0 and not _clean
	if _ghost.visible:
		_ghost.global_position = Vector3(target_cell + target_normal) + Vector3(0.5, 0.5, 0.5)

func _process(delta: float) -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or terrain == null or input == null:
		return
	update_target(cam)
	if held != null:
		held.swinging = input.attack_held and has_target
		if player is Player:
			(player as Player).swinging = held.swinging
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
