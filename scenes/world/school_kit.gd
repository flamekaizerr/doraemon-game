## A dedicated, street-readable elementary school.  This stays separate from the
## generic building kit so it can keep a real facade rhythm and a usable yard.
class_name SchoolKit
extends StaticBody3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")

const WALL := Color("ece8d9")
const BAND := Color("b8bcc0")
const GLASS := Color("87c6db")
const FRAME := Color("f8f4e8")
const ROOF := Color("c2c8ca")
const METAL := Color("65747b")

@export var display_name := "Elementary School"


func _ready() -> void:
	name = display_name.replace(" ", "")
	_build_main_block()
	_build_wings()
	_build_entrance_and_tower()
	_build_yard()


func _build_main_block() -> void:
	# Its 38 m front faces local -Z.  The builder rotates the school toward
	# Main Street, giving the landmark a full three-storey street elevation.
	_add_box("MainBlock", Vector3(38.0, 10.5, 8.0), Vector3(0.0, 5.25, 4.0), WALL, true)
	for floor_index in range(1, 3):
		_add_box("FloorBand%d" % floor_index, Vector3(38.16, 0.26, 8.16), Vector3(0.0, floor_index * 3.5, 4.0), BAND)
	_add_flat_roof("MainRoof", Vector3(38.2, 0.18, 8.2), Vector3(0.0, 10.59, 4.0))
	_add_parapet("MainParapet", 38.2, 8.2, 10.88, Vector3(0.0, 0.0, 4.0))
	_add_window_grid("MainWindows", 12, 3, Vector3(0.0, 0.0, -0.06), 3.0, 3.2)
	_add_collision_box(Vector3(38.0, 10.5, 8.0), Vector3(0.0, 5.25, 4.0))


func _build_wings() -> void:
	# The wings project toward the gate, forming a recognisable U around the
	# sandy yard instead of becoming a low, featureless rear extension.
	for side in [-1.0, 1.0]:
		var wing_position := Vector3(side * 16.0, 4.2, -3.98)
		_add_box("%sWing" % ("West" if side < 0.0 else "East"), Vector3(6.0, 8.4, 7.88), wing_position, WALL, true)
		_add_flat_roof("%sWingRoof" % ("West" if side < 0.0 else "East"), Vector3(6.2, 0.18, 8.08), wing_position + Vector3(0.0, 4.29, 0.0))
		_add_parapet("%sWingParapet" % ("West" if side < 0.0 else "East"), 6.2, 8.08, 8.58, wing_position)
		_add_wing_windows(side, wing_position)
		_add_collision_box(Vector3(6.0, 8.4, 7.88), wing_position)


func _add_window_grid(prefix: String, columns: int, rows: int, offset: Vector3, spacing_x: float, spacing_y: float) -> void:
	# MultiMeshes keep the repeated 1.8 x 1.5 m bays inexpensive while the
	# larger frame behind each pane makes them read at street distance.
	var transforms: Array[Transform3D] = []
	for row in rows:
		for column in columns:
			var x := (float(column) - float(columns - 1) * 0.5) * spacing_x
			var y := 1.95 + float(row) * spacing_y
			transforms.append(Transform3D(Basis(), Vector3(x, y, offset.z)))
	_add_multimesh("%sFrames" % prefix, Vector3(1.98, 1.68, 0.07), transforms, FRAME)
	_add_multimesh("%sGlass" % prefix, Vector3(1.80, 1.50, 0.07), _offset_transforms(transforms, Vector3(0.0, 0.0, -0.04)), GLASS)
	_add_multimesh("%sMullions" % prefix, Vector3(0.07, 1.54, 0.09), _offset_transforms(transforms, Vector3(0.0, 0.0, -0.085)), FRAME)


func _add_wing_windows(side: float, wing_position: Vector3) -> void:
	# The inner-facing wing facades continue the classroom window rhythm.
	var transforms: Array[Transform3D] = []
	for row in range(2):
		for bay in range(3):
			var z := wing_position.z - 2.3 + float(bay) * 2.3
			var position := Vector3(wing_position.x - side * 3.04, 2.0 + float(row) * 3.1, z)
			transforms.append(Transform3D(Basis(Vector3.UP, deg_to_rad(90.0)), position))
	_add_multimesh("%sWingFrames" % ("West" if side < 0.0 else "East"), Vector3(1.98, 1.68, 0.07), transforms, FRAME)
	_add_multimesh("%sWingGlass" % ("West" if side < 0.0 else "East"), Vector3(1.80, 1.50, 0.07), _offset_transforms(transforms, Vector3(-side * 0.04, 0.0, 0.0)), GLASS)


