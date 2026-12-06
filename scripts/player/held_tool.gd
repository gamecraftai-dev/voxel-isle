class_name HeldTool
extends Node3D
## Tool in the player's right hand (GDD 8.2 visuals). Swings while the player breaks a block.

const SCENE: String = "res://assets/models/tools/axe01.gltf"
const REST_DEG: float = -35.0
const SWING_DEG: float = -105.0
const SWING_HZ: float = 3.0

var swinging: bool = false
var _t: float = 0.0

## Creates the held tool on the player model's right hand. Returns null if the model is missing.
static func attach(model: Node3D) -> HeldTool:
	var ps: PackedScene = load(SCENE) as PackedScene
	if ps == null:
		push_warning("HeldTool.attach: missing %s" % SCENE)
		return null
	var h: HeldTool = HeldTool.new()
	h.position = Vector3(0.4, 0.72, -0.12)
	h.rotation_degrees.x = REST_DEG
	var mesh: Node3D = ps.instantiate() as Node3D
	mesh.scale = Vector3.ONE * 1.5
	h.add_child(mesh)
	model.add_child(h)
	return h

func _process(delta: float) -> void:
	if swinging:
		_t += delta * SWING_HZ * TAU
		rotation_degrees.x = lerpf(REST_DEG, SWING_DEG, 0.5 - 0.5 * cos(_t))
	else:
		_t = 0.0
		rotation_degrees.x = lerpf(rotation_degrees.x, REST_DEG, clampf(10.0 * delta, 0.0, 1.0))
