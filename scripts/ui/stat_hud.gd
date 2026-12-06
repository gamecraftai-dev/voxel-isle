class_name StatHud
extends Control
## Top-left survival bars (GDD 7.1): health, hunger, thirst, stamina, warmth, fear; oxygen only underwater.

const ROWS: Array = [
	["STAT_HEALTH", Color(0.85, 0.2, 0.2)], ["STAT_HUNGER", Color(0.85, 0.55, 0.2)],
	["STAT_THIRST", Color(0.25, 0.6, 0.9)], ["STAT_STAMINA", Color(0.9, 0.85, 0.25)],
	["STAT_WARMTH", Color(0.95, 0.5, 0.25)], ["STAT_FEAR", Color(0.6, 0.4, 0.8)],
	["STAT_OXYGEN", Color(0.5, 0.85, 0.95)],
]
var controller: SurvivalController
var player: Player

## Connects the HUD to the stat source.
func bind(c: SurvivalController, p: Player) -> void:
	controller = c
	player = p

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_d: float) -> void:
	queue_redraw()

## Returns the bar fill (0..1) for a stat key, or -1 when the row is hidden.
func fill_for(key: String) -> float:
	var s: SurvivalStats = controller.stats
	match key:
		"STAT_HEALTH": return s.health / SurvivalStats.MAX_HEALTH
		"STAT_HUNGER": return s.hunger / 100.0
		"STAT_THIRST": return s.thirst / 100.0
		"STAT_STAMINA": return player.stamina / Player.MAX_STAMINA
		"STAT_WARMTH": return s.warmth / 100.0
		"STAT_FEAR": return s.fear_value() / 100.0
		"STAT_OXYGEN": return s.oxygen / 100.0 if s.underwater else -1.0
	return -1.0

func _draw() -> void:
	if controller == null or player == null:
		return
	var h: float = clampf(get_viewport_rect().size.y * 0.028, 12.0, 20.0)
	var w: float = h * 9.0
	var y: float = 10.0
	var font: Font = ThemeDB.fallback_font
	for row: Array in ROWS:
		var f: float = fill_for(row[0] as String)
		if f < 0.0:
			continue
		draw_rect(Rect2(10, y, w, h), Color(0, 0, 0, 0.5))
		draw_rect(Rect2(10, y, w * clampf(f, 0.0, 1.0), h), row[1] as Color)
		draw_string(font, Vector2(14, y + h - 3.0), tr(row[0] as String), HORIZONTAL_ALIGNMENT_LEFT, w - 8.0, int(h * 0.8))
		y += h + 4.0