func _build_entrance_and_tower() -> void:
	_add_box("EntrancePorch", Vector3(5.4, 0.25, 2.2), Vector3(0.0, 0.36, -1.05), Color("d7d2c5"))
	_add_collision_box(Vector3(5.4, 0.25, 2.2), Vector3(0.0, 0.36, -1.05))
	_add_box("EntranceStepLow", Vector3(5.9, 0.18, 1.0), Vector3(0.0, 0.09, -2.05), Color("b9b8b2"))
	_add_collision_box(Vector3(5.9, 0.18, 1.0), Vector3(0.0, 0.09, -2.05))
	_add_box("EntranceStepHigh", Vector3(5.55, 0.18, 0.9), Vector3(0.0, 0.25, -1.58), Color("c9c7c0"))
	_add_collision_box(Vector3(5.55, 0.18, 0.9), Vector3(0.0, 0.25, -1.58))
	_add_box("DoubleDoor", Vector3(2.4, 2.45, 0.14), Vector3(0.0, 1.58, -0.12), Color("58788a"))
	_add_box("DoorSplit", Vector3(0.07, 2.48, 0.18), Vector3(0.0, 1.58, -0.20), FRAME)
	_add_box("EntranceCanopy", Vector3(6.0, 0.22, 1.75), Vector3(0.0, 3.15, -1.05), ROOF)
	_add_box("ClockTower", Vector3(4.2, 5.5, 2.2), Vector3(0.0, 13.4, 0.1), WALL, true)
	_add_collision_box(Vector3(4.2, 5.5, 2.2), Vector3(0.0, 13.4, 0.1))
	_add_box("TowerCap", Vector3(4.45, 0.28, 2.45), Vector3(0.0, 16.27, 0.1), ROOF)
	var clock := MeshInstance3D.new()
	clock.name = "ClockFace"
	var clock_mesh := CylinderMesh.new()
	clock_mesh.top_radius = 1.15
	clock_mesh.bottom_radius = 1.15
	clock_mesh.height = 0.08
	clock_mesh.radial_segments = 32
	clock.mesh = clock_mesh
	clock.material_override = STYLIZED_MATERIALS.create_toon_material(Color("fff9df"))
	clock.position = Vector3(0.0, 13.8, -1.05)
	clock.rotation.x = deg_to_rad(90.0)
	add_child(clock)
	_add_box("ClockMinuteHand", Vector3(0.10, 0.78, 0.08), Vector3(0.26, 14.12, -1.11), METAL)
	_add_box("ClockHourHand", Vector3(0.52, 0.10, 0.08), Vector3(-0.22, 13.68, -1.12), METAL)


