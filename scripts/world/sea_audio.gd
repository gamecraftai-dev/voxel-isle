class_name SeaAudio
extends AudioStreamPlayer
## Looping sea ambience (CC0 recording, see ASSETS.md). Louder near sea level, quiet high on the island.

var target: Node3D

func _ready() -> void:
	stream = load("res://assets/audio/sea_loop.ogg") as AudioStream
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	volume_db = -80.0
	autoplay = false
	play()

## Sets the volume from the height above the sea; fades out between 10 and 60 blocks up.
func _process(_delta: float) -> void:
	if target == null:
		return
	var near: float = 1.0 - clampf((target.global_position.y - 10.0) / 50.0, 0.0, 1.0)
	volume_db = lerpf(volume_db, linear_to_db(maxf(near * 0.55, 0.0001)), 0.05)
