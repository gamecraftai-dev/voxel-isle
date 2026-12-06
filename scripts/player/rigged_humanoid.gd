class_name RiggedHumanoid
extends RefCounted
## Blocky humanoid on the Universal Animation Library skeleton (Quaternius, CC0). Box parts are glued to bones, so the
## library's animations drive them. The library's smooth mannequin mesh is hidden (GDD 4.1 wants a blocky character).

const GLB: String = "res://assets/animations/ual_standard.glb"
const WHITE: Color = Color(0.93, 0.93, 0.95)
const HAIR: Color = Color(0.62, 0.06, 0.1)
const DARK: Color = Color(0.16, 0.03, 0.05) ## ear tufts, sockets
const COAT: Color = Color(0.45, 0.04, 0.09)
const COAT_LIGHT: Color = Color(0.7, 0.1, 0.14)
const VEST: Color = Color(0.82, 0.16, 0.2)
const BLACK: Color = Color(0.04, 0.04, 0.05)
const GLOW: Color = Color(1.0, 0.08, 0.08) ## unshaded red eyes
const MONOCLE: Color = Color(0.9, 0.45, 0.5)
const TOOTH: Color = Color(0.96, 0.96, 0.9)
const NOSE: Color = Color(0.6, 0.62, 0.68)
const FACE_Z: float = 0.175 ## front face of the head box in the head bone frame
const CHEST_Z: float = 0.128 ## front of the chest box in the spine bone frame
## Owner-supplied reference look (docs/ASSETS.md): own box geometry only, no texture copied from the reference.
## bone, size (x, length along the bone, z), offset (along the bone, or a Vector3), colour, optional rotation in degrees
const PARTS: Array = [
	["DEF-hips", Vector3(0.36, 0.2, 0.22), 0.0, BLACK], ["DEF-spine.001", Vector3(0.38, 0.17, 0.23), 0.07, COAT],
	["DEF-spine.002", Vector3(0.4, 0.17, 0.24), 0.07, COAT], ["DEF-spine.003", Vector3(0.44, 0.2, 0.25), 0.07, COAT],
	["DEF-hips", Vector3(0.39, 0.06, 0.26), -0.02, BLACK],
	# Raised shoulders.
	["DEF-spine.003", Vector3(0.12, 0.13, 0.2), Vector3(0.26, 0.11, 0.0), COAT_LIGHT], ["DEF-spine.003", Vector3(0.12, 0.13, 0.2), Vector3(-0.26, 0.11, 0.0), COAT_LIGHT],
	# Vest, black shirt and collar, lapels, diamond buttons.
	["DEF-spine.003", Vector3(0.2, 0.2, 0.01), Vector3(0, 0.07, CHEST_Z + 0.002), BLACK], ["DEF-spine.002", Vector3(0.2, 0.2, 0.01), Vector3(0, 0.07, 0.125), VEST],
	["DEF-spine.001", Vector3(0.2, 0.17, 0.01), Vector3(0, 0.07, 0.118), VEST], ["DEF-spine.002", Vector3(0.012, 0.19, 0.012), Vector3(0.05, 0.07, 0.132), COAT_LIGHT],
	["DEF-spine.002", Vector3(0.012, 0.19, 0.012), Vector3(-0.05, 0.07, 0.132), COAT_LIGHT],
	# Necktie: black blade with a red knot at the collar (no cross anywhere on the outfit).
	["DEF-spine.003", Vector3(0.055, 0.22, 0.014), Vector3(0, 0.05, CHEST_Z + 0.012), BLACK], ["DEF-spine.003", Vector3(0.04, 0.05, 0.014), Vector3(0, -0.07, CHEST_Z + 0.012), BLACK, Vector3(0, 0, 45)],
	["DEF-spine.003", Vector3(0.075, 0.06, 0.03), Vector3(0, 0.17, CHEST_Z + 0.014), COAT_LIGHT],
	["DEF-spine.002", Vector3(0.03, 0.04, 0.012), Vector3(0, 0.12, 0.135), BLACK, Vector3(0, 0, 45)], ["DEF-spine.002", Vector3(0.03, 0.04, 0.012), Vector3(0, 0.05, 0.135), BLACK, Vector3(0, 0, 45)],
	["DEF-spine.001", Vector3(0.03, 0.04, 0.012), Vector3(0, 0.07, 0.126), BLACK, Vector3(0, 0, 45)],
	["DEF-spine.003", Vector3(0.035, 0.26, 0.012), Vector3(0.12, 0.04, CHEST_Z + 0.004), BLACK], ["DEF-spine.003", Vector3(0.035, 0.26, 0.012), Vector3(-0.12, 0.04, CHEST_Z + 0.004), BLACK],
	# Head: white face, swept red hair, dark ear tufts, glowing eyes, grin, monocle.
	["DEF-head", Vector3(0.37, 0.1, 0.37), 0.3, HAIR], ["DEF-head", Vector3(0.37, 0.26, 0.09), Vector3(0, 0.17, -0.14), HAIR],
	["DEF-head", Vector3(0.375, 0.12, 0.095), Vector3(0, 0.0, -0.1405), DARK], ["DEF-head", Vector3(0.09, 0.2, 0.3), Vector3(0.14, 0.2, 0.0), HAIR], ["DEF-head", Vector3(0.09, 0.2, 0.3), Vector3(-0.14, 0.2, 0.0), HAIR],
	["DEF-head", Vector3(0.3, 0.07, 0.1), Vector3(0.04, 0.265, 0.15), HAIR, Vector3(0, 0, -12)], ["DEF-head", Vector3(0.13, 0.1, 0.08), Vector3(-0.1, 0.24, 0.17), HAIR, Vector3(0, 0, 20)],
	["DEF-head", Vector3(0.1, 0.22, 0.09), Vector3(0.12, 0.47, -0.02), DARK, Vector3(0, 0, -16)], ["DEF-head", Vector3(0.1, 0.22, 0.09), Vector3(-0.12, 0.47, -0.02), DARK, Vector3(0, 0, 16)],
	["DEF-head", Vector3(0.06, 0.14, 0.06), Vector3(0.04, 0.45, 0.02), DARK, Vector3(0, 0, -6)], ["DEF-head", Vector3(0.06, 0.14, 0.06), Vector3(-0.04, 0.45, 0.02), DARK, Vector3(0, 0, 6)],
	["DEF-head", Vector3(0.07, 0.14, 0.05), Vector3(0.21, 0.28, 0.0), DARK, Vector3(0, 0, -60)], ["DEF-head", Vector3(0.07, 0.14, 0.05), Vector3(-0.21, 0.28, 0.0), DARK, Vector3(0, 0, 60)],
	["DEF-head", Vector3(0.05, 0.12, 0.05), Vector3(0.19, 0.08, 0.0), DARK, Vector3(0, 0, -30)], ["DEF-head", Vector3(0.05, 0.12, 0.05), Vector3(-0.19, 0.08, 0.0), DARK, Vector3(0, 0, 30)],
	["DEF-head", Vector3(0.1, 0.075, 0.01), Vector3(0.085, 0.14, FACE_Z), DARK], ["DEF-head", Vector3(0.1, 0.075, 0.01), Vector3(-0.085, 0.14, FACE_Z), DARK],
	["DEF-head", Vector3(0.07, 0.045, 0.01), Vector3(0.085, 0.14, FACE_Z + 0.004), GLOW], ["DEF-head", Vector3(0.07, 0.045, 0.01), Vector3(-0.085, 0.14, FACE_Z + 0.004), GLOW],
	["DEF-head", Vector3(0.012, 0.04, 0.01), Vector3(0.085, 0.14, FACE_Z + 0.008), BLACK], ["DEF-head", Vector3(0.012, 0.04, 0.01), Vector3(-0.085, 0.14, FACE_Z + 0.008), BLACK],
	["DEF-head", Vector3(0.11, 0.022, 0.01), Vector3(0.085, 0.19, FACE_Z), DARK, Vector3(0, 0, 14)], ["DEF-head", Vector3(0.11, 0.022, 0.01), Vector3(-0.085, 0.19, FACE_Z), DARK, Vector3(0, 0, -14)],
	["DEF-head", Vector3(0.03, 0.04, 0.012), Vector3(0, 0.1, 0.158), NOSE, Vector3(0, 0, 45)],
	["DEF-head", Vector3(0.2, 0.07, 0.01), Vector3(0, 0.04, 0.138), BLACK], ["DEF-head", Vector3(0.18, 0.02, 0.01), Vector3(0, 0.068, 0.143), TOOTH],
	["DEF-head", Vector3(0.13, 0.018, 0.01), Vector3(0, 0.014, 0.133), TOOTH], ["DEF-head", Vector3(0.03, 0.05, 0.01), Vector3(0.1, 0.075, 0.14), BLACK], ["DEF-head", Vector3(0.03, 0.05, 0.01), Vector3(-0.1, 0.075, 0.14), BLACK],
	["DEF-head", Vector3(0.115, 0.012, 0.012), Vector3(-0.085, 0.14, FACE_Z + 0.012), MONOCLE], ["DEF-head", Vector3(0.115, 0.012, 0.012), Vector3(-0.085, 0.095, FACE_Z + 0.012), MONOCLE],
	["DEF-head", Vector3(0.012, 0.05, 0.012), Vector3(-0.14, 0.12, FACE_Z + 0.012), MONOCLE], ["DEF-head", Vector3(0.012, 0.05, 0.012), Vector3(-0.03, 0.12, FACE_Z + 0.012), MONOCLE],
	# Arms: coat sleeves with light cuffs, black gloves.
	["DEF-upper_arm.L", Vector3(0.15, 0.28, 0.15), 0.14, COAT], ["DEF-forearm.L", Vector3(0.13, 0.27, 0.13), 0.135, COAT],
	["DEF-forearm.L", Vector3(0.16, 0.07, 0.16), 0.2, COAT_LIGHT], ["DEF-hand.L", Vector3(0.11, 0.14, 0.13), 0.07, BLACK],
	["DEF-upper_arm.R", Vector3(0.15, 0.28, 0.15), 0.14, COAT], ["DEF-forearm.R", Vector3(0.13, 0.27, 0.13), 0.135, COAT],
	["DEF-forearm.R", Vector3(0.16, 0.07, 0.16), 0.2, COAT_LIGHT], ["DEF-hand.R", Vector3(0.11, 0.14, 0.13), 0.07, BLACK],
	# Trousers, boots, long coat tails.
	["DEF-thigh.L", Vector3(0.17, 0.4, 0.18), 0.2, BLACK], ["DEF-shin.L", Vector3(0.15, 0.43, 0.16), 0.215, BLACK],
	["DEF-thigh.R", Vector3(0.17, 0.4, 0.18), 0.2, BLACK], ["DEF-shin.R", Vector3(0.15, 0.43, 0.16), 0.215, BLACK],
	["DEF-shin.L", Vector3(0.18, 0.2, 0.19), 0.32, BLACK], ["DEF-shin.R", Vector3(0.18, 0.2, 0.19), 0.32, BLACK],
	["DEF-foot.L", Vector3(0.16, 0.19, 0.09), 0.08, BLACK], ["DEF-foot.R", Vector3(0.16, 0.19, 0.09), 0.08, BLACK],
	["DEF-thigh.L", Vector3(0.19, 0.34, 0.05), Vector3(0, 0.17, 0.11), COAT], ["DEF-thigh.R", Vector3(0.19, 0.34, 0.05), Vector3(0, 0.17, 0.11), COAT],
	["DEF-thigh.L", Vector3(0.05, 0.34, 0.2), Vector3(0.11, 0.17, 0.0), COAT], ["DEF-thigh.R", Vector3(0.05, 0.34, 0.2), Vector3(-0.11, 0.17, 0.0), COAT],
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
		_attach(skel, p[0] as String, p[1] as Vector3, p[2], p[3] as Color, p[4] as Vector3 if p.size() > 4 else Vector3.ZERO)
	_add_face(skel)
	var hand: BoneAttachment3D = BoneAttachment3D.new()
	hand.name = "HandR"
	hand.bone_name = "DEF-hand.R"
	skel.add_child(hand)
	return model

## Returns the model's AnimationPlayer, or null.
static func animation_player(model: Node3D) -> AnimationPlayer:
	return model.find_child("AnimationPlayer", true, false) as AnimationPlayer

static func _attach(skel: Skeleton3D, bone: String, size: Vector3, offset: Variant, color: Color, rot: Vector3 = Vector3.ZERO) -> void:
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
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if color == GLOW else BaseMaterial3D.SHADING_MODE_PER_VERTEX
	m.rotation_degrees = rot
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	att.add_child(m)

## Tapered white face: a three-ring loft (wide brow, cheeks, pointed chin) in the head bone frame instead of a plain cube.
static func _add_face(skel: Skeleton3D) -> void:
	if skel.find_bone("DEF-head") < 0:
		return
	var rings: Array = [[0.29, 0.17, -0.17, 0.17], [0.14, 0.17, -0.17, 0.17], [-0.1, 0.05, -0.06, 0.09]] # y, half width, z back, z front
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r: int in 2:
		var a: Array = rings[r]
		var b: Array = rings[r + 1]
		for side: int in 4:
			var c: Array = _ring_pts(a)
			var d: Array = _ring_pts(b)
			var n: int = (side + 1) % 4
			_tri(st, c[side], d[side], d[n])
			_tri(st, c[side], d[n], c[n])
	var top: Array = _ring_pts(rings[0])
	var bot: Array = _ring_pts(rings[2])
	_tri(st, top[0], top[1], top[2])
	_tri(st, top[0], top[2], top[3])
	_tri(st, bot[0], bot[2], bot[1])
	_tri(st, bot[0], bot[3], bot[2])
	st.generate_normals()
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = WHITE
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var m: MeshInstance3D = MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var att: BoneAttachment3D = BoneAttachment3D.new()
	att.bone_name = "DEF-head"
	skel.add_child(att)
	att.add_child(m)

static func _ring_pts(r: Array) -> Array:
	var y: float = r[0]
	var w: float = r[1]
	return [Vector3(-w, y, r[2]), Vector3(w, y, r[2]), Vector3(w, y, r[3]), Vector3(-w, y, r[3])]

static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