func _build_yard() -> void:
	var yard := MeshInstance3D.new()
	yard.name = "SandyYard"
	var plane := PlaneMesh.new()
	plane.size = Vector2(34.0, 10.6)
	yard.mesh = plane
	yard.position = Vector3(0.0, 0.05, -4.0)
	yard.material_override = STYLIZED_MATERIALS.create_toon_material(Color("d9c58d"))
	add_child(yard)
	# A low street fence leaves a wide central sliding gate and keeps the yard
	# visible from Main Street.
	_add_box("StreetFenceWest", Vector3(14.2, 0.9, 0.13), Vector3(-10.9, 0.45, -9.55), METAL)
	_add_box("StreetFenceEast", Vector3(14.2, 0.9, 0.13), Vector3(10.9, 0.45, -9.55), METAL)
	_add_collision_box(Vector3(14.2, 0.9, 0.18), Vector3(-10.9, 0.45, -9.55))
	_add_collision_box(Vector3(14.2, 0.9, 0.18), Vector3(10.9, 0.45, -9.55))
	_add_box("GatePillarWest", Vector3(0.45, 1.9, 0.45), Vector3(-3.1, 0.95, -9.55), Color("d4d0c4"))
	_add_box("GatePillarEast", Vector3(0.45, 1.9, 0.45), Vector3(3.1, 0.95, -9.55), Color("d4d0c4"))
	_add_box("SlidingGate", Vector3(5.4, 1.1, 0.10), Vector3(0.0, 0.58, -9.55), METAL)
	_add_collision_box(Vector3(0.5, 1.9, 0.5), Vector3(-3.1, 0.95, -9.55))
	_add_collision_box(Vector3(0.5, 1.9, 0.5), Vector3(3.1, 0.95, -9.55))
	_add_collision_box(Vector3(5.4, 1.1, 0.16), Vector3(0.0, 0.58, -9.55))
	_add_box("SchoolSignBoard", Vector3(4.4, 0.82, 0.10), Vector3(-12.7, 1.5, -9.65), Color("f1e8cf"))
	_add_collision_box(Vector3(4.4, 1.6, 0.20), Vector3(-12.7, 1.1, -9.65))
	var sign := Label3D.new()
	sign.name = "SchoolSign"
	sign.text = "Elementary School"
	sign.font_size = 42
	sign.outline_size = 4
	sign.pixel_size = 0.008
	sign.modulate = Color("394953")
	sign.position = Vector3(-12.7, 1.5, -9.72)
	# Label3D's readable side is opposite the school body's facade after the
	# landmark is rotated toward Main Street.
	sign.rotation.y = PI
	add_child(sign)
	_add_cylinder("Flagpole", 0.06, 6.8, Vector3(10.5, 3.4, -4.8), Color("89939a"))
	_add_cylinder_collision(0.09, 6.8, Vector3(10.5, 3.4, -4.8))
	_add_box("Flag", Vector3(1.8, 1.05, 0.05), Vector3(11.48, 6.15, -4.8), Color("e77970"))


func _add_flat_roof(node_name: String, size: Vector3, position: Vector3) -> void:
	_add_box(node_name, size, position, ROOF)


func _add_parapet(prefix: String, width: float, depth: float, roof_y: float, center: Vector3) -> void:
	var height := 0.60
	var y := roof_y + height * 0.5
	_add_box("%sFront" % prefix, Vector3(width, height, 0.16), Vector3(center.x, y, center.z - depth * 0.5), ROOF)
	_add_box("%sBack" % prefix, Vector3(width, height, 0.16), Vector3(center.x, y, center.z + depth * 0.5), ROOF)
	_add_box("%sWest" % prefix, Vector3(0.16, height, depth - 0.36), Vector3(center.x - width * 0.5, y, center.z), ROOF)
	_add_box("%sEast" % prefix, Vector3(0.16, height, depth - 0.36), Vector3(center.x + width * 0.5, y, center.z), ROOF)


func _add_multimesh(node_name: String, size: Vector3, transforms: Array[Transform3D], color: Color) -> void:
	var instance := MultiMeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = STYLIZED_MATERIALS.create_toon_material(color)
	var multi_mesh := MultiMesh.new()
	multi_mesh.transform_format = MultiMesh.TRANSFORM_3D
	multi_mesh.instance_count = transforms.size()
	multi_mesh.mesh = mesh
	for index in transforms.size():
		multi_mesh.set_instance_transform(index, transforms[index])
	instance.multimesh = multi_mesh
	instance.set_meta("instance_transforms", transforms)
	add_child(instance)


func _offset_transforms(transforms: Array[Transform3D], offset: Vector3) -> Array[Transform3D]:
	var result: Array[Transform3D] = []
	for transform in transforms:
		result.append(Transform3D(transform.basis, transform.origin + offset))
	return result


func _add_box(node_name: String, size: Vector3, position: Vector3, color: Color, plaster := false) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = STYLIZED_MATERIALS.create_painted_wall(color) if plaster else STYLIZED_MATERIALS.create_toon_material(color)
	mesh_instance.position = position
	add_child(mesh_instance)


func _add_cylinder(node_name: String, radius: float, height: float, position: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh_instance.mesh = mesh
	mesh_instance.material_override = STYLIZED_MATERIALS.create_toon_material(color)
	mesh_instance.position = position
	add_child(mesh_instance)


func _add_collision_box(size: Vector3, position: Vector3) -> void:
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	collider.position = position
	add_child(collider)


func _add_cylinder_collision(radius: float, height: float, position: Vector3) -> void:
	var collider := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	collider.shape = shape
	collider.position = position
	add_child(collider)
