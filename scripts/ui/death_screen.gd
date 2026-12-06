class_name DeathScreen
extends Control
## Death overlay (GDD 4.5): cause of death, one ledger line, a survival tip and a Respawn button.

signal respawn_pressed

var _cause: Label
var _button: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0, 0, 0, 0.7)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(box)
	for key: String in ["DEATH_TITLE", "", "DEATH_LEDGER", "DEATH_TIP"]:
		var l: Label = Label.new()
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.text = tr(key) if key != "" else ""
		if key == "":
			_cause = l
		box.add_child(l)
	_button = Button.new()
	_button.text = tr("BTN_RESPAWN")
	_button.custom_minimum_size = Vector2(200, 56)
	_button.pressed.connect(func() -> void: respawn_pressed.emit())
	box.add_child(_button)

## Shows the screen for a cause key (starvation, thirst, cold, drowning, or anything else).
func show_death(cause: String) -> void:
	var key: String = "DEATH_CAUSE_" + cause
	_cause.text = tr(key) if tr(key) != key else tr("DEATH_CAUSE_unknown")
	visible = true

## Hides the screen.
func hide_death() -> void:
	visible = false
