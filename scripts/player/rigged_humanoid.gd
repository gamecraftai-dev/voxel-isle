class_name RiggedHumanoid
extends RefCounted
## Blocky humanoid on the Universal Animation Library skeleton (Quaternius, CC0). Box parts are glued to bones, so the
## library's animations drive them. The library's smooth mannequin mesh is hidden (GDD 4.1 wants a blocky character).

const GLB: String = "res://assets/animations/ual_standard.glb"
const SKIN: Color = Color(0.87, 0.68, 0.52)
const SHIRT: Color = Color(0.2, 0.45, 0.8)
const PANTS: Color = Color(0.25, 0.25, 0.3)
const FACE_Z: float = 0.175 ## front face of the head box in the head bone frame
const HAIR: Color = Color(0.17, 0.10, 0.06)
const VEST: Color = Color(0.45, 0.28, 0.14)
const SCARF: Color = Color(0.75, 0.2, 0.15)
const EYE: Color = Color(0.08, 0.06, 0.05)
const MOUTH: Color = Color(0.55, 0.22, 0.2)
const SHOE: Color = Color(0.32, 0.2, 0.1)
## bone, size (x, length along the bone, z), offset along the bone, colour
const PARTS: Array = [
	["DEF-hips", Vector3(0.36, 0.2, 0.22), 0.0, SHIRT], ["DEF-spine.001", Vector3(0.38, 0.17, 0.23), 0.07, SHIRT],
	["DEF-spine.002", Vector3(0.4, 0.17, 0.24), 0.07, SHIRT], ["DEF-spine.003", Vector3(0.44, 0.2, 0.25), 0.07, SHIRT],
	["DEF-head", Vector3(0.34, 0.36, 0.34), 0.11, SKIN],
	["DEF-head", Vector3(0.37, 0.1, 0.37), 0.3, HAIR], ["DEF-head", Vector3(0.37, 0.26, 0.09), Vector3(0, 0.17, -0.14), HAIR],
	["DEF-head", Vector3(0.09, 0.2, 0.3), Vector3(0.14, 0.2, 0.0), HAIR], ["DEF-head", Vector3(0.09, 0.2, 0.3), Vector3(-0.14, 0.2, 0.0), HAIR],
	["DEF-hips", Vector3(0.39, 0.06, 0.26), -0.02, SHOE],
	["DEF-spine.002", Vector3(0.43, 0.17, 0.27), 0.07, VEST],
	["DEF-shin.L", Vector3(0.17, 0.17, 0.18), 0.32, SHOE], ["DEF-shin.R", Vector3(0.17, 0.17, 0.18), 0.32, SHOE],
	["DEF-forearm.L", Vector3(0.14, 0.07, 0.14), 0.24, SCARF], ["DEF-forearm.R", Vector3(0.14, 0.07, 0.14), 0.24, SCARF],
	["DEF-head", Vector3(0.06, 0.06, 0.02), Vector3(0.08, 0.14, FACE_Z), EYE], ["DEF-head", Vector3(0.06, 0.06, 0.02), Vector3(-0.08, 0.14, FACE_Z), EYE],
	["DEF-head", Vector3(0.12, 0.035, 0.02), Vector3(0, 0.05, FACE_Z), MOUTH],
	["DEF-upper_arm.L", Vector3(0.15, 0.28, 0.15), 0.14, SHIRT], ["DEF-forearm.L", Vector3(0.13, 0.27, 0.13), 0.135, SKIN],
	["DEF-hand.L", Vector3(0.11, 0.14, 0.13), 0.07, SKIN],
	["DEF-upper_arm.R", Vector3(0.15, 0.28, 0.15), 0.14, SHIRT], ["DEF-forearm.R", Vector3(0.13, 0.27, 0.13), 0.135, SKIN],
	["DEF-hand.R", Vector3(0.11, 0.14, 0.13), 0.07, SKIN],
	["DEF-thigh.L", Vector3(0.17, 0.4, 0.18), 0.2, PANTS], ["DEF-shin.L", Vector3(0.15, 0.43, 0.16), 0.215, PANTS],
	["DEF-foot.L", Vector3(0.15, 0.17, 0.09), 0.08, SHOE],
	["DEF-thigh.R", Vector3(0.17, 0.4, 0.18), 0.2, PANTS], ["DEF-shin.R", Vector3(0.15, 0.43, 0.16), 0.215, PANTS],
	["DEF-foot.R", Vector3(0.15, 0.17, 0.09), 0.08, SHOE],
]

## Returns the "Model" node (origin at the feet, faces -Z) or null when the library is missing.
static func build() -> Node3D:
	var ps: PackedScene = load(GLB) as PackedScene
	if ps == null:
		push_warning("RiggedHumanoid.build: missing %s" % GLB)
		return null
	var model: Node3D = Node3D.new()
	model.name = "Model"
	var rig: Node3D = ps.instantiate() as Node3D
	rig.name = "Rig"
	rig.rotation.y = PI # the library faces +Z, the game's forward is -Z
	model.add_child(rig)
	var skel: Skeleton3D = rig.find_child("Skeleton3D", true, false) as Skeleton3D
	if skel == null:
		model.free()
		return null
	for mi: Node in rig.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).visible = false # runs before the box parts are added
	for p: Array in PARTS:
		_attach(skel, p[0] as String, p[1] as Vector3, p[2], p[3] as Color)
	var hand: BoneAttachment3D = BoneAttachment3D.new()
	hand.name = "HandR"
	hand.bone_name = "DEF-hand.R"
	skel.add_child(hand)
	return model

## Returns the model's AnimationPlayer, or null.
static func animation_player(model: Node3D) -> AnimationPlayer:
	return model.find_child("AnimationPlayer", true, false) as AnimationPlayer

static func _attach(skel: Skeleton3D, bone: String, size: Vector3, offset: Variant, color: Color) -> void:
	if skel.find_bone(bone) < 0:
		push_warning("RiggedHumanoid: bone %s not found" % bone)
		return
	var att: BoneAttachment3D = BoneAttachment3D.new()
	att.bone_name = bone
	skel.add_child(att)
	var m: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = size
	m.mesh = box
	m.position = offset as Vector3 if offset is Vector3 else Vector3(0, offset as float, 0)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	att.add_child(m)
