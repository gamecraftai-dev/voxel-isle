class_name TouchControls
extends Control
## Multi-touch controls: joystick, look drag, pinch zoom, and the action cluster.
## Every finger gets one role at touch start (GDD 7.1 to 7.5). Works with real or injected touch events.

const DEADZONE: float = 0.12
const BUTTON_ORDER: PackedStringArray = ["attack", "jump", "sprint", "interact", "crouch"]

var input: InputState
var left_handed: bool = false
var floating_joystick: bool = false
var button_scale: float = 1.0
var joystick_scale: float = 1.0
var view_size: Vector2 = Vector2(1280, 720)
## Finger index to role. Roles: "joystick", "look", or "btn:<name>".
var _fingers: Dictionary = {}
var _look_positions: Dictionary = {}
var _layout: Dictionary = {}
var _joy_center: Vector2 = Vector2.ZERO
var _joy_thumb: Vector2 = Vector2.ZERO
var _pinch_last: float = 0.0
var _labels: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for n: String in BUTTON_ORDER:
		var l: Label = Label.new()
		l.text = "BTN_" + n.to_upper()
		l.add_theme_font_size_override("font_size", 16)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(l)
		_labels[n] = l
	resized.connect(_on_resized)
	_on_resized()

## Connects the controls to an input state.
func bind(state: InputState) -> void:
	input = state

## Applies layout settings and recomputes the circles.
func configure(left: bool, b_scale: float, j_scale: float, floating: bool) -> void:
	left_handed = left
	button_scale = b_scale
	joystick_scale = j_scale
	floating_joystick = floating
	relayout()

func _on_resized() -> void:
	view_size = size if size.x > 0.0 else get_viewport_rect().size
	relayout()

## Recomputes circle positions for the current view size and settings.
func relayout() -> void:
	_layout = TouchLayout.compute(view_size, left_handed, button_scale, joystick_scale)
	if not floating_joystick or not _fingers.values().has("joystick"):
		_joy_center = (_layout["joystick"]["center"] as Vector2)
		_joy_thumb = _joy_center
	for n: String in _labels:
		var c: Dictionary = _layout[n]
		var label: Label = _labels[n]
		var r: float = c["radius"]
		label.position = (c["center"] as Vector2) - Vector2(r, r)
		label.size = Vector2(r * 2.0, r * 2.0)
	queue_redraw()

## Returns the computed circle for a control name ("joystick" or a button name).
func circle(control_name: String) -> Dictionary:
	return _layout[control_name]

func _input(event: InputEvent) -> void:
	if input == null:
		return
	var t: InputEventScreenTouch = event as InputEventScreenTouch
	if t != null:
		if t.pressed:
			_touch_down(t.index, t.position)
		else:
			_touch_up(t.index)
		return
	var d: InputEventScreenDrag = event as InputEventScreenDrag
	if d != null:
		_touch_drag(d.index, d.position, d.relative)
		return
	var m: InputEventMagnifyGesture = event as InputEventMagnifyGesture
	if m != null:
		input.add_zoom((1.0 - m.factor) * 6.0)

func _notification(what: int) -> void:
	# Losing focus (call, notification shade, app switch) can swallow touch releases: let go of everything.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		release_all()

## Releases every finger, button and the joystick so no input stays stuck.
func release_all() -> void:
	_fingers.clear()
	_look_positions.clear()
	if input != null:
		input.touch_move = Vector2.ZERO
		input.sprint_held = false
		input.jump_held = false
		input.set_attack(false)
		input.set_crouch(false)
	_joy_thumb = _joy_center
	queue_redraw()

func _touch_down(index: int, pos: Vector2) -> void:
	for n: String in BUTTON_ORDER:
		if TouchLayout.hit(_layout[n], pos):
			_fingers[index] = "btn:" + n
			_button_set(n, true)
			return
	var jc: Dictionary = _layout["joystick"]
	var inside_fixed: bool = (jc["center"] as Vector2).distance_to(pos) <= (jc["radius"] as float) * 1.4
	if (not floating_joystick and inside_fixed) or (floating_joystick and TouchLayout.in_joystick_zone(view_size, left_handed, pos)):
		if not _fingers.values().has("joystick"):
			_fingers[index] = "joystick"
			_joy_center = pos if floating_joystick else (jc["center"] as Vector2)
			_joy_thumb = pos
			_update_joystick(pos)
			return
	if TouchLayout.in_look_area(view_size, left_handed, pos):
		_fingers[index] = "look"
		_look_positions[index] = pos
		_pinch_last = _pinch_distance()

func _touch_up(index: int) -> void:
	var role: String = _fingers.get(index, "")
	_fingers.erase(index)
	_look_positions.erase(index)
	if role == "joystick":
		input.touch_move = Vector2.ZERO
		_joy_thumb = _joy_center
		queue_redraw()
	elif role.begins_with("btn:"):
		_button_set(role.substr(4), false)
	_pinch_last = 0.0

func _touch_drag(index: int, pos: Vector2, relative: Vector2) -> void:
	var role: String = _fingers.get(index, "")
	if role == "joystick":
		_update_joystick(pos)
	elif role == "look":
		_look_positions[index] = pos
		if _look_positions.size() >= 2:
			var dist: float = _pinch_distance()
			if _pinch_last > 0.0:
				input.add_zoom((_pinch_last - dist) * 0.02)
			_pinch_last = dist
		else:
			input.add_look(relative)

func _pinch_distance() -> float:
	if _look_positions.size() < 2:
		return 0.0
	var pts: Array = _look_positions.values()
	return (pts[0] as Vector2).distance_to(pts[1] as Vector2)

func _update_joystick(pos: Vector2) -> void:
	var radius: float = _layout["joystick"]["radius"]
	var v: Vector2 = (pos - _joy_center) / radius
	if v.length() > 1.0:
		v = v.normalized()
	_joy_thumb = _joy_center + v * radius
	input.touch_move = Vector2.ZERO if v.length() < DEADZONE else v
	queue_redraw()

func _button_set(n: String, down: bool) -> void:
	match n:
		"attack":
			input.set_attack(down)
		"jump":
			input.jump_held = down
		"sprint":
			input.sprint_held = down
		"crouch":
			input.set_crouch(down)
		"interact":
			if down:
				input.fire_interact()
	queue_redraw()

func _draw() -> void:
	if _layout.is_empty():
		return
	var jr: float = _layout["joystick"]["radius"]
	draw_circle(_joy_center, jr, Color(1, 1, 1, 0.12))
	draw_arc(_joy_center, jr, 0.0, TAU, 48, Color(1, 1, 1, 0.5), 3.0)
	draw_circle(_joy_thumb, jr * 0.4, Color(1, 1, 1, 0.45))
	for n: String in BUTTON_ORDER:
		var c: Dictionary = _layout[n]
		var down: bool = _fingers.values().has("btn:" + n)
		draw_circle(c["center"], c["radius"], Color(1, 1, 1, 0.35 if down else 0.15))
		draw_arc(c["center"], c["radius"], 0.0, TAU, 40, Color(1, 1, 1, 0.6), 3.0)
