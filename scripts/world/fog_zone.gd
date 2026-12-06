class_name FogZone
extends Node
## A 400 m wide patch of thick grey fog on the green island (owner VN 15:37). Fog thickens smoothly as the focus walks in.

const CENTER: Vector2 = Vector2(-4200.0, -1500.0)
const RADIUS: float = 200.0
const EDGE: float = 80.0 ## blend width in metres
const FOG_DENSITY: float = 0.03

var env: Environment
var fx: UnderwaterFx
var focus: Node3D
var _base_density: float = 0.0012
var _base_color: Color = Color(0.62, 0.80, 0.95)

func _ready() -> void:
	_base_density = env.fog_density
	_base_color = env.fog_light_color

## 0 outside, 1 deep inside the zone, for a world position.
static func amount(p: Vector3) -> float:
	var d: float = Vector2(p.x, p.z).distance_to(CENTER)
	return clampf((RADIUS + EDGE - d) / (EDGE * 2.0), 0.0, 1.0)

func _process(_delta: float) -> void:
	if focus == null or env == null:
		return
	var a: float = amount(focus.global_position)
	var d: float = lerpf(_base_density, FOG_DENSITY, a)
	var c: Color = _base_color.lerp(Color(0.74, 0.76, 0.78), a)
	if fx != null:
		fx.set_land_fog(d, c)
	else:
		env.fog_density = d
		env.fog_light_color = c
