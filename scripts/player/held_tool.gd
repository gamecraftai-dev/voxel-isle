class_name HeldTool
extends Node3D
## Tool in the player's right hand (GDD 8.2 visuals). Swings while the player breaks a block.

const SCENE: String = "res://assets/models/tools/axe01.gltf"
const REST_DEG: float = -35.0
const SWING_DEG: float = -105.0
const SWING_HZ: float = 3.0
## Rotation of the tool model in the hand bone's frame (hand bone Y runs along the arm toward the fingers).
const GRIP_DEG: Vector3 = Vector3(130.0, 180.0, 0.0)
## Scale of the axe on the rig, and the point on its handle (model units) that sits in the middle of the fist.
const RIG_SCALE: float = 1.4
const GRIP_POINT: Vector3 = Vector3(0.0, -0.01, 0.0)
## Distance from the hand bone origin to the middle of the fist box along the bone.
const FIST_OFFSET: float = 0.07

var swinging: bool = false
var _t: float = 0.0
var _on_hand: bool = false

## Creates the held tool on the player model's right hand. Returns null if the model is missing.
static func attach(model: Node3D) -> HeldTool:
	var ps: PackedScene = load(SCENE) as PackedScene
	if ps == null:
		push_warning("HeldTool.attach: missing %s" % SCENE)
		return null
	var h: HeldTool = HeldTool.new()
	var hand: Node3D = model.find_child("HandR", true, false) as Node3D
	var on_hand: bool = hand != null
	h.position = Vector3.ZERO if on_hand else Vector3(0.4, 0.72, -0.12)
	h._on_hand = on_hand
	h.rotation_degrees.x = 0.0 if on_hand else REST_DEG
	var mesh: Node3D = ps.instantiate() as Node3D
	mesh.scale = Vector3.ONE * 1.5
	if on_hand:
		mesh.basis = Basis.from_euler(Vector3(deg_to_rad(GRIP_DEG.x), 0.0, 0.0)) * Basis(Vector3.UP, deg_to_rad(GRIP_DEG.y)) # y = roll about the handle so the blade faces forward
		mesh.scale = Vector3.ONE * RIG_SCALE
		mesh.position = Vector3(0, FIST_OFFSET, 0) - mesh.transform.basis * (GRIP_POINT * RIG_SCALE) # handle runs through the fist
	h.add_child(mesh)
	(hand if on_hand else model).add_child(h)
	return h

func _process(delta: float) -> void:
	if _on_hand:
		return # on the rig the arm animation does the swing (the player plays Sword_Attack)
	if swinging:
		_t += delta * SWING_HZ * TAU
		rotation_degrees.x = lerpf(REST_DEG, SWING_DEG, 0.5 - 0.5 * cos(_t))
	else:
		_t = 0.0
		rotation_degrees.x = lerpf(rotation_degrees.x, REST_DEG, clampf(10.0 * delta, 0.0, 1.0))
