class_name QaLog
extends Node
## QA-build diagnostics: one line every 5 s with position, mode, animation, input state and performance.
## Only added when the build has the "qa" feature tag (set in the QA export only). Prints reach logcat.

var player: Player
var survival: SurvivalController
var input: InputState
var _t: float = 0.0

func _process(delta: float) -> void:
	_t += delta
	if _t < 5.0 or player == null:
		return
	_t = 0.0
	var anim: String = ""
	var playing: bool = false
	var ap: AnimationPlayer = RiggedHumanoid.animation_player(player.get_node("Model") as Node3D)
	if ap != null:
		anim = ap.current_animation
		playing = ap.is_playing()
	var st: SurvivalStats = survival.stats if survival != null else null
	print("VI_DBG t=%.0f pos=(%.1f,%.1f,%.1f) mode=%d floor=%s vel=(%.1f,%.1f,%.1f) phys=%s anim=%s playing=%s move=%s sprint=%s jump=%s atk=%s crouch=%s fps=%.0f draws=%d mem=%.0fMB o2=%s hp=%s" % [
		Time.get_ticks_msec() / 1000.0, player.global_position.x, player.global_position.y, player.global_position.z,
		int(player.mode), player.is_on_floor(), player.velocity.x, player.velocity.y, player.velocity.z,
		player.is_physics_processing(), anim, playing, input.touch_move if input != null else "-",
		input.sprint_held if input != null else "-", input.jump_held if input != null else "-",
		input.attack_held if input != null else "-", input.crouch_held if input != null else "-",
		Engine.get_frames_per_second(), int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)),
		_rss_mb(), "%.0f" % st.oxygen if st != null else "-", "%.0f" % st.health if st != null else "-"])

## Resident memory of the process in MB, read from /proc (works on Android and Linux); falls back to the engine heap (OS.get_static_memory_usage) when /proc is unreadable.
func _rss_mb() -> float:
	var f: FileAccess = FileAccess.open("/proc/self/status", FileAccess.READ)
	if f == null:
		return float(OS.get_static_memory_usage()) / 1048576.0 # engine heap only, labelled by the caller
	while not f.eof_reached():
		var line: String = f.get_line()
		if line.begins_with("VmRSS:"):
			return float(line.substr(6).strip_edges().split(" ")[0]) / 1024.0
	return float(OS.get_static_memory_usage()) / 1048576.0
