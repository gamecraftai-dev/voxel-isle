class_name WaterZone
extends Node3D
## A box of water. The node origin is the centre of the surface. No fluid simulation (GDD 5.9).

@export var size_xz: Vector2 = Vector2(16, 16)
@export var depth: float = 8.0
const SURFACE_DROP: float = 0.05

func _ready() -> void:
	add_to_group("water_zone")
	var mesh: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3(size_xz.x, depth, size_xz.y)
	mesh.mesh = box
	mesh.position = Vector3(0, -depth * 0.5 - SURFACE_DROP, 0) # keeps the water top below block tops at y=0 (no z-fighting)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.05, 0.42, 0.66, 0.62)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED # visible from below too (no see-through sea when diving)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material_override = mat
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)

## Returns true if the point is inside the water column.
func contains_xz(p: Vector3) -> bool:
	var local: Vector3 = to_local(p)
	return absf(local.x) <= size_xz.x * 0.5 and absf(local.z) <= size_xz.y * 0.5 and local.y >= -depth

## World height of the water surface.
func surface_y() -> float:
	return global_position.y

## Finds the water zone containing the point, or null.
static func find_at(tree: SceneTree, p: Vector3) -> WaterZone:
	for node: Node in tree.get_nodes_in_group("water_zone"):
		var zone: WaterZone = node as WaterZone
		if zone != null and zone.contains_xz(p) and p.y <= zone.surface_y() + 0.5:
			return zone
	return null
