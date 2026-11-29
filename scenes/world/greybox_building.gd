## Reusable collision-ready building block. Replace any one instance with a
## finished house scene later; no world or player code needs to change.
class_name GreyboxBuilding
extends StaticBody3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")

enum BuildingStyle { STANDARD, SCHOOL, SHOP }

@export var display_name := "House"
@export var footprint := Vector2(12.0, 10.0)
@export var building_height := 7.0
@export var wall_color := Color("e8b17d")
@export var roof_color := Color("b65e51")
@export var show_debug_label := false
@export var building_style: BuildingStyle = BuildingStyle.STANDARD
@export var shop_sign := "Shop"
@export var awning_color := Color("c96c55")


func _ready() -> void:
	name = display_name.replace(" ", "")
	_add_box("Walls", Vector3(footprint.x, building_height, footprint.y), Vector3(0.0, building_height * 0.5, 0.0), wall_color, true)
	_add_box("Roof", Vector3(footprint.x + 0.7, 0.45, footprint.y + 0.7), Vector3(0.0, building_height + 0.22, 0.0), roof_color)
	_add_box("RoofRidge", Vector3(footprint.x * 0.9, 0.18, 0.24), Vector3(0.0, building_height + 0.54, 0.0), roof_color.darkened(0.24))
	_add_facade()
	if building_style == BuildingStyle.SCHOOL:
		_add_school_landmark()
	elif building_style == BuildingStyle.SHOP:
		_add_shopfront()

	var wall_collider := CollisionShape3D.new()
	var wall_shape := BoxShape3D.new()
	wall_shape.size = Vector3(footprint.x, building_height, footprint.y)
	wall_collider.shape = wall_shape
	wall_collider.position.y = building_height * 0.5
	add_child(wall_collider)

	# Keep the low roof solid until M2 replaces this greybox with pitched roof
	# modules, so flight landings cannot pass through the visible roof slab.
	var roof_collider := CollisionShape3D.new()
	var roof_shape := BoxShape3D.new()
	roof_shape.size = Vector3(footprint.x + 0.7, 0.45, footprint.y + 0.7)
	roof_collider.shape = roof_shape
	roof_collider.position.y = building_height + 0.22
	add_child(roof_collider)

	if show_debug_label:
		var label := Label3D.new()
		label.text = display_name
		label.font_size = 42
		label.outline_size = 8
		label.modulate = Color(0.17, 0.12, 0.15, 0.9)
		label.position = Vector3(0.0, building_height + 1.0, 0.0)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		add_child(label)


func _add_facade() -> void:
	var wall_face_z := -footprint.y * 0.5
	# Every facade layer clears the wall by at least 3 cm.  This prevents the
	# moving-camera flicker caused by coplanar decoration.
	_add_box("FrontDoor", Vector3(1.35, 2.1, 0.16), Vector3(0.0, 1.05, wall_face_z - 0.11), Color("775a4d"))
	_add_box("LeftWindow", Vector3(2.2, 1.55, 0.14), Vector3(-footprint.x * 0.25, building_height * 0.57, wall_face_z - 0.10), Color("6ca9be"))
	_add_box("RightWindow", Vector3(2.2, 1.55, 0.14), Vector3(footprint.x * 0.25, building_height * 0.57, wall_face_z - 0.10), Color("6ca9be"))
	_add_box("DoorAwning", Vector3(2.15, 0.16, 0.9), Vector3(0.0, 2.32, wall_face_z - 0.34), roof_color.darkened(0.16))


func _add_school_landmark() -> void:
	# A wing is deliberately offset and overlaps the main volume by 5 cm rather
	# than sharing a coplanar seam.  Its own roof, parapet and collision make the
	# school read as a multi-wing, usable landmark instead of a stretched block.
	var wing_size := Vector3(footprint.x * 0.34, building_height * 0.76, footprint.y * 0.7)
	var wing_position := Vector3(footprint.x * 0.5 + wing_size.x * 0.5 - 0.05, wing_size.y * 0.5, footprint.y * 0.12)
	_add_box("ClassroomWing", wing_size, wing_position, wall_color, true)
	_add_box("ClassroomWingRoof", Vector3(wing_size.x + 0.5, 0.4, wing_size.z + 0.5), wing_position + Vector3(0.0, wing_size.y * 0.5 + 0.2, 0.0), roof_color)
	_add_collision_box(wing_size, wing_position)
	_add_parapet("MainParapet", footprint.x, footprint.y, building_height)
	_add_parapet("WingParapet", wing_size.x, wing_size.z, wing_size.y, wing_position)
	var tower_position := Vector3(-footprint.x * 0.23, building_height + 2.75, -footprint.y * 0.12)
	_add_box("ClockTower", Vector3(3.4, 4.6, 3.2), tower_position, Color("e8e4d5"), true)
	_add_box("ClockFace", Vector3(1.7, 1.7, 0.09), tower_position + Vector3(0.0, 0.45, -1.66), Color("f4efe0"))
	_add_box("ClockHands", Vector3(0.12, 0.82, 0.12), tower_position + Vector3(0.0, 0.47, -1.73), Color("4b5360"))
	_add_school_gate_and_yard()


