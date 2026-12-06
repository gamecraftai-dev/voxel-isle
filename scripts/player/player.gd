class_name Player
extends CharacterBody3D
## Player controller (GDD 4.2, 4.3, 5.9, 17.3): walk, sprint, crouch, jump, swim, dive.
## Units are blocks and seconds. Stamina here only gates sprint and swim; Module 5 owns the full stat system.

signal landed(fall_distance: float)
signal crouch_changed(is_crouching: bool)
signal swim_mode_changed(mode: int)
signal stamina_changed(value: float)

enum Mode { GROUND, WADE, SWIM_SURFACE, SWIM_DIVE }

const WALK_SPEED: float = 2.0
const STEP_HEIGHT: float = 1.05
const SPRINT_MULT: float = 1.6
const CROUCH_MULT: float = 0.5
const SWIM_MULT: float = 0.5
const WADE_MULT: float = 0.5
const GRAVITY: float = 24.0
const TERMINAL_VELOCITY: float = 45.0
const JUMP_VELOCITY: float = 7.9
const STAND_HEIGHT: float = 1.8
const CROUCH_HEIGHT: float = 0.9
const RADIUS: float = 0.35
const ACCEL_GROUND: float = 30.0
const ACCEL_AIR: float = 8.0
const MAX_STAMINA: float = 100.0
const STAMINA_REGEN: float = 12.0
const STAMINA_REGEN_DELAY: float = 1.0
const SPRINT_DRAIN: float = 15.0
const SWIM_DRAIN: float = 3.0
const DEEP_WATER_DEPTH: float = 2.0
const SWIM_RISE_SPEED: float = 3.0
const SWIM_SINK_SPEED: float = 2.5
const SWIM_FLOAT_OFFSET: float = 1.5
const EXIT_HOP_TIME: float = 0.5

@export var camera_rig: CameraRig
var input: InputState
var stamina: float = MAX_STAMINA
var mode: Mode = Mode.GROUND
var is_crouching: bool = false
var is_sprinting: bool = false
var head_underwater: bool = false
var stamina_regen_blocked: bool = false ## set by the survival layer when Fear is 80 or more (GDD 9.4)

const COYOTE_TIME: float = 0.1 # seconds after leaving a ledge when a jump still works
var _coyote: float = 0.0
var _prev_jump: bool = false
var _stamina_delay: float = 0.0
var _was_on_floor: bool = true
var _fall_start_y: float = 0.0
var _exit_hop: float = 0.0
var _water: WaterZone
var _shape: CapsuleShape3D
var _collider: CollisionShape3D
var _model: Node3D
var _anim: AnimationPlayer
var _rigged: bool = false
var _dead: bool = false
## Movement multiplier from injuries, set by the survival controller (GDD 9.6).
var injury_speed_mult: float = 1.0
## True while the held tool is swinging; set by the block interaction (GDD 4.4 arm animation).
var swinging: bool = false
var _step_smooth: float = 0.0 ## visual offset that eases out the pop after an auto-step

func _ready() -> void:
	_shape = CapsuleShape3D.new()
	_shape.radius = RADIUS
	_shape.height = STAND_HEIGHT
	_collider = CollisionShape3D.new()
	_collider.shape = _shape
	_collider.position.y = STAND_HEIGHT * 0.5
	add_child(_collider)
	_model = RiggedHumanoid.build()
	if _model != null:
		_rigged = true
		_anim = RiggedHumanoid.animation_player(_model)
		_anim.playback_default_blend_time = 0.15 # GDD 4.4
	else:
		_model = HumanoidModel.build() # placeholder when the animation library is missing
	add_child(_model)
	floor_snap_length = 0.3
	floor_max_angle = deg_to_rad(50.0)
	if input == null:
		input = InputState.new()
		add_child(input)
	input.crouch_tapped.connect(toggle_crouch)
	_fall_start_y = global_position.y

## Replaces the input source (used by the scene and the tests).
func set_input(source: InputState) -> void:
	if input != null:
		if input.crouch_tapped.is_connected(toggle_crouch):
			input.crouch_tapped.disconnect(toggle_crouch)
		if input.get_parent() == self:
			input.queue_free()
	input = source
	input.crouch_tapped.connect(toggle_crouch)

## Shows or hides the player model (hidden in first-person).
func set_model_visible(v: bool) -> void:
	_model.visible = v

## Current body height (changes while crouching).
func body_height() -> float:
	return CROUCH_HEIGHT if is_crouching else STAND_HEIGHT

## World position of the eyes.
func eye_position() -> Vector3:
	return global_position + Vector3(0, body_height() - 0.15 + _step_smooth, 0)

