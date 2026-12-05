class_name TouchLayout
extends RefCounted
## Pure layout maths for the touch controls (GDD 7.1, 7.2). Positions are in viewport pixels.

const MARGIN: float = 40.0
const BUTTONS: Dictionary = {
	"attack": {"offset": Vector2(0, 0), "radius": 80.0},
	"jump": {"offset": Vector2(-10, -175), "radius": 58.0},
	"sprint": {"offset": Vector2(135, -120), "radius": 50.0},
	"interact": {"offset": Vector2(-170, -10), "radius": 58.0},
	"crouch": {"offset": Vector2(-150, 140), "radius": 50.0},
}
const JOYSTICK_RADIUS: float = 110.0

## Returns {name: {center: Vector2, radius: float}} for all circles, joystick included.
static func compute(view: Vector2, left_handed: bool, button_scale: float, joystick_scale: float) -> Dictionary:
	var out: Dictionary = {}
	var origin: Vector2 = Vector2(view.x - 330.0, view.y - 250.0)
	for button_name: String in BUTTONS:
		var spec: Dictionary = BUTTONS[button_name]
		var c: Vector2 = origin + (spec["offset"] as Vector2) * button_scale
		out[button_name] = {"center": _mirror(c, view, left_handed), "radius": (spec["radius"] as float) * button_scale}
	var jr: float = JOYSTICK_RADIUS * joystick_scale
	var jc: Vector2 = Vector2(MARGIN + jr + 20.0, view.y - MARGIN - jr - 30.0)
	out["joystick"] = {"center": _mirror(jc, view, left_handed), "radius": jr}
	return out

static func _mirror(p: Vector2, view: Vector2, left_handed: bool) -> Vector2:
	return Vector2(view.x - p.x, p.y) if left_handed else p

## True if the point is inside the circle.
static func hit(circle: Dictionary, p: Vector2) -> bool:
	return (circle["center"] as Vector2).distance_to(p) <= (circle["radius"] as float)

## True when the point is on the look half of the screen (opposite the joystick).
static func in_look_area(view: Vector2, left_handed: bool, p: Vector2) -> bool:
	return p.x < view.x * 0.5 if left_handed else p.x > view.x * 0.5

## True when a floating joystick may start at this point (joystick side, lower area).
static func in_joystick_zone(view: Vector2, left_handed: bool, p: Vector2) -> bool:
	var on_side: bool = p.x > view.x * 0.55 if left_handed else p.x < view.x * 0.45
	return on_side and p.y > view.y * 0.3
