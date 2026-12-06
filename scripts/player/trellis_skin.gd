class_name TrellisSkin
extends RefCounted
## Owner-chosen player body: a TRELLIS-generated mesh with baked vertex colours, decimated to about 11.5k triangles and skinned to the animation
## library skeleton (docs/DESIGN_DECISIONS.md). One surface, one draw call. Box parts in RiggedHumanoid are the fallback.

const MESH: String = "res://assets/models/player/trellis_player_mesh.res"
const SKIN: String = "res://assets/models/player/trellis_player_skin.res"

## Adds the skinned body under the skeleton. Returns false (and adds nothing) when an asset is missing.
static func attach(skel: Skeleton3D) -> bool:
	var mesh: Mesh = load(MESH) as Mesh
	var skin: Skin = load(SKIN) as Skin
	if mesh == null or skin == null:
		push_warning("TrellisSkin.attach: missing asset")
		return false
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.metallic = 0.0
	mat.roughness = 1.0
	mat.metallic_specular = 0.0
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "TrellisBody"
	mi.mesh = mesh
	mi.skin = skin
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	skel.add_child(mi)
	mi.skeleton = NodePath("..")
	return true
