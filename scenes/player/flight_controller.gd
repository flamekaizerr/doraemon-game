## Phase 2 traversal module. It owns flight-specific movement and presentation
## while NeighborhoodPlayer keeps its walking contract unchanged.
class_name BambooCopterFlightController
extends Node3D

@export_category("Flight")
@export var flight_speed := 9.0
@export var vertical_speed := 7.0
@export var horizontal_acceleration := 10.0
@export var vertical_acceleration := 14.0
@export var height_limit := 50.0
@export var ceiling_push_strength := 4.0
@export var visual_bob_amplitude := 0.08
@export var visual_bob_frequency := 2.2

@export_category("Flight Camera")
@export var flight_camera_distance := 8.5
@export var flight_camera_fov := 75.0
@export var camera_transition_speed := 5.0

# These scene references intentionally use duck typing. Flight remains an
# optional child module instead of a compile-time dependency of walking.
@onready var player = get_parent()
@onready var copter = $BambooCopter

var is_flying := false
var _left_ground := false
var _landing_requested := false
var _bob_time := 0.0
var _walking_camera_distance := 5.0
var _walking_camera_fov := 68.0
var _walking_maximum_zoom := 7.0


## Called by the player each physics frame. Returns true while this module owns
## movement, allowing walking to remain a separate, stable controller.
func physics_step(delta: float) -> bool:
	if not is_flying:
		if Input.is_action_just_pressed("flight_toggle") or Input.is_action_just_pressed("flight_rise"):
			_start_flight()
		else:
			_restore_walking_presentation(delta)
			return false

	if Input.is_action_just_pressed("flight_toggle"):
		_request_landing()

	_update_flight_movement(delta)
	return true


func _start_flight() -> void:
	is_flying = true
	_left_ground = false
	_landing_requested = false
	_bob_time = 0.0
	_walking_camera_distance = player.spring_arm.spring_length
	_walking_camera_fov = player.camera.fov
	_walking_maximum_zoom = player.maximum_zoom
	player.maximum_zoom = max(player.maximum_zoom, flight_camera_distance)
	player.velocity = Vector3.ZERO
	copter.set_active(true)
	EventBus.flight_started.emit()
	EventBus.toast_requested.emit("Bamboo Copter on! Space rises • Ctrl descends • F lands")


func _request_landing() -> void:
	if not is_flying:
		return
	if _left_ground and not player.is_on_floor():
		_landing_requested = true
		EventBus.flight_landing_requested.emit()
		EventBus.toast_requested.emit("Descending to land…")
	else:
		_end_flight()


func _update_flight_movement(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var local_direction := Vector3(input_vector.x, 0.0, input_vector.y)
	var world_direction: Vector3 = player.global_transform.basis * local_direction
	world_direction.y = 0.0
	world_direction = world_direction.normalized()

	player.velocity.x = move_toward(
		player.velocity.x,
		world_direction.x * flight_speed,
		horizontal_acceleration * delta
	)
	player.velocity.z = move_toward(
		player.velocity.z,
		world_direction.z * flight_speed,
		horizontal_acceleration * delta
	)

	var vertical_input := Input.get_axis("flight_descend", "flight_rise")
	if _landing_requested:
		vertical_input = -1.0
	var desired_vertical_speed := vertical_input * vertical_speed
	if player.global_position.y > height_limit:
		var excess_height: float = player.global_position.y - height_limit
		desired_vertical_speed = min(
			desired_vertical_speed,
			-min(excess_height * ceiling_push_strength, vertical_speed * 0.6)
		)
	player.velocity.y = move_toward(
		player.velocity.y,
		desired_vertical_speed,
		vertical_acceleration * delta
	)

	if local_direction != Vector3.ZERO:
		var visual_yaw := atan2(-local_direction.x, -local_direction.z)
		player.visual_root.rotation.y = lerp_angle(
			player.visual_root.rotation.y,
			visual_yaw,
			min(8.0 * delta, 1.0)
		)

	_bob_time += delta * visual_bob_frequency
	player.visual_root.position.y = sin(_bob_time) * visual_bob_amplitude
	_update_flight_camera(delta)
	player.move_and_slide()

	if player.global_position.y > 0.35:
		_left_ground = true
	if _left_ground and player.is_on_floor() and player.velocity.y <= 0.1:
		_end_flight()


func _update_flight_camera(delta: float) -> void:
	player.spring_arm.spring_length = move_toward(
		player.spring_arm.spring_length,
		flight_camera_distance,
		camera_transition_speed * delta
	)
	player.camera.fov = move_toward(
		player.camera.fov,
		flight_camera_fov,
		camera_transition_speed * 9.0 * delta
	)


func _restore_walking_presentation(delta: float) -> void:
	player.visual_root.position.y = move_toward(player.visual_root.position.y, 0.0, delta)
	player.spring_arm.spring_length = move_toward(
		player.spring_arm.spring_length,
		_walking_camera_distance,
		camera_transition_speed * delta
	)
	player.camera.fov = move_toward(
		player.camera.fov,
		_walking_camera_fov,
		camera_transition_speed * 9.0 * delta
	)


func _end_flight() -> void:
	is_flying = false
	_landing_requested = false
	player.velocity.y = -0.1
	player.maximum_zoom = _walking_maximum_zoom
	copter.set_active(false)
	EventBus.flight_landed.emit()
	EventBus.toast_requested.emit("Bamboo Copter away.")
