class_name BlobShadow
extends MeshInstance3D
## Soft dark disc on the ground under the target, one transparent quad. Stands in for real shadows on lower quality tiers
## (GDD 16.2 keeps directional shadows for High and Ultra). Hidden while the sun shadow is on.

const RAY_UP: float = 0.8
const RAY_DOWN: float = 12.0

var target: Node3D
var radius: float = 0.7

func _ready() -> void:
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2.ONE * radius * 2.0
	quad.orientation = PlaneMesh.FACE_Y
	mesh = quad
	var grad: Gradient = Gradient.new()
	grad.colors = PackedColorArray([Color(0, 0, 0, 0.7), Color(0, 0, 0, 0.0)])
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.render_priority = 1
	material_override = mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true

func _physics_process(_delta: float) -> void:
	if target == null or not target.is_inside_tree():
		visible = false
		return
	var from: Vector3 = target.global_position + Vector3(0, RAY_UP, 0)
	var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, from + Vector3(0, -RAY_DOWN, 0))
	var hit: Dictionary = target.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		visible = false
		return
	var gap: float = from.y - (hit["position"] as Vector3).y
	visible = true
	scale = Vector3.ONE * clampf(1.0 - (gap - RAY_UP) * 0.08, 0.4, 1.0)
	global_position = (hit["position"] as Vector3) + Vector3(0, 0.02, 0)
