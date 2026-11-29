## Stylized Bamboo Copter visual using shared toon materials. Preserves the
## flight controller's `set_active` interface.
class_name BambooCopterVisual
extends Node3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")
const BAMBOO_COLOR := Color("f0c24b")
const AMBER_COLOR := Color("b87d24")

@export var rotation_speed := 24.0

@onready var rotor: Node3D = $Rotor


func _ready() -> void:
	_apply_toon_materials()


func set_active(active: bool) -> void:
	visible = active


func _process(delta: float) -> void:
	if visible:
		rotor.rotate_y(rotation_speed * delta)


func _apply_toon_materials() -> void:
	var bamboo_mat := STYLIZED_MATERIALS.create_toon_material(BAMBOO_COLOR)
	var amber_mat := STYLIZED_MATERIALS.create_toon_material(AMBER_COLOR)
	for path in ["Stem", "Rotor/BladeX", "Rotor/BladeZ"]:
		var mi := get_node_or_null(path) as MeshInstance3D
		if mi != null:
			mi.material_override = bamboo_mat
	for path in ["HeadCup", "Rotor/Hub"]:
		var mi := get_node_or_null(path) as MeshInstance3D
		if mi != null:
			mi.material_override = amber_mat