func _physics_process(delta: float) -> void:
	_step_smooth = move_toward(_step_smooth, 0.0, 5.0 * delta)
	_model.position.y = _step_smooth
	_update_water()
	var jump_now: bool = input.is_jump_held()
	var jump_edge: bool = jump_now and not _prev_jump
	_prev_jump = jump_now
	var want_sprint: bool = input.is_sprint_held() and input.get_move().length() > 0.1
	is_sprinting = want_sprint and stamina > 0.0 and not is_crouching and mode != Mode.SWIM_SURFACE and mode != Mode.SWIM_DIVE
	_exit_hop = maxf(0.0, _exit_hop - delta)
	match mode:
		Mode.SWIM_SURFACE, Mode.SWIM_DIVE:
			_swim_move(delta, jump_now, jump_edge)
		_:
			_ground_move(delta, jump_edge)
	_update_stamina(delta)
	_update_model(delta)

## Finds the water zone and decides the movement mode from the water rules.
func _update_water() -> void:
	var feet: Vector3 = global_position
	_water = WaterZone.find_at(get_tree(), feet)
	var new_mode: Mode = Mode.GROUND
	head_underwater = false
	if _water != null and _exit_hop <= 0.0:
		var surface: float = _water.surface_y()
		var floor_y: float = _floor_height_below(surface)
		var column: float = surface - floor_y
		var submerged: float = surface - feet.y
		head_underwater = feet.y + body_height() - 0.2 < surface
		if column >= DEEP_WATER_DEPTH and submerged > 0.6:
			new_mode = Mode.SWIM_DIVE if feet.y + STAND_HEIGHT < surface - 0.05 else Mode.SWIM_SURFACE
		elif submerged > 0.1:
			new_mode = Mode.WADE
	if new_mode != mode:
		mode = new_mode
		var is_swim: bool = mode == Mode.SWIM_SURFACE or mode == Mode.SWIM_DIVE
		swim_mode_changed.emit(int(mode))
		if is_swim:
			_fall_start_y = feet.y

## Height of the solid floor under the player, found with a ray from the water surface down.
func _floor_height_below(from_y: float) -> float:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var from: Vector3 = Vector3(global_position.x, from_y + 0.01, global_position.z)
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 60.0)
	query.exclude = [get_rid()]
	var hit: Dictionary = space.intersect_ray(query)
	if hit.is_empty():
		return from_y - 60.0
	return (hit["position"] as Vector3).y

## Called when the crouch button is tapped. Refuses to stand under a ceiling.
func toggle_crouch() -> void:
	if mode == Mode.SWIM_SURFACE or mode == Mode.SWIM_DIVE:
		return
	if is_crouching:
		if _can_stand():
			_set_crouch(false)
	else:
		_set_crouch(true)

func _can_stand() -> bool:
	var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	var probe: CapsuleShape3D = CapsuleShape3D.new()
	probe.radius = RADIUS * 0.95
	probe.height = STAND_HEIGHT - 0.2
	query.shape = probe
	query.transform = Transform3D(Basis.IDENTITY, global_position + Vector3(0, STAND_HEIGHT * 0.5 + 0.1, 0))
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()

func _set_crouch(value: bool) -> void:
	is_crouching = value
	var h: float = CROUCH_HEIGHT if value else STAND_HEIGHT
	_shape.height = h
	_collider.position.y = h * 0.5
	crouch_changed.emit(value)

## Direction of movement in world space, relative to the camera yaw.
func _world_move_dir() -> Vector3:
	var m: Vector2 = input.get_move()
	var yaw: float = camera_rig.yaw_radians() if camera_rig != null else 0.0
	var dir: Vector3 = Vector3(m.x, 0.0, m.y)
	return dir.rotated(Vector3.UP, yaw)

func _speed_target() -> float:
	var s: float = WALK_SPEED
	if is_crouching:
		s *= CROUCH_MULT
	elif is_sprinting:
		s *= SPRINT_MULT
	if mode == Mode.WADE:
		s *= WADE_MULT
	return s * injury_speed_mult

func _ground_move(delta: float, jump_edge: bool) -> void:
	_coyote = COYOTE_TIME if is_on_floor() else maxf(_coyote - delta, 0.0)
	if not is_on_floor():
		velocity.y = maxf(velocity.y - GRAVITY * delta, -TERMINAL_VELOCITY)
	var dir: Vector3 = _world_move_dir()
	var target: Vector3 = dir * _speed_target()
	var accel: float = ACCEL_GROUND if is_on_floor() else ACCEL_AIR
	velocity.x = move_toward(velocity.x, target.x, accel * delta)
	velocity.z = move_toward(velocity.z, target.z, accel * delta)
	if jump_edge and (is_on_floor() or (_coyote > 0.0 and velocity.y <= 0.0)) and not is_crouching:
		velocity.y = JUMP_VELOCITY
		_coyote = 0.0
	if is_on_floor() and dir.length() < 0.05 and Vector2(velocity.x, velocity.z).length() < 0.3:
		velocity.x = 0.0 # no creeping on slopes while idle
		velocity.z = 0.0
	_auto_step(dir)
	move_and_slide()
	_track_landing()

