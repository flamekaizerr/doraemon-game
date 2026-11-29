## Self-contained walking module. Flight will be added later as a sibling
## controller, rather than changing this class's public movement contract.
class_name NeighborhoodPlayer
extends CharacterBody3D

@export_category("Movement")
@export var walk_speed := 3.5
@export var jog_speed := 5.8
@export var acceleration := 18.0
@export var deceleration := 22.0
@export var mouse_sensitivity := 0.0025

@export_category("Camera")
@export var minimum_zoom := 2.75
@export var maximum_zoom := 7.0
@export var zoom_step := 0.5

@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var visual_root: Node3D = $VisualRoot
@onready var _character_visual: ChibiCharacter = $CharacterVisual
# Kept untyped to avoid a circular parser dependency with the optional flight
# module. The child scene supplies the `physics_step(delta)` contract.
@onready var flight_controller = $FlightController

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _camera_pitch := deg_to_rad(-12.0)
var _was_moving := false


func _ready() -> void:
	camera_pivot.rotation.x = _camera_pitch
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	EventBus.player_spawned.emit(global_position)


func _unhandled_key_input(event: InputEvent) -> void:
	var key_event := event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return
	if key_event.keycode == KEY_Q:
		GameState.cycle_active_gadget()
	elif key_event.keycode == KEY_G:
		if GameState.active_gadget_id == "anywhere_door":
			var hud := get_parent().get_node_or_null("HUD") if get_parent() != null else null
			var any_door := get_parent().get_node_or_null("NeighborhoodBuilder/AnywhereDoor_nobita_house") if get_parent() != null else null
			if hud != null and any_door != null and hud.has_method("open_door_menu"):
				hud.call("open_door_menu", any_door, self)
				EventBus.toast_requested.emit("Portable Anywhere Door opened!")
		elif GameState.active_gadget_id == "time_cloth":
			var builder := get_parent().get_node_or_null("NeighborhoodBuilder") if get_parent() != null else null
			if builder != null and builder.has_method("cycle_time_of_day"):
				builder.call("cycle_time_of_day")
		elif GameState.active_gadget_id == "copy_robot":
			var builder := get_parent().get_node_or_null("NeighborhoodBuilder") if get_parent() != null else null
			if builder != null and builder.has_method("toggle_copy_robot"):
				builder.call("toggle_copy_robot", self)
		elif GameState.active_gadget_id == "perman_mask":
			toggle_perman_disguise()
		elif GameState.active_gadget_id == "ninja_shuriken":
			var target_node := InteractionManager.find_best_interactable(self, camera)
			if target_node == null or target_node.get("prop_kind") != "NinjaTrainingTarget" or not target_node.has_method("practice_shuriken_throw"):
				target_node = get_parent().get_node_or_null("NeighborhoodBuilder/HillNinjaTarget") if get_parent() != null else null
			if target_node != null and target_node.has_method("practice_shuriken_throw"):
				target_node.call("practice_shuriken_throw", self)
		else:
			var target := InteractionManager.find_best_interactable(self, camera) as Node3D
			if target != null:
				GameState.use_small_light_on(target)
	elif key_event.keycode == KEY_T:
		var builder := get_parent().get_node_or_null("NeighborhoodBuilder") if get_parent() != null else null
		if builder != null and builder.has_method("cycle_time_of_day"):
			builder.call("cycle_time_of_day")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed and not event.echo:
		_toggle_mouse_capture()
		return

	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return

	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		_camera_pitch = clamp(
			_camera_pitch - event.relative.y * mouse_sensitivity,
			deg_to_rad(-55.0),
			deg_to_rad(35.0)
		)
		camera_pivot.rotation.x = _camera_pitch
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			spring_arm.spring_length = clamp(spring_arm.spring_length - zoom_step, minimum_zoom, maximum_zoom)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			spring_arm.spring_length = clamp(spring_arm.spring_length + zoom_step, minimum_zoom, maximum_zoom)


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		InteractionManager.try_interact(self, camera)
	if flight_controller.physics_step(delta):
		_update_character_visual(delta)
		_update_interaction_prompt()
		return

	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var local_direction := Vector3(input_vector.x, 0.0, input_vector.y)
	var move_direction := (global_transform.basis * local_direction).normalized()
	var speed_mult := 1.45 if (_character_visual != null and _character_visual.perman_disguise_active) else 1.0
	var desired_speed := (jog_speed if Input.is_action_pressed("sprint") else walk_speed) * speed_mult

	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = -0.1

	if move_direction != Vector3.ZERO:
		velocity.x = move_toward(velocity.x, move_direction.x * desired_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, move_direction.z * desired_speed, acceleration * delta)
		# VisualRoot is a child of the camera-yawing player, so it must use the
		# local input direction rather than a second world-space rotation.
		var visual_yaw := atan2(-local_direction.x, -local_direction.z)
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, visual_yaw, min(12.0 * delta, 1.0))
	else:
		velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, deceleration * delta)

	var is_moving := Vector2(velocity.x, velocity.z).length() > 0.15
	if is_moving and not _was_moving:
		EventBus.player_started_moving.emit()
	elif not is_moving and _was_moving:
		EventBus.player_stopped_moving.emit()
	_was_moving = is_moving

	move_and_slide()
	_update_character_visual(delta)
	_update_interaction_prompt()


func _update_interaction_prompt() -> void:
	var parent_node := get_parent()
	if parent_node == null:
		return
	var hud := parent_node.get_node_or_null("HUD")
	if hud != null and hud.has_method("set_interaction_prompt"):
		hud.call("set_interaction_prompt", InteractionManager.get_current_prompt(self, camera))


func _update_character_visual(delta: float) -> void:
	if _character_visual == null:
		return
	var planar_vel := Vector3(velocity.x, 0.0, velocity.z)
	var planar_speed := planar_vel.length()
	if planar_speed > 0.15:
		var target_yaw := atan2(-planar_vel.x, -planar_vel.z)
		_character_visual.global_rotation.y = lerp_angle(_character_visual.global_rotation.y, target_yaw, minf(1.0, delta * 12.0))

	var is_flying := flight_controller != null and bool(flight_controller.get("is_flying"))
	var copter := flight_controller.get_node_or_null("BambooCopter") as Node3D if flight_controller != null else null
	if is_flying:
		_character_visual.set_motion_state(&"fly_move" if planar_speed > 0.5 else &"fly_idle", clampf(planar_speed / 9.0, 0.2, 1.0), delta)
		if copter != null:
			copter.global_transform = _character_visual.get_head_top_global_transform()
	elif planar_speed > 4.5:
		_character_visual.set_motion_state(&"jog", clampf(planar_speed / 5.8, 0.5, 1.0), delta)
	elif planar_speed > 0.15:
		_character_visual.set_motion_state(&"walk", clampf(planar_speed / 3.5, 0.35, 1.0), delta)
	else:
		_character_visual.set_motion_state(&"idle", 0.0, delta)
	if not is_flying and copter != null and not copter.visible:
		copter.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 1.86, 0.0))


func toggle_perman_disguise() -> bool:
	if _character_visual == null:
		return false
	var next_state := not _character_visual.perman_disguise_active
	_character_visual.set_perman_disguise(next_state)
	if next_state:
		EventBus.toast_requested.emit("Perman Mask & Cape equipped! Super speed active!")
	else:
		EventBus.toast_requested.emit("Perman Mask & Cape removed.")
	return next_state


func _toggle_mouse_capture() -> void:
	Input.mouse_mode = (
		Input.MOUSE_MODE_VISIBLE
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
		else Input.MOUSE_MODE_CAPTURED
	)