func _add_parapet(prefix: String, width: float, depth: float, height: float, local_offset := Vector3.ZERO) -> void:
	var y := height + 0.74
	var rail_height := 0.58
	_add_box("%sFront" % prefix, Vector3(width + 0.12, rail_height, 0.28), local_offset + Vector3(0.0, y, -depth * 0.5), roof_color.darkened(0.16))
	_add_box("%sBack" % prefix, Vector3(width + 0.12, rail_height, 0.28), local_offset + Vector3(0.0, y, depth * 0.5), roof_color.darkened(0.16))
	_add_box("%sLeft" % prefix, Vector3(0.28, rail_height, depth), local_offset + Vector3(-width * 0.5, y, 0.0), roof_color.darkened(0.16))
	_add_box("%sRight" % prefix, Vector3(0.28, rail_height, depth), local_offset + Vector3(width * 0.5, y, 0.0), roof_color.darkened(0.16))


func _add_school_gate_and_yard() -> void:
	var yard_z := -footprint.y * 0.5 - 3.4
	var fence_colour := Color("6c7880")
	_add_box("YardFenceLeft", Vector3(footprint.x * 0.42, 1.15, 0.16), Vector3(-footprint.x * 0.29, 0.575, yard_z), fence_colour)
	_add_box("YardFenceRight", Vector3(footprint.x * 0.42, 1.15, 0.16), Vector3(footprint.x * 0.29, 0.575, yard_z), fence_colour)
	_add_box("SchoolGateLeftPost", Vector3(0.34, 2.0, 0.34), Vector3(-1.45, 1.0, yard_z), Color("d4d0c5"))
	_add_box("SchoolGateRightPost", Vector3(0.34, 2.0, 0.34), Vector3(1.45, 1.0, yard_z), Color("d4d0c5"))
	_add_box("SchoolGate", Vector3(2.55, 1.25, 0.14), Vector3(0.0, 0.625, yard_z), Color("536c78"))


func _add_shopfront() -> void:
	var wall_face_z := -footprint.y * 0.5
	_add_box("StripedAwning", Vector3(footprint.x * 0.88, 0.18, 1.15), Vector3(0.0, building_height * 0.62, wall_face_z - 0.64), awning_color)
	_add_box("AwningLip", Vector3(footprint.x * 0.9, 0.12, 0.12), Vector3(0.0, building_height * 0.62 - 0.12, wall_face_z - 1.18), awning_color.darkened(0.24))
	_add_box("LeftShutter", Vector3(2.35, 1.85, 0.10), Vector3(-footprint.x * 0.25, building_height * 0.61, wall_face_z - 0.26), roof_color.darkened(0.3))
	_add_box("RightShutter", Vector3(2.35, 1.85, 0.10), Vector3(footprint.x * 0.25, building_height * 0.61, wall_face_z - 0.26), roof_color.darkened(0.3))
	var sign_board_size := Vector3(footprint.x * 0.74, 1.18, 0.12)
	var sign_board_pos := Vector3(0.0, building_height * 0.85, wall_face_z - 0.18)
	_add_box("ShopSignBoard", sign_board_size, sign_board_pos, roof_color.darkened(0.35))
	var sign := Label3D.new()
	sign.name = "ShopSign"
	sign.text = shop_sign
	sign.font_size = 76
	sign.outline_size = 10
	sign.outline_modulate = Color("2b211b")
	sign.modulate = Color("fff6df")
	sign.position = Vector3(0.0, sign_board_pos.y, sign_board_pos.z - sign_board_size.z * 0.5 - 0.03)
	sign.rotation.y = PI
	sign.pixel_size = 0.011
	add_child(sign)


func _add_collision_box(size: Vector3, local_position: Vector3) -> void:
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	collider.position = local_position
	add_child(collider)


func _add_box(node_name: String, size: Vector3, local_position: Vector3, color: Color, use_painted_plaster := false) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.material_override = (
		STYLIZED_MATERIALS.create_painted_wall(color)
		if use_painted_plaster
		else STYLIZED_MATERIALS.create_toon_material(color)
	)
	mesh_instance.position = local_position
	add_child(mesh_instance)
