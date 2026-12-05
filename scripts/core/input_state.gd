class_name InputState
extends Node
## Shared input values for the player. Touch controls and the keyboard fallback both write here.

signal crouch_tapped
signal attack_pressed
signal interact_pressed

## Joystick vector from touch. x is right, y is down (up on screen is forward).
var touch_move: Vector2 = Vector2.ZERO
## Accumulated look drag in pixels since the last consume.
var _look_accum: Vector2 = Vector2.ZERO
var jump_held: bool = false
var sprint_held: bool = false
var crouch_held: bool = false
var attack_held: bool = false
## Pending zoom change in blocks (positive zooms out). Consumed by the camera.
var _zoom_accum: float = 0.0

const KEY_ACTIONS: Dictionary = {
	"move_forward": [KEY_W, KEY_UP],
	"move_back": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"jump": [KEY_SPACE],
	"sprint": [KEY_SHIFT],
	"crouch": [KEY_C],
}

func _init() -> void:
	_register_actions()

## Creates keyboard actions in the InputMap once.
func _register_actions() -> void:
	for action: String in KEY_ACTIONS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: int in KEY_ACTIONS[action]:
			var ev: InputEventKey = InputEventKey.new()
			ev.physical_keycode = key as Key
			InputMap.action_add_event(action, ev)

## Returns the movement vector, touch first, keyboard as fallback.
func get_move() -> Vector2:
	if touch_move.length() > 0.001:
		return touch_move
	return Input.get_vector("move_left", "move_right", "move_forward", "move_back")

## True while jump is held by touch or keyboard.
func is_jump_held() -> bool:
	return jump_held or Input.is_action_pressed("jump")

## True while sprint is held by touch or keyboard.
func is_sprint_held() -> bool:
	return sprint_held or Input.is_action_pressed("sprint")

## True while crouch is held (used for diving).
func is_crouch_held() -> bool:
	return crouch_held or Input.is_action_pressed("crouch")

## Adds a look drag in pixels.
func add_look(delta: Vector2) -> void:
	_look_accum += delta

## Returns and clears the accumulated look drag.
func consume_look() -> Vector2:
	var out: Vector2 = _look_accum
	_look_accum = Vector2.ZERO
	return out

## Adds a zoom change in blocks.
func add_zoom(amount: float) -> void:
	_zoom_accum += amount

## Returns and clears the accumulated zoom change.
func consume_zoom() -> float:
	var out: float = _zoom_accum
	_zoom_accum = 0.0
	return out

## Sets the crouch button state and emits a tap on press.
func set_crouch(down: bool) -> void:
	if down and not crouch_held:
		crouch_tapped.emit()
	crouch_held = down

## Sets the attack button state and emits on press.
func set_attack(down: bool) -> void:
	if down and not attack_held:
		attack_pressed.emit()
	attack_held = down

## Fires the interact signal.
func fire_interact() -> void:
	interact_pressed.emit()

func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key != null and key.pressed and not key.echo and key.physical_keycode == KEY_C:
		crouch_tapped.emit()
