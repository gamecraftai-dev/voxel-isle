class_name AmbientAudio
extends Node
## Wind, forest ambience and footsteps (CC0 recordings, see ASSETS.md). Cheap: two looping players and one step player.

const STRIDE: float = 2.1 ## metres walked per footstep
const SAND_STEPS: Array[String] = ["sandl1", "sandr1", "sandl2", "sandr2", "sandl3", "sandr3"]
const STONE_STEPS: Array[String] = ["stonel1", "stoner1", "stonel2", "stoner2"]

var target: Player
var _wind: AudioStreamPlayer = AudioStreamPlayer.new()
var _forest: AudioStreamPlayer = AudioStreamPlayer.new()
var _step: AudioStreamPlayer = AudioStreamPlayer.new()
var _streams: Dictionary = {}
var _walked: float = 0.0
var _count: int = 0

func _ready() -> void:
	_setup_loop(_wind, "res://assets/audio/wind_loop.ogg")
	_setup_loop(_forest, "res://assets/audio/forest_loop.ogg")
	add_child(_step)
	for n: String in SAND_STEPS + STONE_STEPS:
		_streams[n] = load("res://assets/audio/step_%s.ogg" % n) as AudioStream

## Adds a looping player, silent until _process sets its level.
func _setup_loop(p: AudioStreamPlayer, path: String) -> void:
	p.stream = load(path) as AudioStream
	if p.stream is AudioStreamOggVorbis:
		(p.stream as AudioStreamOggVorbis).loop = true
	p.volume_db = -80.0
	add_child(p)
	p.play()

## Sets wind (louder with height) and forest (inland, low ground) levels; muted while diving.
func _process(delta: float) -> void:
	if target == null:
		return
	var p: Vector3 = target.global_position
	var diving: float = 0.0 if target.mode == Player.Mode.SWIM_DIVE else 1.0
	var wind: float = (0.12 + clampf(p.y / 120.0, 0.0, 1.0) * 0.55) * diving
	var land: float = clampf((float(TerrainGen.height_at(int(floor(p.x)), int(floor(p.z)))) - 2.0) / 6.0, 0.0, 1.0)
	var forest: float = land * (1.0 - clampf((p.y - 60.0) / 80.0, 0.0, 1.0)) * 0.5 * diving
	_wind.volume_db = lerpf(_wind.volume_db, linear_to_db(maxf(wind * 0.5, 0.0001)), 0.05)
	_forest.volume_db = lerpf(_forest.volume_db, linear_to_db(maxf(forest, 0.0001)), 0.05)
	_footsteps(delta, p)

## Plays a step each stride while walking on the ground; stone-like blocks use the stone set.
func _footsteps(delta: float, p: Vector3) -> void:
	var speed: float = Vector2(target.velocity.x, target.velocity.z).length()
	if target.mode != Player.Mode.GROUND or not target.is_on_floor() or speed < 0.8:
		_walked = STRIDE * 0.6 # first step comes soon after starting to walk
		return
	_walked += speed * delta
	if _walked < STRIDE:
		return
	_walked = 0.0
	var b: int = TerrainGen.block_at(int(floor(p.x)), int(floor(p.y - 0.1)), int(floor(p.z)))
	var hard: bool = b == TerrainGen.Block.STONE or b == TerrainGen.Block.GRAVEL or b == TerrainGen.Block.STONE_BRICK or b == TerrainGen.Block.SANDSTONE
	var set: Array[String] = STONE_STEPS if hard else SAND_STEPS
	_count += 1
	_step.stream = _streams[set[_count % set.size()]] as AudioStream
	_step.pitch_scale = randf_range(0.92, 1.08) * (0.85 if b == TerrainGen.Block.GRASS or b == TerrainGen.Block.DIRT else 1.0)
	_step.volume_db = -9.0 if not target.is_crouching else -16.0
	_step.play()
