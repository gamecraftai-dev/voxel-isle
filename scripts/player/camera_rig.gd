class_name CameraRig
extends Node3D
## Third-person camera with collision pull-in, pinch zoom 2 to 14 blocks, optional first-person (GDD 7.8).

signal first_person_changed(enabled: bool)

const MIN_ZOOM: float = 2.0
const MAX_ZOOM: float = 14.0
const DEFAULT_ZOOM: float = 6.0
const PITCH_LIMIT: float = 80.0
const BASE_DEG_PER_PIXEL: float = 0.1

@export var target: Player
## Look sensitivity from 1 to 10 (GDD 14.10).
var sensitivity: float = 5.0
## Camera smoothing from 0 (none) to 1 (very smooth).
var smoothing: float = 0.0
var first_person: bool = false
var zoom_distance: float = DEFAULT_ZOOM

var _yaw: float = 0.0
var _pitch: float = -15.0
var _yaw_goal: float = 0.0
var _pitch_goal: float = -15.0
var _pivot: Node3D
var _arm: SpringArm3D
var camera: Camera3D

func _ready() -> void:
	_pivot = Node3D.new()
	add_child(_pivot)
	_arm = SpringArm3D.new()
	_arm.shape = SphereShape3D.new()
	(_arm.shape as SphereShape3D).radius = 0.2
	_arm.spring_length = zoom_distance
	_arm.margin = 0.1
	_pivot.add_child(_arm)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 70.0
	_arm.add_child(camera)
	if target != null:
		_arm.add_excluded_object(target.get_rid())
		global_position = target.eye_position()

## Current yaw in radians (used to orient movement).
func yaw_radians() -> float:
	return deg_to_rad(_yaw)

## Pitch in degrees.
func pitch_degrees() -> float:
	return _pitch

## Applies a look drag in pixels.
func apply_look(pixels: Vector2) -> void:
	var k: float = BASE_DEG_PER_PIXEL * (sensitivity / 5.0)
	_yaw_goal -= pixels.x * k
	_pitch_goal = clampf(_pitch_goal - pixels.y * k, -PITCH_LIMIT, PITCH_LIMIT)
	if smoothing <= 0.0:
		_yaw = _yaw_goal
		_pitch = _pitch_goal

## Changes the zoom distance in blocks, clamped to 2..14.
func zoom_by(amount: float) -> void:
	set_zoom(zoom_distance + amount)

## Sets the zoom distance, clamped to 2..14.
func set_zoom(distance: float) -> void:
	zoom_distance = clampf(distance, MIN_ZOOM, MAX_ZOOM)
	if not first_person:
		_arm.spring_length = zoom_distance

## Switches between third-person and first-person.
func set_first_person(enabled: bool) -> void:
	first_person = enabled
	_arm.spring_length = 0.0 if enabled else zoom_distance
	if target != null:
		target.set_model_visible(not enabled)
	first_person_changed.emit(enabled)

## Distance from the pivot to the camera right now (smaller when something blocks the view).
func current_distance() -> float:
	return camera.global_position.distance_to(_pivot.global_position)

func _process(delta: float) -> void:
	if target == null:
		return
	if target.input != null:
		var look: Vector2 = target.input.consume_look()
		if look != Vector2.ZERO:
			apply_look(look)
		var z: float = target.input.consume_zoom()
		if z != 0.0:
			zoom_by(z)
	if smoothing > 0.0:
		var t: float = clampf(delta * lerpf(40.0, 4.0, smoothing), 0.0, 1.0)
		_yaw = lerp_angle(deg_to_rad(_yaw), deg_to_rad(_yaw_goal), t)
		_yaw = rad_to_deg(_yaw)
		_pitch = lerpf(_pitch, _pitch_goal, t)
	sync_to_target()

## Moves the rig to the player and applies yaw and pitch.
func sync_to_target() -> void:
	global_position = target.eye_position()
	_pivot.rotation_degrees = Vector3(_pitch, _yaw, 0.0)
