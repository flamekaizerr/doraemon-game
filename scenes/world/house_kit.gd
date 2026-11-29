## Modular Japanese home assembled from shared Godot primitives and materials.
## The builder varies only these exports; it never creates one-off materials.
class_name HouseKit
extends StaticBody3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")

enum RoofType { GABLE, HIP }

@export var display_name := "House"
@export var footprint := Vector2(12.0, 9.0)
@export_range(1, 2, 1) var storeys := 2
@export var wall_color := Color("e8c680")
@export var roof_color := Color("537eb8")
@export var roof_type: RoofType = RoofType.GABLE
@export var shutter_color := Color("f3e6c8")

const STOREY_HEIGHT := 2.85
const FRONT_CLEARANCE := 0.05
const DECORATION_PROUD_OFFSET := 0.03


func _ready() -> void:
	name = display_name.replace(" ", "")
	_build_foundation_and_walls()
	_build_roof()
	_build_front()
	_build_yard()
	_build_collision()


func _build_foundation_and_walls() -> void:
	_add_box("Foundation", Vector3(footprint.x + 0.2, 0.35, footprint.y + 0.2), Vector3(0.0, 0.175, 0.0), Color("a9a6a2"))
	for floor_index in storeys:
		var floor_y := 0.35 + STOREY_HEIGHT * (floor_index + 0.5) + 0.02
		_add_box("PlasterStorey%d" % (floor_index + 1), Vector3(footprint.x, STOREY_HEIGHT - 0.04, footprint.y), Vector3(0.0, floor_y, 0.0), wall_color, true)
		if floor_index > 0:
			_add_box("WoodBelt%d" % floor_index, Vector3(footprint.x + 0.08, 0.16, footprint.y + 0.08), Vector3(0.0, 0.35 + STOREY_HEIGHT * floor_index, 0.0), Color("76533a"))


func _build_roof() -> void:
	var roof_base_y := 0.35 + STOREY_HEIGHT * storeys
	# A 3 m rise over this kit's roughly 9.5 m roof depth is a 28–32 degree
	# silhouette.  The previous shallow pitch made every home read as a box.
	var overhang := 0.5
	var rise := 3.0
	# An ArrayMesh keeps the roof as a true pitched solid rather than rotated
	# slabs, which makes the eaves meet the plaster cleanly from every view.
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "Tiled%sRoof" % ("Hip" if roof_type == RoofType.HIP else "Gable")
	mesh_instance.mesh = _create_roof_mesh(footprint.x + overhang, footprint.y + overhang, roof_base_y, rise, roof_type == RoofType.HIP)
	mesh_instance.material_override = STYLIZED_MATERIALS.create_roof_tiles(roof_color)
	add_child(mesh_instance)
	# Decorative roof pieces must clear the roof by at least 3 cm.  Their former
	# overlap with the roof surface could fight in motion just like coplanar faces.
	_add_box("RoofRidge", Vector3((footprint.x * (0.42 if roof_type == RoofType.HIP else 1.0)) + overhang, 0.16, 0.24), Vector3(0.0, roof_base_y + rise + DECORATION_PROUD_OFFSET, 0.0), roof_color.darkened(0.2), false, true)
	_add_box("Vent", Vector3(0.55, 0.8, 0.55), Vector3(footprint.x * 0.28, roof_base_y + rise + 0.34 + DECORATION_PROUD_OFFSET, 0.0), Color("73737a"))
	# The fascia is deliberately 12 cm thick at the eaves.  It gives the roof a
	# readable edge from the spawn camera without sharing a coplanar face.
	_add_box("RoofFasciaFront", Vector3(footprint.x + overhang, 0.12, 0.15), Vector3(0.0, roof_base_y - 0.06, -(footprint.y + overhang) * 0.5), roof_color.darkened(0.12))
	_add_box("RoofFasciaBack", Vector3(footprint.x + overhang, 0.12, 0.15), Vector3(0.0, roof_base_y - 0.06, (footprint.y + overhang) * 0.5), roof_color.darkened(0.12))
	if roof_type == RoofType.GABLE:
		_add_gable_walls(roof_base_y, rise)


