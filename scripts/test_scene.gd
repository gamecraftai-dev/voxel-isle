extends Control
## Module 1 blank test scene. Shows engine, renderer, CPU architecture and the translation system.

@onready var _info: Label = $Margin/VBox/Info
@onready var _lang_button: Button = $Margin/VBox/LangButton

## Builds the info text and wires the language button.
func _ready() -> void:
	_lang_button.pressed.connect(_on_lang_pressed)
	_refresh()

## Rebuilds all visible text from the translation files.
func _refresh() -> void:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("%s: %s" % [tr("LABEL_ENGINE"), Engine.get_version_info().get("string", "?")])
	lines.append("%s: %s" % [tr("LABEL_RENDERER"), str(ProjectSettings.get_setting("rendering/renderer/rendering_method"))])
	lines.append("%s: %s" % [tr("LABEL_ARCH"), Engine.get_architecture_name()])
	lines.append("%s: %s" % [tr("LABEL_OS"), OS.get_name()])
	lines.append("%s: %dx%d" % [tr("LABEL_SCREEN"), DisplayServer.window_get_size().x, DisplayServer.window_get_size().y])
	lines.append("%s: %s" % [tr("LABEL_LANG"), TranslationServer.get_locale()])
	_info.text = "\n".join(lines)

## Toggles between English and Arabic and flips layout direction.
func _on_lang_pressed() -> void:
	var next: String = "ar" if TranslationServer.get_locale().begins_with("en") else "en"
	TranslationServer.set_locale(next)
	_refresh()
