## Reusable low-poly street dressing. Each instance is collision-ready and can
## be replaced later by a hand-modelled asset without changing world placement.
class_name StreetProp
extends StaticBody3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")

@export_enum("UtilityPole", "StreetLamp", "Bench", "VendingMachine", "Mailbox", "Bicycle", "StreetBin", "PottedPlant", "StreetSign") var prop_type := "UtilityPole"


func _ready() -> void:
	match prop_type:
		"UtilityPole":
			_build_utility_pole()
		"StreetLamp":
			_build_street_lamp()
		"Bench":
			_build_bench()
		"VendingMachine":
			_build_vending_machine()
		"Mailbox":
			_build_mailbox()
		"Bicycle":
			_build_bicycle()
		"StreetBin":
			_build_bin()
		"PottedPlant":
			_build_potted_plant()
		"StreetSign":
			_build_street_sign()


func _build_utility_pole() -> void:
	_add_cylinder("Pole", 0.18, 8.8, Vector3(0.0, 4.4, 0.0), Color("6d665f"))
	_add_box("Crossbar", Vector3(2.8, 0.18, 0.2), Vector3(0.0, 8.1, 0.0), Color("4f4b48"))
	_add_box("TopArm", Vector3(1.7, 0.12, 0.16), Vector3(0.0, 8.75, 0.0), Color("4f4b48"))
	_add_cylinder_collider(0.22, 8.8, Vector3(0.0, 4.4, 0.0))


func _build_street_lamp() -> void:
	_add_cylinder("Pole", 0.14, 4.6, Vector3(0.0, 2.3, 0.0), Color("4d5b63"))
	_add_box("LampHead", Vector3(0.78, 0.42, 0.78), Vector3(0.0, 4.72, 0.0), Color("f6cb73"))
	_add_box("LampCap", Vector3(0.98, 0.12, 0.98), Vector3(0.0, 4.98, 0.0), Color("40515d"))
	_add_cylinder_collider(0.2, 4.8, Vector3(0.0, 2.4, 0.0))


func _build_bench() -> void:
	_add_box("Seat", Vector3(2.6, 0.18, 0.62), Vector3(0.0, 0.76, 0.0), Color("a56d45"), true)
	_add_box("Back", Vector3(2.52, 0.62, 0.14), Vector3(0.0, 1.18, 0.26), Color("a56d45"), true)
	_add_box("LeftLeg", Vector3(0.18, 0.72, 0.48), Vector3(-0.93, 0.36, 0.0), Color("555a5d"))
	_add_box("RightLeg", Vector3(0.18, 0.72, 0.48), Vector3(0.93, 0.36, 0.0), Color("555a5d"))
	_add_box_collider(Vector3(2.6, 1.45, 0.7), Vector3(0.0, 0.72, 0.0))


func _build_vending_machine() -> void:
	_add_box("Cabinet", Vector3(1.2, 2.19, 0.72), Vector3(0.0, 1.26, 0.0), Color("d65d58"))
	_add_box("Window", Vector3(0.92, 1.05, 0.08), Vector3(0.0, 1.58, -0.4), Color("89c5d6"))
	_add_box("SelectionPanel", Vector3(0.92, 0.26, 0.08), Vector3(0.0, 0.7, -0.4), Color("f4db97"))
	_add_box("Base", Vector3(1.38, 0.16, 0.86), Vector3(0.0, 0.08, 0.0), Color("4c555b"))
	_add_box_collider(Vector3(1.2, 2.35, 0.72), Vector3(0.0, 1.18, 0.0))


func _build_mailbox() -> void:
	_add_box("Post", Vector3(0.13, 1.05, 0.13), Vector3(0.0, 0.53, 0.0), Color("586b70"))
	_add_box("MailBox", Vector3(0.62, 0.42, 0.36), Vector3(0.0, 1.08, 0.0), Color("d35450"))
	_add_box("MailSlot", Vector3(0.44, 0.06, 0.03), Vector3(0.0, 1.14, -0.20), Color("3c4448"))
	_add_box_collider(Vector3(0.62, 1.3, 0.36), Vector3(0.0, 0.65, 0.0))


