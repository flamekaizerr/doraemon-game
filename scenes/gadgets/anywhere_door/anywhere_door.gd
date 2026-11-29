## Iconic pink Anywhere Door (どこでもドア) gadget with data-driven teleportation
## between neighbourhood landmarks and toon-shaded Godot geometry.
class_name AnywhereDoor
extends StaticBody3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")
const DOORS_PATH := "res://data/gadgets/anywhere_doors.json"

const FRAME_PINK := Color("e85d88")
const PANEL_PINK := Color("f582a7")
const MOULDING_PINK := Color("fba4c0")
const KNOB_GOLD := Color("f2c641")

@export var door_id := "nobita_house"
@export var door_title := "Nobita's House"

static var _doors_cache: Array = []

var _door_hinge_pivot: Node3D
var _open_angle_degrees := 0.0


func _ready() -> void:
	_build_door()
	set_door_open_angle(_open_angle_degrees)


func _build_door() -> void:
	_add_box_mesh(self, "ThresholdBase", Vector3(1.36, 0.08, 0.28), Vector3(0.0, 0.04, 0.0), FRAME_PINK)
	_add_box_mesh(self, "FrameLeft", Vector3(0.12, 2.06, 0.18), Vector3(-0.58, 1.13, 0.0), FRAME_PINK)
	_add_box_mesh(self, "FrameRight", Vector3(0.12, 2.06, 0.18), Vector3(0.58, 1.13, 0.0), FRAME_PINK)
	_add_box_mesh(self, "FrameTop", Vector3(1.36, 0.14, 0.22), Vector3(0.0, 2.25, 0.0), FRAME_PINK)

	_door_hinge_pivot = Node3D.new()
	_door_hinge_pivot.name = "DoorHingePivot"
	_door_hinge_pivot.position = Vector3(-0.50, 1.13, 0.0)
	add_child(_door_hinge_pivot)

	_add_box_mesh(_door_hinge_pivot, "DoorPanel", Vector3(1.00, 2.02, 0.08), Vector3(0.50, 0.0, 0.0), PANEL_PINK)
	_add_box_mesh(_door_hinge_pivot, "MouldingUpper", Vector3(0.76, 0.78, 0.13), Vector3(0.50, 0.48, 0.0), MOULDING_PINK)
	_add_box_mesh(_door_hinge_pivot, "MouldingLower", Vector3(0.76, 0.78, 0.13), Vector3(0.50, -0.48, 0.0), MOULDING_PINK)
	_add_knob_mesh(_door_hinge_pivot, "KnobFront", Vector3(0.86, -0.04, -0.095))
	_add_knob_mesh(_door_hinge_pivot, "KnobBack", Vector3(0.86, -0.04, 0.095))

	var collider := CollisionShape3D.new()
	collider.name = "CollisionShape3D"
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.36, 2.32, 0.28)
	collider.shape = shape
	collider.position = Vector3(0.0, 1.16, 0.0)
	add_child(collider)


func set_door_open_angle(degrees: float) -> void:
	_open_angle_degrees = degrees
	if _door_hinge_pivot != null:
		_door_hinge_pivot.rotation.y = deg_to_rad(degrees)


func get_interaction_prompt() -> String:
	return "Open Anywhere Door (%s) [E]" % door_title


func interact(actor: Node = null) -> void:
	set_door_open_angle(-55.0)
	var hud: Node = null
	if is_inside_tree() and get_tree().current_scene != null:
		hud = get_tree().current_scene.find_child("HUD", true, false)
	if hud != null and hud.has_method("open_door_menu") and actor is Node3D:
		hud.call("open_door_menu", self, actor as Node3D)
	elif actor is Node3D:
		teleport_actor(actor as Node3D)


func teleport_actor(actor: Node3D, destination_id: String = "") -> Dictionary:
	var doors := _get_doors()
	if doors.is_empty():
		return {}

	var target: Dictionary = {}
	if destination_id.is_empty():
		var current_idx := -1
		for i in range(doors.size()):
			var entry: Dictionary = doors[i]
			if str(entry.get("id", "")) == door_id:
				current_idx = i
				break
		var next_idx := (current_idx + 1) % doors.size() if current_idx >= 0 else 0
		target = doors[next_idx]
	else:
		for entry in doors:
			if str(entry.get("id", "")) == destination_id:
				target = entry
				break

	if target.is_empty():
		return {}

	set_door_open_angle(-55.0)

	var arrival_arr: Array = target.get("arrival_position", [0.0, 0.1, 0.0])
	actor.global_position = Vector3(float(arrival_arr[0]), float(arrival_arr[1]), float(arrival_arr[2]))
	actor.rotation.y = deg_to_rad(float(target.get("arrival_yaw_degrees", 0.0)))
	if actor is CharacterBody3D:
		(actor as CharacterBody3D).velocity = Vector3.ZERO

	var target_title := str(target.get("title", target.get("id", "Destination")))
	EventBus.toast_requested.emit("Anywhere Door → %s" % target_title)
	EventBus.dialogue_requested.emit("Anywhere Door", "Arrived at %s!" % target_title)
	return target


static func _get_doors() -> Array:
	if _doors_cache.is_empty() and FileAccess.file_exists(DOORS_PATH):
		var raw := FileAccess.get_file_as_string(DOORS_PATH)
		var parsed: Variant = JSON.parse_string(raw)
		if parsed is Dictionary and parsed.get("doors") is Array:
			_doors_cache = parsed["doors"]
	return _doors_cache


func _add_box_mesh(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.position = pos
	mi.material_override = STYLIZED_MATERIALS.create_toon_material(color)
	parent.add_child(mi)
	return mi


func _add_knob_mesh(parent: Node3D, node_name: String, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var sphere := SphereMesh.new()
	sphere.radius = 0.055
	sphere.height = 0.11
	sphere.radial_segments = 14
	sphere.rings = 10
	mi.mesh = sphere
	mi.position = pos
	mi.material_override = STYLIZED_MATERIALS.create_toon_material(KNOB_GOLD)
	parent.add_child(mi)
	return mi
