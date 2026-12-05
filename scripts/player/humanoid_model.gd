class_name HumanoidModel
extends RefCounted
## Builds the placeholder blocky humanoid from boxes. Original work, about 1.8 blocks tall (GDD 4.1).

## Returns a Node3D with head, torso, arms and legs. The origin is at the feet.
static func build() -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "Model"
	_part(root, Vector3(0.5, 0.5, 0.5), Vector3(0, 1.55, 0), Color(0.87, 0.68, 0.52))
	_part(root, Vector3(0.6, 0.7, 0.3), Vector3(0, 1.0, 0), Color(0.2, 0.45, 0.8))
	_part(root, Vector3(0.2, 0.7, 0.25), Vector3(-0.4, 1.0, 0), Color(0.87, 0.68, 0.52))
	_part(root, Vector3(0.2, 0.7, 0.25), Vector3(0.4, 1.0, 0), Color(0.87, 0.68, 0.52))
	_part(root, Vector3(0.28, 0.65, 0.3), Vector3(-0.15, 0.325, 0), Color(0.25, 0.25, 0.3))
	_part(root, Vector3(0.28, 0.65, 0.3), Vector3(0.15, 0.325, 0), Color(0.25, 0.25, 0.3))
	# A small nose block marks the front (-Z).
	_part(root, Vector3(0.1, 0.1, 0.1), Vector3(0, 1.52, -0.3), Color(0.8, 0.55, 0.4))
	return root

static func _part(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
	var m: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = size
	m.mesh = box
	m.position = pos
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	m.material_override = mat
	parent.add_child(m)