func _build_bicycle() -> void:
	for side in [-1.0, 1.0]:
		_add_wheel("Wheel%d" % side, Vector3(side * 0.62, 0.48, 0.0))
	_add_box("FrameBar", Vector3(1.30, 0.08, 0.08), Vector3(0.0, 0.78, 0.0), Color("4d7085"))
	_add_box("SeatStem", Vector3(0.08, 0.54, 0.05), Vector3(-0.25, 0.94, 0.0), Color("4d7085"))
	_add_box("Seat", Vector3(0.36, 0.09, 0.20), Vector3(-0.32, 1.20, 0.0), Color("3f4346"))
	_add_box("Handlebars", Vector3(0.10, 0.52, 0.12), Vector3(0.54, 1.12, 0.0), Color("4d7085"))
	_add_box_collider(Vector3(1.55, 1.3, 0.22), Vector3(0.0, 0.65, 0.0))


func _build_bin() -> void:
	_add_cylinder("Bin", 0.34, 0.82, Vector3(0.0, 0.41, 0.0), Color("64766b"))
	_add_cylinder("BinLid", 0.38, 0.10, Vector3(0.0, 0.85, 0.0), Color("3f5149"))
	_add_cylinder_collider(0.36, 0.90, Vector3(0.0, 0.45, 0.0))


func _build_potted_plant() -> void:
	_add_cylinder("Pot", 0.36, 0.42, Vector3(0.0, 0.21, 0.0), Color("b56e4d"))
	for index in 4:
		var leaf_position := Vector3((float(index % 2) - 0.5) * 0.42, 0.72, (float(index / 2) - 0.5) * 0.42)
		_add_sphere("Leaf%d" % index, 0.31, leaf_position, Color("4d9657"))
	_add_cylinder_collider(0.38, 0.90, Vector3(0.0, 0.45, 0.0))


func _build_street_sign() -> void:
	_add_box("SignPost", Vector3(0.12, 2.1, 0.12), Vector3(0.0, 1.05, 0.0), Color("59666c"))
	_add_box("SignBoard", Vector3(0.92, 0.52, 0.08), Vector3(0.0, 1.78, 0.0), Color("f4e5a5"))
	_add_box_collider(Vector3(0.92, 2.1, 0.12), Vector3(0.0, 1.05, 0.0))


func _add_box(node_name: String, size: Vector3, local_position: Vector3, color: Color, painted_wood := false) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = STYLIZED_MATERIALS.create_painted_wood(color) if painted_wood else STYLIZED_MATERIALS.create_toon_material(color)
	mesh_instance.position = local_position
	add_child(mesh_instance)


func _add_cylinder(node_name: String, radius: float, height: float, local_position: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	mesh_instance.mesh = mesh
	mesh_instance.material_override = STYLIZED_MATERIALS.create_toon_material(color)
	mesh_instance.position = local_position
	add_child(mesh_instance)


func _add_box_collider(size: Vector3, local_position: Vector3) -> void:
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	collider.position = local_position
	add_child(collider)


func _add_cylinder_collider(radius: float, height: float, local_position: Vector3) -> void:
	var collider := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	collider.shape = shape
	collider.position = local_position
	add_child(collider)


func _add_wheel(node_name: String, local_position: Vector3) -> void:
	var wheel := MeshInstance3D.new()
	wheel.name = node_name
	var mesh := TorusMesh.new()
	mesh.inner_radius = 0.25
	mesh.outer_radius = 0.30
	wheel.mesh = mesh
	wheel.material_override = STYLIZED_MATERIALS.create_toon_material(Color("444b50"))
	wheel.position = local_position
	wheel.rotation.x = deg_to_rad(90.0)
	add_child(wheel)


func _add_sphere(node_name: String, radius: float, local_position: Vector3, color: Color) -> void:
	var sphere_instance := MeshInstance3D.new()
	sphere_instance.name = node_name
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 1.6
	sphere_instance.mesh = sphere
	sphere_instance.material_override = STYLIZED_MATERIALS.create_toon_material(color)
	sphere_instance.position = local_position
	add_child(sphere_instance)