## Climbs a one-block step in the move direction without a jump (touch friendly, GDD 4).
func _auto_step(dir: Vector3) -> void:
	if not is_on_floor() or dir.length() < 0.1 or is_crouching or velocity.y > 0.5:
		return # never step while jumping: the step and the jump would add up
	var ahead: Vector3 = dir.normalized() * 0.25
	if not test_move(global_transform, ahead):
		return
	var raised: Transform3D = global_transform.translated(Vector3(0, STEP_HEIGHT, 0))
	if test_move(global_transform, Vector3(0, STEP_HEIGHT, 0)) or test_move(raised, ahead):
		return
	global_position.y += STEP_HEIGHT
	_step_smooth = -STEP_HEIGHT

func _track_landing() -> void:
	var on_floor: bool = is_on_floor()
	if not on_floor and _was_on_floor:
		_fall_start_y = global_position.y
	elif on_floor and not _was_on_floor:
		landed.emit(maxf(0.0, _fall_start_y - global_position.y))
	if not on_floor:
		_fall_start_y = maxf(_fall_start_y, global_position.y)
	_was_on_floor = on_floor

func _swim_move(delta: float, jump_now: bool, jump_edge: bool) -> void:
	var surface: float = _water.surface_y()
	var dir: Vector3 = _world_move_dir()
	var target: Vector3 = dir * WALK_SPEED * SWIM_MULT
	velocity.x = move_toward(velocity.x, target.x, ACCEL_GROUND * delta)
	velocity.z = move_toward(velocity.z, target.z, ACCEL_GROUND * delta)
	var float_feet: float = surface - SWIM_FLOAT_OFFSET
	var vy: float
	if input.is_crouch_held():
		vy = -SWIM_SINK_SPEED
	elif jump_now:
		vy = SWIM_RISE_SPEED
	else:
		# Buoyancy: constant pull toward the floating height, capped at the rise speed.
		vy = clampf((float_feet - global_position.y) * 4.0, -SWIM_SINK_SPEED, SWIM_RISE_SPEED)
	if jump_edge and is_on_wall() and global_position.y > surface - 2.2:
		_exit_hop = EXIT_HOP_TIME
		velocity.y = JUMP_VELOCITY
		mode = Mode.GROUND
		swim_mode_changed.emit(int(mode))
		move_and_slide()
		return
	# Do not rise above the floating height unless the jump button is held.
	if not jump_now and global_position.y > float_feet and vy > 0.0:
		vy = 0.0
	velocity.y = vy
	move_and_slide()

func _update_stamina(delta: float) -> void:
	var drain: float = 0.0
	if is_sprinting:
		drain = SPRINT_DRAIN
	elif mode == Mode.SWIM_SURFACE or mode == Mode.SWIM_DIVE:
		drain = SWIM_DRAIN
	var before: float = stamina
	if drain > 0.0:
		stamina = maxf(0.0, stamina - drain * delta)
		_stamina_delay = STAMINA_REGEN_DELAY
	else:
		_stamina_delay = maxf(0.0, _stamina_delay - delta)
		if _stamina_delay <= 0.0 and not stamina_regen_blocked:
			stamina = minf(MAX_STAMINA, stamina + STAMINA_REGEN * delta)
	if not is_equal_approx(before, stamina):
		stamina_changed.emit(stamina)

func _update_model(delta: float) -> void:
	var flat: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	if flat.length() > 0.2:
		var target_yaw: float = atan2(-flat.x, -flat.z)
		_model.rotation.y = lerp_angle(_model.rotation.y, target_yaw, clampf(12.0 * delta, 0.0, 1.0))
	if _rigged:
		_play_state_animation(flat.length())
	else:
		_model.scale.y = body_height() / STAND_HEIGHT

## Plays the Death animation once and freezes the state machine (GDD 4.4).
func play_death() -> void:
	_dead = true
	if _anim != null and _anim.has_animation("Death01"):
		_anim.play("Death01")

## Clears the dead state after a respawn.
func revive() -> void:
	_dead = false

## Name of the animation for the current movement state (GDD 4.4).
func animation_for(flat_speed: float) -> String:
	if mode == Mode.SWIM_SURFACE or mode == Mode.SWIM_DIVE:
		return "Swim_Fwd" if flat_speed > 0.2 else "Swim_Idle"
	if not is_on_floor() and mode == Mode.GROUND and velocity.y != 0.0:
		return "Jump"
	if swinging and flat_speed < 0.2 and not is_crouching:
		return "Sword_Attack"
	if is_crouching:
		return "Crouch_Fwd" if flat_speed > 0.2 else "Crouch_Idle"
	if flat_speed > 0.2:
		return "Sprint" if is_sprinting else "Walk"
	return "Idle"

func _play_state_animation(flat_speed: float) -> void:
	if _dead or _anim == null:
		return
	var n: String = animation_for(flat_speed)
	if _anim.current_animation != n and _anim.has_animation(n):
		_anim.play(n)
		_anim.speed_scale = 1.0
