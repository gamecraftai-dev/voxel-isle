class_name HeldTool
extends Node3D
## Tool in the player's right hand (GDD 8.2 visuals). Swings while the player breaks a block.

const SCENE: String = "res://assets/models/tools/axe01.gltf"
const REST_DEG: float = -35.0
const SWING_DEG: float = -105.0
const SWING_HZ: float = 3.0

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
		mesh.free()
		hand.add_child(h)
		h._build_boxy_axe()
		return h
	h.add_child(mesh)
	model.add_child(h)
	return h

## Box axe for the rig: long wooden handle, wrapped grip, steel head with a bright edge. Hand bone Y runs toward the fingers.
func _build_boxy_axe() -> void:
	var parts: Array = [
		[Vector3(0.036, 0.54, 0.036), Vector3(0, 0.29, 0.0), Color(0.42, 0.26, 0.12)],
		[Vector3(0.046, 0.15, 0.046), Vector3(0, 0.1, 0.0), Color(0.12, 0.1, 0.09)],
		[Vector3(0.05, 0.05, 0.05), Vector3(0, 0.02, 0.0), Color(0.3, 0.2, 0.1)],
		[Vector3(0.06, 0.1, 0.07), Vector3(0, 0.5, -0.05), Color(0.38, 0.4, 0.44)],
		[Vector3(0.04, 0.2, 0.17), Vector3(0, 0.5, 0.08), Color(0.52, 0.54, 0.58)],
		[Vector3(0.03, 0.26, 0.03), Vector3(0, 0.5, 0.175), Color(0.82, 0.84, 0.88)],
		[Vector3(0.042, 0.06, 0.05), Vector3(0, 0.6, 0.15), Color(0.52, 0.54, 0.58)],
	]
	for p: Array in parts:
		var m: MeshInstance3D = MeshInstance3D.new()
		var b: BoxMesh = BoxMesh.new()
		b.size = p[0] as Vector3
		m.mesh = b
		m.position = p[1] as Vector3
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = p[2] as Color
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)

func _process(delta: float) -> void:
	if _on_hand:
		return # on the rig the arm animation does the swing (the player plays Sword_Attack)
	if swinging:
		_t += delta * SWING_HZ * TAU
		rotation_degrees.x = lerpf(REST_DEG, SWING_DEG, 0.5 - 0.5 * cos(_t))
	else:
		_t = 0.0
		rotation_degrees.x = lerpf(rotation_degrees.x, REST_DEG, clampf(10.0 * delta, 0.0, 1.0))
