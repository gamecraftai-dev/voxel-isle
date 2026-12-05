extends Node3D
## Module 2 test arena: flat floor, steps, a wall, a ceiling tunnel and a pool. Replaced by real terrain in Module 3.

var player: Player
var rig: CameraRig
var controls: TouchControls
var input_state: InputState

func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_obstacles()
	_build_pool()
	_spawn_player()
	_build_ui()

## Adds a static box (a block-style obstacle) with a collider and a coloured mesh.
func add_box(center: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.position = center
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box_shape: BoxShape3D = BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	body.add_child(shape)
	var mesh: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	mesh.material_override = mat
	body.add_child(mesh)
	add_child(body)
	return body

func _build_environment() -> void:
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.78, 0.92)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.7, 0.72, 0.8)
	env.ambient_light_energy = 0.7
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	add_child(sun)

func _build_ground() -> void:
	var grass: Color = Color(0.3, 0.6, 0.3)
	# Floor tiles around the pool hole (pool x 6..22, z -8..8).
	add_box(Vector3(-13, -1, 0), Vector3(38, 2, 64), grass)
	add_box(Vector3(27, -1, 0), Vector3(10, 2, 64), grass)
	add_box(Vector3(14, -1, -20), Vector3(16, 2, 24), grass)
	add_box(Vector3(14, -1, 20), Vector3(16, 2, 24), grass)

func _build_obstacles() -> void:
	var stone: Color = Color(0.55, 0.55, 0.6)
	add_box(Vector3(-6, 0.5, -6), Vector3(4, 1, 4), stone)
	add_box(Vector3(-6, 1.0, -12), Vector3(4, 2, 4), stone)
	add_box(Vector3(-6, 1.5, -16), Vector3(4, 3, 4), stone)
	# Low tunnel: ceiling at 1.2 blocks, passable only while crouching.
	add_box(Vector3(-14, 1.7, 8), Vector3(6, 1, 6), stone)
	add_box(Vector3(-17.5, 0.6, 8), Vector3(1, 1.2, 6), stone)

func _build_pool() -> void:
	var sand: Color = Color(0.85, 0.8, 0.55)
	# Shore shelf (top at -1) and deep floor (top at -6).
	add_box(Vector3(7, -1.5, 0), Vector3(2, 1, 16), sand)
	add_box(Vector3(15, -6.5, 0), Vector3(14, 1, 16), sand)
	var water: WaterZone = WaterZone.new()
	water.size_xz = Vector2(16, 16)
	water.depth = 6.5
	water.position = Vector3(14, -0.3, 0)
	add_child(water)

func _spawn_player() -> void:
	input_state = InputState.new()
	add_child(input_state)
	player = Player.new()
	player.position = Vector3(0, 0.05, 0)
	add_child(player)
	player.set_input(input_state)
	rig = CameraRig.new()
	rig.target = player
	add_child(rig)
	player.camera_rig = rig

func _build_ui() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	add_child(layer)
	controls = TouchControls.new()
	layer.add_child(controls)
	controls.bind(input_state)
