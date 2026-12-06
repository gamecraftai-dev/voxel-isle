class_name UnderwaterFx
extends CanvasLayer
## Underwater look: blue-green tint and thick fog while the camera is below the water surface, so the sea is not see-through from inside.

var env: Environment
var _tint: ColorRect
var _mix: float = 0.0
var _fog_density: float = 0.0
var _fog_color: Color = Color.WHITE

func _ready() -> void:
	layer = 0
	_tint = ColorRect.new()
	_tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tint.color = Color(0.03, 0.30, 0.42, 0.0)
	add_child(_tint)
	if env != null:
		_fog_density = env.fog_density
		_fog_color = env.fog_light_color

## Eases the effect in or out depending on whether the camera is under the water.
func _process(delta: float) -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	var under: bool = false
	if cam != null:
		var zone: WaterZone = WaterZone.find_at(get_tree(), cam.global_position)
		under = zone != null and cam.global_position.y < zone.surface_y() - 0.02
	_mix = move_toward(_mix, 1.0 if under else 0.0, 6.0 * delta)
	_tint.color.a = 0.38 * _mix
	if env != null:
		env.fog_density = lerpf(_fog_density, 0.07, _mix)
		env.fog_light_color = _fog_color.lerp(Color(0.04, 0.28, 0.40), _mix)