func _create_roof_mesh(width: float, depth: float, base_y: float, rise: float, hip: bool) -> ArrayMesh:
	var hx := width * 0.5
	var hz := depth * 0.5
	var ridge_half := hx * (0.42 if hip else 1.0)
	var front_left := Vector3(-hx, base_y, -hz)
	var front_right := Vector3(hx, base_y, -hz)
	var back_left := Vector3(-hx, base_y, hz)
	var back_right := Vector3(hx, base_y, hz)
	var ridge_left := Vector3(-ridge_half, base_y + rise, 0.0)
	var ridge_right := Vector3(ridge_half, base_y + rise, 0.0)
	var triangles := [
		[front_left, front_right, ridge_left],
		[front_right, ridge_right, ridge_left],
		[back_left, ridge_left, back_right],
		[back_right, ridge_left, ridge_right],
	]
	if hip:
		triangles.append([front_left, ridge_left, back_left])
		triangles.append([front_right, back_right, ridge_right])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for triangle in triangles:
		var v0: Vector3 = triangle[0]
		var v1: Vector3 = triangle[1]
		var v2: Vector3 = triangle[2]
		# Godot front faces use clockwise winding; (v2 - v0) x (v1 - v0) points outward.
		var normal := (v2 - v0).cross(v1 - v0).normalized()
		for vertex in triangle:
			surface.set_normal(normal)
			surface.add_vertex(vertex)
	return surface.commit()


func _build_front() -> void:
	var front_z := -footprint.y * 0.5 - FRONT_CLEARANCE
	var door_z := front_z - 0.08
	_add_box("Porch", Vector3(3.0, 0.22, 1.4), Vector3(0.0, 0.46, front_z - 0.65), Color("8d6e58"))
	_add_box("PorchStep", Vector3(3.25, 0.18, 0.8), Vector3(0.0, 0.18, front_z - 1.35), Color("a9a6a2"))
	_add_box("FrontDoor", Vector3(1.3, 2.00, 0.12), Vector3(0.0, 1.46, door_z), Color("775a4d"))
	_add_box("DoorFrameTop", Vector3(1.65, 0.18, 0.22), Vector3(0.0, 2.56, door_z - 0.04), Color("5d4639"))
	_add_box("DoorFrameLeft", Vector3(0.16, 2.24, 0.18), Vector3(-0.74, 1.35, door_z - 0.02), Color("5d4639"))
	_add_box("DoorFrameRight", Vector3(0.16, 2.24, 0.18), Vector3(0.74, 1.35, door_z - 0.02), Color("5d4639"))
	_add_window("DownstairsLeftWindow", Vector3(-footprint.x * 0.28, 1.62, front_z - 0.07), false)
	_add_window("DownstairsRightWindow", Vector3(footprint.x * 0.28, 1.62, front_z - 0.07), false)
	if storeys > 1:
		_add_window("UpstairsWindow", Vector3(footprint.x * 0.22, 4.48, front_z - 0.07), true)


func _add_window(node_name: String, local_position: Vector3, has_shutters: bool) -> void:
	_add_box(node_name, Vector3(1.8, 1.28, 0.12), local_position, Color("6ca9be"))
	_add_box("%sFrameH" % node_name, Vector3(2.0, 0.12, 0.18), local_position + Vector3(0.0, 0.7, -0.05), Color("eee5d0"))
	_add_box("%sFrameV" % node_name, Vector3(0.12, 1.24, 0.15), local_position + Vector3(0.0, 0.0, -0.035), Color("eee5d0"))
	if has_shutters:
		_add_box("%sShutter" % node_name, Vector3(0.72, 1.42, 0.08), local_position + Vector3(1.15, 0.0, -0.05), shutter_color)


