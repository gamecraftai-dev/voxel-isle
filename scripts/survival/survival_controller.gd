class_name SurvivalController
extends Node
## Connects SurvivalStats to the Player each frame (GDD 4.2, 9.x). Warmth and Fear targets stay neutral until
## day/night, regions and creatures exist (later modules).

signal died(cause: String)

var stats: SurvivalStats = SurvivalStats.new()
var player: Player
var warmth_target: float = 100.0
var fear_target: float = 0.0

## Starts tracking the given player.
func bind(p: Player) -> void:
	player = p
	stats.died.connect(func(c: String) -> void: died.emit(c))

func _physics_process(delta: float) -> void:
	if player == null or not stats.alive:
		return
	stats.tick(delta, {
		"active": player.is_sprinting or player.mode == Player.Mode.SWIM_SURFACE or player.mode == Player.Mode.SWIM_DIVE,
		"underwater": player.head_underwater,
		"warmth_target": warmth_target,
		"fear_target": fear_target,
	})
	player.stamina_regen_blocked = stats.fear_blocks_stamina()
	player.injury_speed_mult = stats.move_multiplier()

## Resets all stats for a respawn.
func reset() -> void:
	var fresh: SurvivalStats = SurvivalStats.new()
	fresh.died.connect(func(c: String) -> void: died.emit(c))
	stats = fresh
	if is_instance_valid(player):
		player.stamina_regen_blocked = false
		player.injury_speed_mult = 1.0
