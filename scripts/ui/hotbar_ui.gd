class_name HotbarUI
extends Control
## Eight hotbar slots along the bottom edge. Tapping a slot selects it. A bar at the crosshair shows break progress.

var hotbar: Hotbar
var interaction: BlockInteraction

## Connects the UI to its data.
func bind(h: Hotbar, i: BlockInteraction) -> void:
	hotbar = h
	interaction = i
	h.changed.connect(queue_redraw)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _sz() -> Vector2:
	return size if size.x > 0.0 else get_viewport_rect().size

func _slot_rect(i: int) -> Rect2:
	var s: float = clampf(_sz().y * 0.085, 40.0, 72.0)
	var total: float = s * Hotbar.SLOTS + 6.0 * (Hotbar.SLOTS - 1)
	return Rect2((_sz().x - total) * 0.5 + i * (s + 6.0), _sz().y - s - 10.0, s, s)

func _input(event: InputEvent) -> void:
	var t: InputEventScreenTouch = event as InputEventScreenTouch
	if t == null or not t.pressed or hotbar == null:
		return
	for i: int in Hotbar.SLOTS:
		if _slot_rect(i).has_point(t.position):
			hotbar.select(i)
			get_viewport().set_input_as_handled()
			return

func _process(_d: float) -> void:
	if interaction != null and interaction.break_progress > 0.0:
		queue_redraw()

func _draw() -> void:
	if hotbar == null:
		return
	for i: int in Hotbar.SLOTS:
		var r: Rect2 = _slot_rect(i)
		draw_rect(r, Color(0, 0, 0, 0.45))
		draw_rect(r, Color(1, 0.9, 0.3) if i == hotbar.selected else Color(1, 1, 1, 0.5), false, 3.0 if i == hotbar.selected else 1.5)
		var s: Dictionary = hotbar.slots[i]
		if (s["block"] as int) != 0:
			draw_rect(r.grow(-r.size.x * 0.22), TerrainGen.BLOCK_COLORS[s["block"] as int])
			draw_string(ThemeDB.fallback_font, r.position + Vector2(r.size.x - 22.0, r.size.y - 6.0), str(s["count"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
	var c: Vector2 = _sz() * 0.5
	draw_line(c + Vector2(-8, 0), c + Vector2(8, 0), Color(1, 1, 1, 0.8), 2.0)
	draw_line(c + Vector2(0, -8), c + Vector2(0, 8), Color(1, 1, 1, 0.8), 2.0)
	if interaction != null and interaction.break_progress > 0.0:
		draw_rect(Rect2(c + Vector2(-30, 18), Vector2(60.0 * clampf(interaction.break_progress, 0, 1), 6)), Color(1, 0.6, 0.2))