func _build_yard() -> void:
	var front_z := -footprint.y * 0.5 - 2.25
	var fence_color := Color("aba7a0")
	_add_box("FenceLeft", Vector3(footprint.x * 0.5 - 1.0, 1.1, 0.3), Vector3(-footprint.x * 0.25 - 1.0, 0.55, front_z), fence_color, true, false)
	_add_box("FenceRight", Vector3(footprint.x * 0.5 - 1.0, 1.1, 0.3), Vector3(footprint.x * 0.25 + 1.0, 0.55, front_z), fence_color, true, false)
	_add_box("FrontGate", Vector3(1.75, 1.28, 0.2), Vector3(0.0, 0.64, front_z), Color("76533a"), false, true)
	_add_box("HedgeLeft", Vector3(0.8, 1.0, footprint.y * 0.65), Vector3(-footprint.x * 0.5 - 0.65, 0.5, -footprint.y * 0.04), Color("47844f"))
	_add_box("HedgeRight", Vector3(0.8, 1.0, footprint.y * 0.65), Vector3(footprint.x * 0.5 + 0.65, 0.5, -footprint.y * 0.04), Color("47844f"))


func _build_collision() -> void:
	_add_collision_box(Vector3(footprint.x, STOREY_HEIGHT * storeys + 3.2, footprint.y), Vector3(0.0, (STOREY_HEIGHT * storeys + 3.2) * 0.5, 0.0), "HouseCollision")
	var front_z := -footprint.y * 0.5 - 2.25
	var porch_z := -footprint.y * 0.5 - FRONT_CLEARANCE - 0.65
	_add_collision_box(Vector3(3.0, 0.22, 1.4), Vector3(0.0, 0.46, porch_z), "PorchCollision")
	_add_collision_box(Vector3(footprint.x * 0.5 - 1.0, 1.1, 0.3), Vector3(-footprint.x * 0.25 - 1.0, 0.55, front_z), "FenceLeftCollision")
	_add_collision_box(Vector3(footprint.x * 0.5 - 1.0, 1.1, 0.3), Vector3(footprint.x * 0.25 + 1.0, 0.55, front_z), "FenceRightCollision")
	_add_collision_box(Vector3(1.75, 1.28, 0.2), Vector3(0.0, 0.64, front_z), "FrontGateCollision")
	_add_collision_box(Vector3(0.8, 1.0, footprint.y * 0.65), Vector3(-footprint.x * 0.5 - 0.65, 0.5, -footprint.y * 0.04), "HedgeLeftCollision")
	_add_collision_box(Vector3(0.8, 1.0, footprint.y * 0.65), Vector3(footprint.x * 0.5 + 0.65, 0.5, -footprint.y * 0.04), "HedgeRightCollision")


func _add_collision_box(size: Vector3, local_position: Vector3, node_name := "Collision") -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.name = node_name
	collider.shape = shape
	collider.position = local_position
	add_child(collider)


func _add_gable_walls(base_y: float, rise: float) -> void:
	var x_offset := footprint.x * 0.5
	var half_depth := footprint.y * 0.5
	var y_base := base_y
	var y_peak := base_y + rise
	for side in [-1.0, 1.0]:
		var mesh_instance := MeshInstance3D.new()
		mesh_instance.name = "GableWallWest" if side < 0.0 else "GableWallEast"
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var x: float = side * x_offset
		var v_front := Vector3(x, y_base, -half_depth)
		var v_back := Vector3(x, y_base, half_depth)
		var v_peak := Vector3(x, y_peak, 0.0)
		var tri := [v_front, v_peak, v_back] if side < 0.0 else [v_front, v_back, v_peak]
		var normal := Vector3(side, 0.0, 0.0)
		for vertex in tri:
			surface.set_normal(normal)
			surface.add_vertex(vertex)
		mesh_instance.mesh = surface.commit()
		mesh_instance.material_override = STYLIZED_MATERIALS.create_painted_wall(wall_color)
		add_child(mesh_instance)


func _add_box(node_name: String, size: Vector3, local_position: Vector3, color: Color, painted_plaster := false, painted_wood := false) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.material_override = STYLIZED_MATERIALS.create_painted_wall(color) if painted_plaster else (STYLIZED_MATERIALS.create_painted_wood(color) if painted_wood else STYLIZED_MATERIALS.create_toon_material(color))
	mesh_instance.position = local_position
	add_child(mesh_instance)
	return mesh_instance
