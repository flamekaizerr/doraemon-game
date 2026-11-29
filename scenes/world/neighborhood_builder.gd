## Phase 1 world composition. Every structure is an instance of a reusable
## scene, giving content a stable replacement point as art is added.
extends Node3D

const HOUSE_KIT := preload("res://scenes/world/house_kit.tscn")
const GREYBOX_BUILDING := preload("res://scenes/world/greybox_building.tscn")
const SCHOOL_KIT := preload("res://scenes/world/school_kit.tscn")
const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")
const STREET_PROP := preload("res://scenes/world/street_prop.tscn")
const DORAEMON_CHARACTER := preload("res://scenes/characters/doraemon_character.tscn")
const CHIBI_CHARACTER := preload("res://scenes/characters/chibi_character.tscn")
const FRIEND_NPC := preload("res://scenes/characters/friend_npc.gd")
const STRAY_CAT := preload("res://scenes/characters/stray_cat.tscn")
const NINJA_DOG := preload("res://scenes/characters/ninja_dog.gd")
const DORAYAKI_STAND := preload("res://scenes/world/dorayaki_stand.gd")
const QUEST_ITEM_PROP := preload("res://scenes/world/quest_item_prop.gd")
const LIVED_IN_PROP := preload("res://scenes/world/lived_in_props.gd")
const SKY_BIRDS := preload("res://scenes/world/sky_birds.gd")
const SAKURA_PETAL_DRIFT := preload("res://scenes/world/sakura_petal_drift.gd")
const NEIGHBORHOOD_AUDIO := preload("res://scenes/world/neighborhood_audio.gd")
const ANYWHERE_DOOR := preload("res://scenes/gadgets/anywhere_door/anywhere_door.tscn")
const ANYWHERE_DOORS_PATH := "res://data/gadgets/anywhere_doors.json"

const GRASS := Color("568a44")
const ROAD := Color("8f8e8a")
const WATER := Color("75b9d6")
const PIPE := Color("b5b5b8")

# Every horizontal layer has a named height. The 3 cm spacing is intentionally
# larger than depth-buffer ambiguity, and is kept in PROGRESS.md for handoff.
const FAR_GROUND_Y := -0.68
const RIVERBED_TOP_Y := -0.50
const WATER_Y := -0.36
const GROUND_TOP_Y := 0.00
const BANK_TOP_Y := 0.00
const ROAD_EW_Y := 0.04
const ROAD_Y := 0.07
const PARK_LOT_Y := 0.09
const MARKING_Y := 0.105
const BRIDGE_TOP_Y := 0.27

@export_category("World Scale")
@export_range(1.0, 2.0, 0.05) var layout_scale := 1.35

var time_of_day_preset := "golden_hour"
var _golden_hour_defaults: Dictionary = {}


func _ready() -> void:
	# `layout_scale` grows only the horizontal layout. Scaling this node also
	# enlarged doors, pipes, trees, and street props, so their authored sizes
	# now remain in metres while the town keeps its 405 m footprint.
	_build_ground()
	_build_far_ground()
	_build_streets()
	_build_houses()
	_build_street_details()
	_build_community_landmarks()
	_build_north_landmarks()
	_build_m4_dressing()
	_build_characters()
	_build_sky_birds()
	_build_sakura_petal_drift()
	_build_anywhere_doors()
	_build_audio()
	_add_debug_render_toggles()


func _build_ground() -> void:
	# The playable ground is split around the river.  There is no hidden ground
	# plane under the water that can fight the channel surface or mask its depth.
	_add_ground_piece("GroundSouth", Vector3(0.0, GROUND_TOP_Y - 0.50, -47.93), Vector3(405.0, 1.0, 309.15))
	_add_ground_piece("GroundNorth", Vector3(0.0, GROUND_TOP_Y - 0.50, 166.73), Vector3(405.0, 1.0, 71.55))


func _add_ground_piece(node_name: String, position: Vector3, size: Vector3) -> void:
	_add_static_box(node_name, size, position, GRASS)
	var mesh := get_node_or_null("%s/Mesh" % node_name) as MeshInstance3D
	if mesh != null:
		mesh.material_override = STYLIZED_MATERIALS.create_painted_grass(GRASS)


func _build_far_ground() -> void:
	var far_ground := MeshInstance3D.new()
	far_ground.name = "FarGround"
	var disc := CylinderMesh.new()
	disc.top_radius = 3000.0
	disc.bottom_radius = 3000.0
	disc.height = 0.02
	disc.radial_segments = 64
	far_ground.mesh = disc
	far_ground.position.y = FAR_GROUND_Y
	far_ground.material_override = STYLIZED_MATERIALS.create_painted_grass(GRASS.darkened(0.12))
	far_ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(far_ground)


func _build_streets() -> void:
	_add_visual_box("MainStreet", _layout_surface_size(Vector3(230.0, 0.06, 11.0)), _layout_position(Vector3(0.0, 0.01, -32.0)), ROAD, "road")
	_add_visual_box("ResidentialRoad", _layout_surface_size(Vector3(220.0, 0.06, 9.0)), _layout_position(Vector3(0.0, 0.01, 23.0)), ROAD, "road")
	# Its north edge meets BridgeApproachSouth (z = 99.30 m) cleanly without
	# underlapping the ramp, and its 7 cm elevation clears East-West roads by 3 cm.
	_add_visual_box("NorthSouthRoad", Vector3(13.5, 0.06, 232.95), Vector3(0.0, 0.04, -17.175), ROAD, "road")
	_add_visual_box("EastLane", _layout_surface_size(Vector3(8.0, 0.06, 155.0)), _layout_position(Vector3(57.0, 0.04, -3.0)), ROAD, "road")
	for road_name in ["MainStreet", "ResidentialRoad", "NorthSouthRoad", "EastLane"]:
		var road := get_node_or_null(road_name) as Node3D
		if road != null:
			var mesh := road.get_node_or_null("Mesh") as MeshInstance3D
			if mesh != null:
				mesh.material_override = STYLIZED_MATERIALS.create_painted_asphalt(ROAD)
	_add_road_markings()


func _build_houses() -> void:
	# M2 hero: this is reviewed first through the dedicated capture viewpoints.
	_add_house("Nobita's House", Vector3(-42.0, 0.0, -13.0), Vector2(12.0, 9.0), Color("e8c680"), Color("537eb8"), HouseKit.RoofType.GABLE, Color("f3e6c8"))
	# M2 variations all reuse the same kit and its shared material cache.
	_add_house("Shizuka's House", Vector3(-20.0, 0.0, 9.0), Vector2(10.5, 8.0), Color("f4d8b7"), Color("a96962"), HouseKit.RoofType.HIP, Color("d7edf2"), 180.0)
	_add_house("Gian's House", Vector3(25.0, 0.0, 9.0), Vector2(12.0, 8.5), Color("d79b70"), Color("8d4e45"), HouseKit.RoofType.GABLE, Color("f2d39f"), 180.0)
	_add_house("Suneo's House", Vector3(43.0, 0.0, -12.0), Vector2(14.0, 10.0), Color("e7e1d4"), Color("5d7d73"), HouseKit.RoofType.HIP, Color("d5e3a9"))
	_add_house("Kenichi's House", Vector3(-46.0, 0.0, 42.0), Vector2(12.0, 9.0), Color("d9bd91"), Color("4f584e"), HouseKit.RoofType.GABLE, Color("e4d4b5"))
	_add_house("Mitsuo's House", Vector3(-17.0, 0.0, 44.0), Vector2(11.0, 8.5), Color("e8d4a2"), Color("c16d5c"), HouseKit.RoofType.HIP, Color("f5ead3"))


func _build_street_details() -> void:
	# Poles and the first bench sit on the southern/eastern pavements, not in
	# the driving lanes. Their dimensions remain intentionally unscaled.
	_add_prop("UtilityPole", Vector3(-55.0, 0.0, -39.0))
	_add_prop("UtilityPole", Vector3(-7.0, 0.0, -39.0))
	_add_prop("UtilityPole", Vector3(42.0, 0.0, -39.0))
	_add_prop("UtilityPole", Vector3(64.0, 0.0, 55.0))
	_add_prop("StreetLamp", Vector3(-26.0, 0.0, -25.0))
	_add_prop("StreetLamp", Vector3(16.0, 0.0, -25.0))
	_add_prop("StreetLamp", Vector3(-9.0, 0.0, 18.0))
	_add_prop("StreetLamp", Vector3(-43.8, 0.0, -19.5))
	_add_prop("Bench", Vector3(-72.0, 0.0, -39.0), 90.0)
	_add_prop("Bench", Vector3(-61.0, 0.0, -20.0), 35.0)
	_add_prop("VendingMachine", Vector3(9.5, 0.0, -69.0), 180.0)
	_add_prop("VendingMachine", Vector3(62.0, 0.0, 17.0), 90.0)
	# M4 residential details sit on verges and in gardens, never in a road lane.
	_add_prop("Mailbox", Vector3(-51.0, 0.0, -21.0), 180.0)
	_add_prop("Bicycle", Vector3(-31.0, 0.0, -20.5), 90.0)
	_add_prop("StreetBin", Vector3(6.5, 0.0, -39.0))
	_add_prop("PottedPlant", Vector3(-35.0, 0.0, -20.0))
	_add_prop("PottedPlant", Vector3(18.0, 0.0, -68.0), 180.0)
	_add_prop("StreetSign", Vector3(49.0, 0.0, -39.0), 180.0)
	_add_power_lines([_layout_position(Vector3(-55.0, 8.1, -39.0)), _layout_position(Vector3(-7.0, 8.1, -39.0)), _layout_position(Vector3(42.0, 8.1, -39.0))])


func _build_community_landmarks() -> void:
	# The facade mesh is on -Z. Rotate the south-side school and shops so the
	# fronts look back toward Main Street instead of their rear walls.
	_add_school(Vector3(-37.0, 0.0, -75.0), 180.0)
	_add_building("Bakery", Vector3(20.0, 0.0, -75.0), Vector2(13.0, 10.0), 6.0, Color("f1c989"), Color("c96c55"), 180.0, GreyboxBuilding.BuildingStyle.SHOP, "BAKERY")
	_add_building("Bookstore", Vector3(36.0, 0.0, -75.0), Vector2(13.0, 10.0), 6.0, Color("a9c4d5"), Color("5f7f96"), 180.0, GreyboxBuilding.BuildingStyle.SHOP, "BOOKS")
	_add_building("Ramen Shop", Vector3(70.0, 0.0, -75.0), Vector2(13.0, 10.0), 6.0, Color("e6a57b"), Color("a64e40"), 180.0, GreyboxBuilding.BuildingStyle.SHOP, "RAMEN")

	# Keep the lot clear of Residential Road and East Lane.  Its three 1.9 m
	# pipes are stacked as the landmark and framed by a low fence and sign.
	_add_visual_box("OpenLot", _layout_surface_size(Vector3(31.0, 0.08, 25.0)), _layout_position(Vector3(77.0, 0.05, 42.0)), Color("c8b18a"), "lot")
	_build_open_lot()

	# Move the park north of Main Street so the street remains continuous.
	_add_visual_box("Park", _layout_surface_size(Vector3(33.0, 0.08, 27.0)), _layout_position(Vector3(-78.0, 0.05, -5.0)), Color("75bd6c"), "park")
	var park_mesh := get_node_or_null("Park/Mesh") as MeshInstance3D
	if park_mesh != null:
		park_mesh.material_override = STYLIZED_MATERIALS.create_painted_grass(Color("66a556"))
	var park_path := MeshInstance3D.new()
	park_path.name = "ParkDirtPath"
	var path_plane := PlaneMesh.new()
	path_plane.size = Vector2(42.0, 2.6)
	park_path.mesh = path_plane
	park_path.position = Vector3(-105.3, PARK_LOT_Y + 0.03, -6.75)
	park_path.material_override = STYLIZED_MATERIALS.create_painted_wall(Color("c4ab82"))
	add_child(park_path)
	_add_visual_box("ShopPromenadeWest", Vector3(54.0, 0.04, 6.5), Vector3(43.0, 0.035, -92.5), Color("b8b2a6"), "")
	_add_visual_box("ShopPromenadeEast", Vector3(22.0, 0.04, 6.5), Vector3(94.5, 0.035, -92.5), Color("b8b2a6"), "")
	_add_tree(_layout_position(Vector3(-86.0, 0.0, -10.0)))
	_add_tree(_layout_position(Vector3(-70.0, 0.0, -1.0)))
	_add_tree(_layout_position(Vector3(-79.0, 0.0, 4.0)))


func _build_north_landmarks() -> void:
	_build_river_channel()
	# The deck's top is 27 cm, more than 12 cm above roads and 63 cm above water.
	# Seven-metre ramps rise only 20 cm, keeping the player path below 10 degrees.
	_add_static_box("Bridge", Vector3(13.5, 0.12, 25.0), Vector3(0.0, BRIDGE_TOP_Y - 0.06, 118.8), Color("be865c"))
	var bridge_mesh := get_node_or_null("Bridge/Mesh") as MeshInstance3D
	if bridge_mesh != null:
		bridge_mesh.material_override = STYLIZED_MATERIALS.create_painted_wood(Color("be865c"))
	_add_bridge_approach("BridgeApproachSouth", Vector3(0.0, 0.12, 102.80), -1.64)
	_add_bridge_approach("BridgeApproachNorth", Vector3(0.0, 0.12, 134.80), 1.64)
	_add_static_box("BridgeAbutmentSouth", Vector3(14.1, 0.50, 1.30), Vector3(0.0, -0.14, 106.80), Color("9a958c"))
	_add_static_box("BridgeAbutmentNorth", Vector3(14.1, 0.50, 1.30), Vector3(0.0, -0.14, 130.80), Color("9a958c"))
	_add_static_box("BridgePierSouth", Vector3(12.4, 0.56, 0.95), Vector3(0.0, -0.17, 114.30), Color("8a867d"))
	_add_static_box("BridgePierNorth", Vector3(12.4, 0.56, 0.95), Vector3(0.0, -0.17, 123.30), Color("8a867d"))
	_add_bridge_railings(_layout_position(Vector3(0.0, BRIDGE_TOP_Y, 88.0)))
	_add_hill(_layout_position(Vector3(0.0, 0.0, 124.0)))
	var hill_tree_1 := _layout_position(Vector3(-21.0, 0.0, 124.0))
	_add_tree(Vector3(hill_tree_1.x, _hill_surface_y(hill_tree_1.z), hill_tree_1.z), 1.25)
	var hill_tree_2 := _layout_position(Vector3(12.0, 0.0, 132.0))
	_add_tree(Vector3(hill_tree_2.x, _hill_surface_y(hill_tree_2.z), hill_tree_2.z), 1.05)
	var hill_tree_3 := _layout_position(Vector3(20.0, 0.0, 119.0))
	_add_tree(Vector3(hill_tree_3.x, _hill_surface_y(hill_tree_3.z), hill_tree_3.z), 0.9)
	var hill_tree_4 := _layout_position(Vector3(-3.0, 0.0, 132.0))
	_add_tree(Vector3(hill_tree_4.x, _hill_surface_y(hill_tree_4.z), hill_tree_4.z), 0.92)
	# This sits on the gentle north half of Ura-yama rather than floating beyond
	# its crest, so the hill viewpoint can clearly identify a destination.
	var hill_bench_pos := _layout_position(Vector3(5.0, 0.0, 130.0))
	_add_prop("Bench", Vector3(5.0, _hill_surface_y(hill_bench_pos.z), 130.0), 180.0)


func _hill_surface_y(world_z: float) -> float:
	return 3.96 + 0.17365 * (world_z - 167.4)


func _add_house(label: String, builder_position: Vector3, size: Vector2, wall: Color, roof: Color, roof_style: HouseKit.RoofType, shutters: Color, y_rotation_degrees := 0.0) -> void:
	var house := HOUSE_KIT.instantiate() as HouseKit
	house.display_name = label
	house.footprint = size
	house.wall_color = wall
	house.roof_color = roof
	house.roof_type = roof_style
	house.shutter_color = shutters
	house.position = _layout_position(builder_position)
	house.rotation.y = deg_to_rad(y_rotation_degrees)
	house.set_meta("layout_role", "building")
	house.set_meta("layout_footprint", size)
	house.set_meta("door_faces_road", true)
	add_child(house)


func _add_building(label: String, builder_position: Vector3, size: Vector2, height: float, wall: Color, roof: Color, y_rotation_degrees := 0.0, style := GreyboxBuilding.BuildingStyle.STANDARD, sign_text := "") -> void:
	var building := GREYBOX_BUILDING.instantiate()
	building.display_name = label
	building.footprint = size
	building.building_height = height
	building.wall_color = wall
	building.roof_color = roof
	building.building_style = style
	building.shop_sign = sign_text if not sign_text.is_empty() else label
	building.position = _layout_position(builder_position)
	building.rotation.y = deg_to_rad(y_rotation_degrees)
	building.set_meta("layout_role", "building")
	building.set_meta("layout_footprint", size)
	building.set_meta("front_faces_main_street", label == "Elementary School" or style == GreyboxBuilding.BuildingStyle.SHOP)
	add_child(building)


func _add_school(builder_position: Vector3, y_rotation_degrees: float) -> void:
	var school := SCHOOL_KIT.instantiate() as SchoolKit
	school.display_name = "Elementary School"
	school.position = _layout_position(builder_position)
	school.rotation.y = deg_to_rad(y_rotation_degrees)
	school.set_meta("layout_role", "building")
	school.set_meta("layout_footprint", Vector2(40.0, 21.0))
	school.set_meta("front_faces_main_street", true)
	school.set_meta("identify_test", "elementary school")
	add_child(school)


func _add_prop(prop_type: String, builder_position: Vector3, y_rotation_degrees := 0.0) -> void:
	var prop := STREET_PROP.instantiate()
	prop.prop_type = prop_type
	prop.position = _layout_position(builder_position)
	prop.rotation.y = deg_to_rad(y_rotation_degrees)
	prop.set_meta("layout_role", "prop")
	prop.set_meta("layout_footprint", _prop_footprint(prop_type, y_rotation_degrees))
	add_child(prop)


func _add_static_box(node_name: String, size: Vector3, world_position: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = world_position
	add_child(body)
	_add_box_to(body, "Mesh", size, Vector3.ZERO, color)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(collider)


func _add_visual_box(node_name: String, size: Vector3, world_position: Vector3, color: Color, layout_role := "") -> void:
	var holder := Node3D.new()
	holder.name = node_name
	holder.position = world_position
	if not layout_role.is_empty():
		holder.set_meta("layout_role", layout_role)
		holder.set_meta("layout_footprint", Vector2(size.x, size.z))
	add_child(holder)
	if layout_role in ["road", "park", "lot", "river"]:
		_add_flat_surface_to(holder, size, color)
	else:
		_add_box_to(holder, "Mesh", size, Vector3.ZERO, color)


func _add_road_markings() -> void:
	# Ink-light line work sits at MARKING_Y above asphalt, never coplanar with it.
	_add_marking("MainStreetEdgeNorth", Vector3(310.0, 0.01, 0.18), Vector3(0.0, MARKING_Y, -36.30))
	_add_marking("MainStreetEdgeSouth", Vector3(310.0, 0.01, 0.18), Vector3(0.0, MARKING_Y, -50.10))
	_add_marking("ResidentialEdgeNorth", Vector3(297.0, 0.01, 0.18), Vector3(0.0, MARKING_Y, 36.60))
	_add_marking("ResidentialEdgeSouth", Vector3(297.0, 0.01, 0.18), Vector3(0.0, MARKING_Y, 25.50))
	for index in range(15):
		var dash_x := -140.0 + float(index) * 20.0
		if abs(dash_x - (-67.5)) < 9.0 or abs(dash_x) < 9.0 or abs(dash_x - 76.95) < 8.0:
			continue
		_add_marking("MainDash%d" % index, Vector3(6.5, 0.01, 0.18), Vector3(dash_x, MARKING_Y, -43.20))
	_add_zebra_crossing("SchoolCrossing", Vector3(-67.5, MARKING_Y, -43.20), true)
	_add_zebra_crossing("JunctionCrossing", Vector3(0.0, MARKING_Y, 20.50), false)
	_add_sidewalk("MainStreetSidewalk", Vector3(0.0, 0.11, -51.65), Vector3(310.0, 0.05, 1.70))
	_add_sidewalk("MainStreetKerbNorth", Vector3(0.0, 0.11, -35.55), Vector3(310.0, 0.05, 0.35))


func _add_marking(node_name: String, size: Vector3, position: Vector3) -> void:
	var marking := MeshInstance3D.new()
	marking.name = node_name
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(size.x, size.z)
	marking.mesh = mesh
	marking.material_override = STYLIZED_MATERIALS.create_toon_material(Color("f4ead1"))
	marking.position = position
	add_child(marking)


func _add_zebra_crossing(prefix: String, center: Vector3, across_z: bool) -> void:
	for index in range(7):
		var offset := -3.0 + index * 1.0
		var size := Vector3(0.52, 0.01, 4.6) if across_z else Vector3(4.6, 0.01, 0.52)
		var position := center + (Vector3(offset, 0.0, 0.0) if across_z else Vector3(0.0, 0.0, offset))
		_add_marking("%sStripe%d" % [prefix, index], size, position)


func _add_sidewalk(node_name: String, position: Vector3, size: Vector3) -> void:
	_add_visual_box(node_name, size, position, Color("c7c3b6"), "")


func _add_box_to(parent: Node, node_name: String, size: Vector3, local_position: Vector3, color: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.material_override = STYLIZED_MATERIALS.create_toon_material(color)
	mesh_instance.position = local_position
	parent.add_child(mesh_instance)
	return mesh_instance


func _add_flat_surface_to(parent: Node, size: Vector3, color: Color) -> void:
	# These are painted ground surfaces, not raised blocks. A PlaneMesh has no
	# thin vertical rim for the post-process outline to turn into dashed ink.
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "Mesh"
	var plane := PlaneMesh.new()
	plane.size = Vector2(size.x, size.z)
	mesh_instance.mesh = plane
	mesh_instance.position.y = size.y * 0.5
	mesh_instance.material_override = STYLIZED_MATERIALS.create_toon_material(color)
	parent.add_child(mesh_instance)


func _add_pipe(world_position: Vector3, pipe_name := "ConcretePipe") -> void:
	var body := StaticBody3D.new()
	body.name = pipe_name
	body.position = world_position
	body.set_meta("layout_role", "prop")
	body.set_meta("layout_footprint", Vector2(3.0, 1.9))
	body.set_meta("pipe_diameter", 1.9)
	add_child(body)

	var pipe := MeshInstance3D.new()
	pipe.name = "Mesh"
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.95
	cylinder.bottom_radius = 0.95
	cylinder.height = 3.0
	cylinder.radial_segments = 16
	pipe.mesh = cylinder
	pipe.rotation.z = deg_to_rad(90.0)
	pipe.material_override = STYLIZED_MATERIALS.create_toon_material(PIPE)
	body.add_child(pipe)

	var collider := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.95
	shape.height = 3.0
	collider.shape = shape
	collider.rotation.z = deg_to_rad(90.0)
	body.add_child(collider)


func _build_open_lot() -> void:
	var lot_center := _layout_position(Vector3(77.0, 0.0, 42.0))
	# Pipe axes run east-west; their circular ends form the classic two-below,
	# one-above stack. A 3 cm air gap prevents numerical contact flicker.
	_add_pipe(lot_center + Vector3(0.0, 0.95, -0.98), "ConcretePipeBottomLeft")
	_add_pipe(lot_center + Vector3(0.0, 0.95, 0.98), "ConcretePipeBottomRight")
	_add_pipe(lot_center + Vector3(0.0, 2.62, 0.0), "ConcretePipeTop")
	var details := StaticBody3D.new()
	details.name = "OpenLotDetails"
	details.position = lot_center
	add_child(details)
	_add_box_to(details, "LotFenceBack", Vector3(13.0, 0.75, 0.14), Vector3(0.0, 0.375, 8.8), Color("8b8173"))
	_add_collision_box_to(details, Vector3(13.0, 0.75, 0.14), Vector3(0.0, 0.375, 8.8))
	_add_box_to(details, "LotFenceEast", Vector3(0.14, 0.75, 8.5), Vector3(12.5, 0.375, 4.55), Color("8b8173"))
	_add_collision_box_to(details, Vector3(0.14, 0.75, 8.5), Vector3(12.5, 0.375, 4.55))
	_add_box_to(details, "LotSignPost", Vector3(0.18, 1.5, 0.18), Vector3(-11.4, 0.75, 7.5), Color("76533a"))
	_add_collision_box_to(details, Vector3(0.18, 1.5, 0.18), Vector3(-11.4, 0.75, 7.5))
	_add_box_to(details, "LotSignBoard", Vector3(2.25, 0.72, 0.10), Vector3(-11.4, 1.45, 7.36), Color("e7d59a"))
	_add_collision_box_to(details, Vector3(2.25, 0.72, 0.10), Vector3(-11.4, 1.45, 7.36))
	var lot_grass := MeshInstance3D.new()
	lot_grass.name = "LotGrassPatch"
	var lot_grass_plane := PlaneMesh.new()
	lot_grass_plane.size = Vector2(3.8, 2.4)
	lot_grass.mesh = lot_grass_plane
	lot_grass.position = Vector3(0.0, PARK_LOT_Y + 0.03, 0.0)
	lot_grass.material_override = STYLIZED_MATERIALS.create_painted_grass(Color("6fa550"))
	details.add_child(lot_grass)
	var sign := Label3D.new()
	sign.name = "OpenLotSign"
	sign.text = "OPEN LOT"
	sign.font_size = 36
	sign.outline_size = 5
	sign.pixel_size = 0.006
	sign.modulate = Color("4e4034")
	sign.position = Vector3(-11.4, 1.45, 7.27)
	sign.rotation.y = PI
	details.add_child(sign)


func _build_m4_dressing() -> void:
	_add_grass_tufts()
	_add_flower_bed("ParkFlowers", _layout_position(Vector3(-77.0, 0.0, -13.0)), Vector2(9.0, 1.9), PARK_LOT_Y + 0.03)
	_add_flower_bed("SchoolFlowers", _layout_position(Vector3(-48.0, 0.0, -63.0)), Vector2(7.0, 1.5), GROUND_TOP_Y + 0.035)
	_add_hedge("ParkHedge", _layout_position(Vector3(-93.5, 0.0, -4.0)), Vector3(0.8, 1.0, 24.0))
	_add_hedge("SchoolHedge", _layout_position(Vector3(-56.5, 0.0, -67.0)), Vector3(0.8, 1.0, 11.0))
	_add_river_banks()
	_add_playground()
	_add_main_street_trees()


func _add_grass_tufts() -> void:
	# A single shared blade mesh is placed through a MultiMesh, avoiding a
	# per-tuft draw call while breaking up the empty lawn in reviewed views.
	var tufts := MultiMeshInstance3D.new()
	tufts.name = "GrassTufts"
	var blade := BoxMesh.new()
	blade.size = Vector3(0.075, 0.48, 0.018)
	blade.material = STYLIZED_MATERIALS.create_toon_material(Color("71a957"))
	var multi_mesh := MultiMesh.new()
	multi_mesh.transform_format = MultiMesh.TRANSFORM_3D
	multi_mesh.instance_count = 150
	multi_mesh.mesh = blade
	for index in multi_mesh.instance_count:
		var x := -118.0 + float((index * 37) % 236)
		var z := -15.0 + float((index * 53) % 188)
		# Keep this sampling out of every road and the river corridor.
		if abs(z + 32.0) < 7.5 or abs(z - 23.0) < 6.0 or abs(x) < 7.0 or abs(z - 118.8) < 14.0:
			z += 16.0
		var transform := Transform3D(Basis(Vector3.UP, deg_to_rad(float(index * 29 % 90))), Vector3(x, 0.25, z))
		multi_mesh.set_instance_transform(index, transform)
	tufts.multimesh = multi_mesh
	add_child(tufts)


func _add_flower_bed(node_name: String, position: Vector3, size: Vector2, base_y := 0.035) -> void:
	var bed := Node3D.new()
	bed.name = node_name
	bed.position = position
	add_child(bed)
	var soil := MeshInstance3D.new()
	soil.name = "Mesh"
	var soil_plane := PlaneMesh.new()
	soil_plane.size = size
	soil.mesh = soil_plane
	soil.position.y = base_y
	soil.material_override = STYLIZED_MATERIALS.create_toon_material(Color("5e8744"))
	bed.add_child(soil)
	for index in 9:
		var flower := MeshInstance3D.new()
		flower.name = "Flower%d" % index
		var mesh := SphereMesh.new()
		mesh.radius = 0.16
		mesh.height = 0.28
		flower.mesh = mesh
		flower.material_override = STYLIZED_MATERIALS.create_toon_material(Color("f2d36b") if index % 2 == 0 else Color("f28faf"))
		flower.position = Vector3(-size.x * 0.38 + float(index % 5) * size.x * 0.19, base_y + 0.18, -size.y * 0.24 + float(index / 5) * size.y * 0.48)
		bed.add_child(flower)


func _add_hedge(node_name: String, position: Vector3, size: Vector3) -> void:
	var hedge_body := StaticBody3D.new()
	hedge_body.name = node_name
	hedge_body.position = position + Vector3(0.0, size.y * 0.5, 0.0)
	add_child(hedge_body)
	var hedge := MeshInstance3D.new()
	hedge.name = "Mesh"
	var mesh := BoxMesh.new()
	mesh.size = size
	hedge.mesh = mesh
	hedge.material_override = STYLIZED_MATERIALS.create_toon_material(Color("46844e"))
	hedge_body.add_child(hedge)
	_add_collision_box_to(hedge_body, size, Vector3.ZERO)


func _add_playground() -> void:
	var playground := StaticBody3D.new()
	playground.name = "Playground"
	playground.position = _layout_position(Vector3(-72.0, 0.0, 4.0))
	playground.set_meta("identify_test", "playground")
	add_child(playground)
	_add_box_to(playground, "SwingTop", Vector3(4.6, 0.18, 0.22), Vector3(0.0, 3.39, 0.0), Color("7a8790"))
	for side in [-1.0, 1.0]:
		_add_box_to(playground, "SwingLeg%d" % side, Vector3(0.16, 3.30, 0.16), Vector3(side * 2.0, 1.65, 0.0), Color("7a8790"))
		_add_collision_box_to(playground, Vector3(0.24, 3.30, 0.24), Vector3(side * 2.0, 1.65, 0.0))
	for side in [-0.7, 0.7]:
		_add_line_segment(playground, "SwingChain%d" % int(side * 10.0), Vector3(side, 3.28, 0.0), Vector3(side, 0.80, 0.0), 0.025, Color("4f5860"))
		_add_box_to(playground, "SwingSeat%d" % int(side * 10.0), Vector3(0.62, 0.08, 0.26), Vector3(side, 0.74, 0.0), Color("a56d45"))
	_add_box_to(playground, "SlideLadder", Vector3(0.65, 2.15, 0.55), Vector3(5.2, 1.16, 1.45), Color("eaa65e"))
	var slide_run := _add_box_to(playground, "SlideRun", Vector3(0.76, 0.10, 3.40), Vector3(5.2, 1.15, -0.15), Color("e77970"))
	slide_run.rotation.x = deg_to_rad(-32.0)
	_add_collision_box_to(playground, Vector3(0.9, 2.5, 3.9), Vector3(5.2, 1.25, 0.0))


func _add_main_street_trees() -> void:
	for index in range(5):
		var x := -98.0 + float(index) * 27.0
		_add_tree(_layout_position(Vector3(x, 0.0, -43.5)), 0.72)


func _add_power_lines(points: Array[Vector3]) -> void:
	var lines := Node3D.new()
	lines.name = "PowerLines"
	lines.set_meta("identify_test", "power lines")
	lines.set_meta("attachment_points", points)
	var endpoints: Array[Vector3] = []
	add_child(lines)
	for line_index in 3:
		var z_offset := (float(line_index) - 1.0) * 0.14
		var polyline: Array[Vector3] = []
		for point_index in range(points.size() - 1):
			var start := points[point_index] + Vector3(0.0, 0.0, z_offset)
			var end := points[point_index + 1] + Vector3(0.0, 0.0, z_offset)
			endpoints.append(start)
			endpoints.append(end)
			for segment in 6:
				var t0 := float(segment) / 6.0
				var a := start.lerp(end, t0) + Vector3(0.0, -1.05 * 4.0 * t0 * (1.0 - t0), 0.0)
				polyline.append(a)
			if point_index == points.size() - 2:
				polyline.append(end)
		_add_wire_mesh(lines, "Wire%d" % line_index, polyline, 0.055, Color("3e4148"))
	lines.set_meta("wire_endpoints", endpoints)


func _add_wire_mesh(parent: Node3D, node_name: String, polyline: Array[Vector3], radius: float, color: Color) -> void:
	if polyline.size() < 2:
		return
	var rings: Array = []
	var ring_segments := 6
	for i in range(polyline.size()):
		var t: Vector3
		if i == 0:
			t = (polyline[1] - polyline[0]).normalized()
		elif i == polyline.size() - 1:
			t = (polyline[i] - polyline[i - 1]).normalized()
		else:
			t = ((polyline[i + 1] - polyline[i]).normalized() + (polyline[i] - polyline[i - 1]).normalized()).normalized()
		var side := t.cross(Vector3.UP).normalized()
		var up := side.cross(t).normalized()
		var ring: Array[Vector3] = []
		for s in range(ring_segments):
			var angle := deg_to_rad(float(s) * 360.0 / float(ring_segments))
			ring.append(polyline[i] + (side * cos(angle) + up * sin(angle)) * radius)
		rings.append(ring)

	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(rings.size() - 1):
		var r0: Array[Vector3] = rings[i]
		var r1: Array[Vector3] = rings[i + 1]
		for s in range(ring_segments):
			var s_next := (s + 1) % ring_segments
			var a0 := r0[s]
			var a1 := r0[s_next]
			var b0 := r1[s]
			var b1 := r1[s_next]
			for tri in [[a0, a1, b1], [a0, b1, b0]]:
				var v0: Vector3 = tri[0]
				var v1: Vector3 = tri[1]
				var v2: Vector3 = tri[2]
				var normal := (v2 - v0).cross(v1 - v0).normalized()
				for v in tri:
					surface.set_normal(normal)
					surface.add_vertex(v)
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.mesh = surface.commit()
	mesh_instance.material_override = STYLIZED_MATERIALS.create_toon_material(color)
	parent.add_child(mesh_instance)


func _add_line_segment(parent: Node3D, node_name: String, start: Vector3, end: Vector3, radius: float, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = start.distance_to(end)
	mesh.radial_segments = 6
	mesh_instance.mesh = mesh
	mesh_instance.material_override = STYLIZED_MATERIALS.create_toon_material(color)
	mesh_instance.position = (start + end) * 0.5
	parent.add_child(mesh_instance)
	mesh_instance.look_at(end, Vector3.UP)
	mesh_instance.rotate_object_local(Vector3.RIGHT, deg_to_rad(90.0))


func _add_river_banks() -> void:
	# Kept as a compatibility hook for older scene data; M5 now builds banks in
	# _build_river_channel before dressing is applied.
	pass


func _build_river_channel() -> void:
	var center := _layout_position(Vector3(0.0, 0.0, 88.0))
	var channel_width := 24.3
	_add_static_box("Riverbed", Vector3(405.0, 0.10, 19.2), center + Vector3(0.0, RIVERBED_TOP_Y - 0.05, 0.0), Color("7c8f70"))
	var water := Node3D.new()
	water.name = "River"
	water.position = center + Vector3(0.0, WATER_Y, 0.0)
	water.set_meta("layout_role", "river")
	water.set_meta("layout_footprint", Vector2(405.0, 20.2))
	add_child(water)
	_add_flat_surface_to(water, Vector3(405.0, 0.01, 20.2), WATER)
	for side in [-1.0, 1.0]:
		var bank_name := "RiverBankSouth" if side < 0.0 else "RiverBankNorth"
		_add_river_bank(bank_name, center + Vector3(0.0, -0.20, side * (channel_width * 0.5 - 0.75)), side)


func _add_river_bank(node_name: String, position: Vector3, side: float) -> void:
	var bank := StaticBody3D.new()
	bank.name = node_name
	bank.position = position
	add_child(bank)
	var mesh := BoxMesh.new()
	mesh.size = Vector3(405.0, 0.10, 1.55)
	var visible := MeshInstance3D.new()
	visible.name = "Mesh"
	visible.mesh = mesh
	visible.material_override = STYLIZED_MATERIALS.create_painted_grass(Color("719d5f"))
	visible.rotation.x = -side * deg_to_rad(15.0)
	bank.add_child(visible)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = mesh.size
	collider.shape = shape
	collider.rotation.x = -side * deg_to_rad(15.0)
	bank.add_child(collider)


func _add_bridge_approach(node_name: String, world_position: Vector3, angle: float) -> void:
	var approach := StaticBody3D.new()
	approach.name = node_name
	approach.position = world_position
	add_child(approach)
	var mesh := BoxMesh.new()
	mesh.size = Vector3(13.5, 0.10, 7.0)
	var visible := MeshInstance3D.new()
	visible.name = "Mesh"
	visible.mesh = mesh
	visible.material_override = STYLIZED_MATERIALS.create_painted_asphalt(ROAD)
	visible.rotation.x = deg_to_rad(angle)
	approach.add_child(visible)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = mesh.size
	collider.shape = shape
	collider.rotation.x = deg_to_rad(angle)
	approach.add_child(collider)


func _add_bridge_railings(_center: Vector3) -> void:
	var bridge := get_node_or_null("Bridge") as StaticBody3D
	if bridge == null:
		return
	for side in [-1.0, 1.0]:
		_add_box_to(bridge, "RailingTop%d" % side, Vector3(0.24, 0.18, 24.6), Vector3(side * 6.35, 1.05, 0.0), Color("6b7478"))
		_add_collision_box_to(bridge, Vector3(0.26, 1.10, 24.6), Vector3(side * 6.35, 0.58, 0.0))
		for z in [-10.0, -3.3, 3.3, 10.0]:
			_add_box_to(bridge, "RailingPost%d_%d" % [side, int(z * 10.0)], Vector3(0.20, 0.84, 0.20), Vector3(side * 6.35, 0.51, z), Color("6b7478"))


func _add_collision_box_to(parent: Node, size: Vector3, position: Vector3) -> void:
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	collider.position = position
	parent.add_child(collider)


func _add_tree(world_position: Vector3, scale_multiplier := 1.0) -> void:
	var tree := StaticBody3D.new()
	tree.name = "CherryTree"
	tree.set_meta("vegetation_kind", "cherry_tree")
	tree.position = world_position
	tree.scale = Vector3.ONE * scale_multiplier
	add_child(tree)
	# A slightly bent, thicker trunk and overlapping canopy blobs avoid the old
	# lollipop silhouette while staying light enough for the whole neighbourhood.
	_add_cylinder_to(tree, "TrunkLower", 0.34, 2.9, Vector3(-0.10, 1.45, 0.0), Color("76533a"), Vector3(0.0, 0.0, deg_to_rad(-4.0)))
	_add_cylinder_to(tree, "TrunkUpper", 0.25, 2.5, Vector3(0.20, 3.85, 0.04), Color("76533a"), Vector3(0.0, 0.0, deg_to_rad(9.0)))
	var trunk_collider := CollisionShape3D.new()
	var trunk_shape := CylinderShape3D.new()
	trunk_shape.radius = 0.36
	trunk_shape.height = 5.4
	trunk_collider.shape = trunk_shape
	trunk_collider.position = Vector3(0.0, 2.7, 0.0)
	tree.add_child(trunk_collider)
	for index in 5:
		var canopy := MeshInstance3D.new()
		canopy.name = "BlossomBlob%d" % index
		var sphere := SphereMesh.new()
		sphere.radius = 1.75 + float(index % 2) * 0.18
		sphere.height = 2.8
		canopy.mesh = sphere
		var blob_positions := [Vector3(-1.35, 5.8, -0.35), Vector3(0.20, 6.35, -0.45), Vector3(1.42, 5.75, 0.25), Vector3(-0.40, 7.12, 0.62), Vector3(0.82, 6.78, 1.05)]
		canopy.position = blob_positions[index]
		canopy.material_override = STYLIZED_MATERIALS.create_toon_material(Color("f39fbe"))
		tree.add_child(canopy)


func _add_cylinder_to(parent: Node, node_name: String, radius: float, height: float, position: Vector3, color: Color, rotation := Vector3.ZERO) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.86
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 10
	mesh_instance.mesh = mesh
	mesh_instance.material_override = STYLIZED_MATERIALS.create_toon_material(color)
	mesh_instance.position = position
	mesh_instance.rotation = rotation
	parent.add_child(mesh_instance)


func _add_hill(world_position: Vector3) -> void:
	var hill := StaticBody3D.new()
	hill.name = "UraYamaHill"
	hill.position = world_position
	add_child(hill)

	# A thin 10-degree ramp gives render and physics the identical walkable top
	# plane. It replaces the former convex shape whose side hull trapped bodies.
	var ramp_rotation := deg_to_rad(-10.0)
	var ramp_size := Vector3(76.0, 0.45, 46.0)
	# Sink the ramp thickness into the ground at its south edge so a capsule has
	# no vertical lip before the 10-degree climb begins.
	var ramp_center := Vector3(0.0, 3.77, 0.0)
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "Mesh"
	var mesh := BoxMesh.new()
	mesh.size = ramp_size
	mesh_instance.mesh = mesh
	mesh_instance.position = ramp_center
	mesh_instance.rotation.x = ramp_rotation
	mesh_instance.material_override = STYLIZED_MATERIALS.create_painted_grass(Color("6baa62"))
	hill.add_child(mesh_instance)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = ramp_size
	collider.shape = shape
	collider.position = ramp_center
	collider.rotation.x = ramp_rotation
	hill.add_child(collider)

	# Solid triangular prism wedge underneath the ramp so no open gap or daylight
	# shows beneath Ura-yama from street level.
	var skirt := MeshInstance3D.new()
	skirt.name = "HillSkirt"
	var hx := 37.75
	var y0 := 0.03
	var y_top := 7.25
	var z_south := -19.5
	var z_north := 22.2
	var sw := Vector3(-hx, y0, z_south)
	var se := Vector3(hx, y0, z_south)
	var nw := Vector3(-hx, y0, z_north)
	var ne := Vector3(hx, y0, z_north)
	var tw := Vector3(-hx, y_top, z_north)
	var te := Vector3(hx, y_top, z_north)
	var skirt_triangles := [
		[sw, tw, nw],
		[se, ne, te],
		[nw, te, ne],
		[nw, tw, te],
		[sw, te, tw],
		[sw, se, te],
		[sw, ne, se],
		[sw, nw, ne],
	]
	var skirt_surface := SurfaceTool.new()
	skirt_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for triangle in skirt_triangles:
		var v0: Vector3 = triangle[0]
		var v1: Vector3 = triangle[1]
		var v2: Vector3 = triangle[2]
		var normal := (v2 - v0).cross(v1 - v0).normalized()
		for vertex in triangle:
			skirt_surface.set_normal(normal)
			skirt_surface.add_vertex(vertex)
	skirt.mesh = skirt_surface.commit()
	skirt.material_override = STYLIZED_MATERIALS.create_painted_grass(Color("629e5a"))
	hill.add_child(skirt)


func _layout_position(builder_position: Vector3) -> Vector3:
	return Vector3(builder_position.x * layout_scale, builder_position.y, builder_position.z * layout_scale)


func _layout_surface_size(builder_size: Vector3) -> Vector3:
	return Vector3(builder_size.x * layout_scale, builder_size.y, builder_size.z * layout_scale)


func _prop_footprint(prop_type: String, y_rotation_degrees: float) -> Vector2:
	var footprint := Vector2(0.5, 0.5)
	match prop_type:
		"UtilityPole":
			footprint = Vector2(0.44, 0.44)
		"StreetLamp":
			footprint = Vector2(0.4, 0.4)
		"Bench":
			footprint = Vector2(2.6, 0.7)
		"VendingMachine":
			footprint = Vector2(1.38, 0.86)
		"Mailbox":
			footprint = Vector2(0.62, 0.36)
		"Bicycle":
			footprint = Vector2(1.55, 0.24)
		"StreetBin", "PottedPlant":
			footprint = Vector2(0.8, 0.8)
		"StreetSign":
			footprint = Vector2(0.92, 0.14)
	var half_turn_rotation := fposmod(abs(y_rotation_degrees), 180.0)
	if is_equal_approx(half_turn_rotation, 90.0):
		return Vector2(footprint.y, footprint.x)
	return footprint


func _build_characters() -> void:
	var doraemon := DORAEMON_CHARACTER.instantiate() as DoraemonCharacter
	doraemon.name = "Doraemon"
	doraemon.position = Vector3(-54.8, 0.0, -25.8)
	doraemon.rotation.y = 0.0
	doraemon.set_meta("layout_role", "prop")
	doraemon.set_meta("layout_footprint", Vector2(0.8, 0.8))
	add_child(doraemon)

	_add_friend_npc("Shizuka", Vector3(-27.0, 0.0, 19.8), 180.0)
	_add_friend_npc("Gian", _layout_position(Vector3(77.0, 0.0, 42.0)) + Vector3(-2.2, PARK_LOT_Y, -2.0), -16.0)
	_add_friend_npc("Suneo", _layout_position(Vector3(77.0, 0.0, 42.0)) + Vector3(2.2, PARK_LOT_Y, -1.8), 24.0)
	var concert_mic_stand := QUEST_ITEM_PROP.new()
	concert_mic_stand.name = "ConcertMicStand"
	concert_mic_stand.item_kind = "ConcertMic"
	concert_mic_stand.position = _layout_position(Vector3(77.0, 0.0, 42.0)) + Vector3(-3.35, PARK_LOT_Y, -2.0)
	concert_mic_stand.rotation.y = deg_to_rad(-16.0)
	concert_mic_stand.set_meta("layout_role", "prop")
	concert_mic_stand.set_meta("layout_footprint", Vector2(0.86, 0.66))
	add_child(concert_mic_stand)
	_add_friend_npc("Kenichi", Vector3(-62.1, 0.0, 49.0), 0.0)
	_add_friend_npc("Shinzo", Vector3(-63.35, 0.0, 49.15), -24.0)
	_add_friend_npc("Hattori", Vector3(-62.1, 9.172, 56.7), 0.0)
	_add_friend_npc("Perman", Vector3(-22.95, 0.0, 51.5), 0.0)
	_add_friend_npc("Pako", Vector3(-21.35, 0.0, 51.5), 20.0)
	_add_friend_npc("Booby", Vector3(-24.45, 0.0, 51.5), -20.0)
	_add_friend_npc("Kemumaki", Vector3(-97.5, PARK_LOT_Y, -6.5), -145.0)
	var kagechiyo := STRAY_CAT.instantiate() as StrayCat
	kagechiyo.name = "Kagechiyo"
	kagechiyo.cat_name = "Kagechiyo"
	kagechiyo.is_quest_cat = false
	kagechiyo.primary_color = Color("26242b")
	kagechiyo.spot_color = Color("f7f2e6")
	kagechiyo.ear_alt_color = Color("d93b38")
	kagechiyo.custom_dialogue = "Nyaa-hehe! I'm Kagechiyo, Kemumaki-sama's Koga ninja cat! Don't tell Shishimaru I'm in Cherry Blossom Park!"
	kagechiyo.position = Vector3(-98.35, PARK_LOT_Y, -6.15)
	kagechiyo.rotation.y = deg_to_rad(-130.0)
	kagechiyo.set_meta("layout_role", "prop")
	kagechiyo.set_meta("layout_footprint", Vector2(0.5, 0.7))
	add_child(kagechiyo)

	var park_lantern_stand := LIVED_IN_PROP.new()
	park_lantern_stand.name = "ParkLanternStand"
	park_lantern_stand.prop_kind = "FestivalLanternStand"
	park_lantern_stand.position = Vector3(-99.4, PARK_LOT_Y, -6.8)
	park_lantern_stand.rotation.y = deg_to_rad(-135.0)
	park_lantern_stand.set_meta("layout_role", "prop")
	park_lantern_stand.set_meta("layout_footprint", Vector2(1.4, 0.5))
	add_child(park_lantern_stand)

	var park_picnic_mat := LIVED_IN_PROP.new()
	park_picnic_mat.name = "ParkPicnicMat"
	park_picnic_mat.prop_kind = "HanamiPicnicMat"
	park_picnic_mat.position = Vector3(-96.8, PARK_LOT_Y, -9.6)
	park_picnic_mat.rotation.y = deg_to_rad(-25.0)
	park_picnic_mat.set_meta("layout_role", "prop")
	park_picnic_mat.set_meta("layout_footprint", Vector2(1.8, 1.4))
	add_child(park_picnic_mat)

	var school_node := get_node_or_null("ElementarySchool") as Node3D
	var west_wing_roof := school_node.get_node_or_null("WestWingRoof") as MeshInstance3D if school_node != null else null
	var west_wing := school_node.get_node_or_null("WestWing") as MeshInstance3D if school_node != null else null
	var wing_surface := west_wing_roof if west_wing_roof != null else west_wing
	var wing_roof_y := 8.58
	var wing_center := Vector3(-33.95, 0.0, -97.27)
	if wing_surface != null and wing_surface.mesh is BoxMesh:
		wing_center = wing_surface.global_position
		wing_roof_y = wing_surface.global_position.y + (wing_surface.mesh as BoxMesh).size.y * 0.5
	var perman_badge_pedestal := QUEST_ITEM_PROP.new()
	perman_badge_pedestal.name = "PermanBadgePedestal"
	perman_badge_pedestal.item_kind = "PermanBadge"
	perman_badge_pedestal.position = Vector3(wing_center.x, wing_roof_y, wing_center.z)
	perman_badge_pedestal.set_meta("layout_role", "prop")
	perman_badge_pedestal.set_meta("layout_footprint", Vector2(0.65, 0.65))
	add_child(perman_badge_pedestal)

	var shishimaru := NINJA_DOG.new()
	shishimaru.name = "Shishimaru"
	shishimaru.position = Vector3(-60.7, 0.0, 49.3)
	shishimaru.rotation.y = deg_to_rad(-18.0)
	shishimaru.set_meta("layout_role", "prop")
	shishimaru.set_meta("layout_footprint", Vector2(0.55, 0.70))
	add_child(shishimaru)

	var lost_cat := STRAY_CAT.instantiate() as StrayCat
	lost_cat.name = "LostCat"
	lost_cat.position = lost_cat.initial_position
	lost_cat.rotation.y = deg_to_rad(lost_cat.initial_yaw_degrees)
	lost_cat.set_meta("layout_role", "prop")
	lost_cat.set_meta("layout_footprint", Vector2(0.5, 0.7))
	add_child(lost_cat)

	var dorayaki_stand := DORAYAKI_STAND.new()
	dorayaki_stand.name = "DorayakiStand"
	dorayaki_stand.position = Vector3(29.2, 0.055, -94.2)
	dorayaki_stand.set_meta("layout_role", "prop")
	dorayaki_stand.set_meta("layout_footprint", Vector2(0.8, 0.6))
	add_child(dorayaki_stand)

	var chikuwa_stand := QUEST_ITEM_PROP.new()
	chikuwa_stand.name = "ChikuwaStand"
	chikuwa_stand.item_kind = "Chikuwa"
	chikuwa_stand.position = Vector3(96.8, 0.055, -94.2)
	chikuwa_stand.set_meta("layout_role", "prop")
	chikuwa_stand.set_meta("layout_footprint", Vector2(0.76, 0.56))
	add_child(chikuwa_stand)

	var homework_stand := QUEST_ITEM_PROP.new()
	homework_stand.name = "HomeworkStand"
	homework_stand.item_kind = "HomeworkNotebook"
	homework_stand.position = Vector3(50.8, 0.055, -94.2)
	homework_stand.set_meta("layout_role", "prop")
	homework_stand.set_meta("layout_footprint", Vector2(0.72, 0.52))
	add_child(homework_stand)

	var hanami_basket_stand := QUEST_ITEM_PROP.new()
	hanami_basket_stand.name = "HanamiBasketStand"
	hanami_basket_stand.item_kind = "HanamiBasket"
	hanami_basket_stand.position = Vector3(38.5, 0.055, -94.2)
	hanami_basket_stand.set_meta("layout_role", "prop")
	hanami_basket_stand.set_meta("layout_footprint", Vector2(0.72, 0.52))
	add_child(hanami_basket_stand)

	var sheet_music_stand := QUEST_ITEM_PROP.new()
	sheet_music_stand.name = "SheetMusicStand"
	sheet_music_stand.item_kind = "SheetMusic"
	sheet_music_stand.position = Vector3(-101.5, PARK_LOT_Y, -4.2)
	sheet_music_stand.rotation.y = deg_to_rad(-20.0)
	sheet_music_stand.set_meta("layout_role", "prop")
	sheet_music_stand.set_meta("layout_footprint", Vector2(0.65, 0.55))
	add_child(sheet_music_stand)

	var scroll_pos := _layout_position(Vector3(8.2, 0.0, 130.0))
	var ninja_scroll_pedestal := QUEST_ITEM_PROP.new()
	ninja_scroll_pedestal.name = "NinjaScrollPedestal"
	ninja_scroll_pedestal.item_kind = "NinjaScroll"
	ninja_scroll_pedestal.position = Vector3(scroll_pos.x, _hill_surface_y(scroll_pos.z), scroll_pos.z)
	ninja_scroll_pedestal.set_meta("layout_role", "prop")
	ninja_scroll_pedestal.set_meta("layout_footprint", Vector2(0.7, 0.7))
	add_child(ninja_scroll_pedestal)

	var hill_ninja_target := LIVED_IN_PROP.new()
	hill_ninja_target.name = "HillNinjaTarget"
	hill_ninja_target.prop_kind = "NinjaTrainingTarget"
	var target_z := 175.5
	hill_ninja_target.position = Vector3(12.35, _hill_surface_y(target_z), target_z)
	hill_ninja_target.rotation.y = deg_to_rad(-18.0)
	hill_ninja_target.set_meta("layout_role", "prop")
	hill_ninja_target.set_meta("layout_footprint", Vector2(0.84, 0.36))
	add_child(hill_ninja_target)

	var suneo_car := LIVED_IN_PROP.new()
	suneo_car.name = "SuneoFancyCar"
	suneo_car.prop_kind = "FancyCar"
	suneo_car.position = Vector3(58.05, 0.0, -28.0)
	suneo_car.rotation.y = deg_to_rad(90.0)
	suneo_car.set_meta("layout_role", "prop")
	suneo_car.set_meta("layout_footprint", Vector2(3.44, 1.76))
	add_child(suneo_car)

	var rc_plane_stand := QUEST_ITEM_PROP.new()
	rc_plane_stand.name = "RCPlaneStand"
	rc_plane_stand.item_kind = "RCPlane"
	rc_plane_stand.position = Vector3(60.35, 0.0, -27.2)
	rc_plane_stand.rotation.y = deg_to_rad(-35.0)
	rc_plane_stand.set_meta("layout_role", "prop")
	rc_plane_stand.set_meta("layout_footprint", Vector2(0.68, 0.56))
	add_child(rc_plane_stand)

	var nobita_laundry := LIVED_IN_PROP.new()
	nobita_laundry.name = "NobitaLaundry"
	nobita_laundry.prop_kind = "LaundryPole"
	nobita_laundry.position = Vector3(-65.8, 0.0, -17.55)
	nobita_laundry.rotation.y = deg_to_rad(25.0)
	nobita_laundry.set_meta("layout_role", "prop")
	nobita_laundry.set_meta("layout_footprint", Vector2(2.4, 0.5))
	add_child(nobita_laundry)

	var shizuka_laundry := LIVED_IN_PROP.new()
	shizuka_laundry.name = "ShizukaLaundry"
	shizuka_laundry.prop_kind = "LaundryPole"
	shizuka_laundry.position = Vector3(-35.2, 0.0, 12.15)
	shizuka_laundry.rotation.y = deg_to_rad(-15.0)
	shizuka_laundry.set_meta("layout_role", "prop")
	shizuka_laundry.set_meta("layout_footprint", Vector2(2.4, 0.5))
	add_child(shizuka_laundry)

	var pipe_cat := STRAY_CAT.instantiate() as StrayCat
	pipe_cat.name = "PipeCat"
	pipe_cat.cat_name = "Kuro"
	pipe_cat.is_quest_cat = false
	pipe_cat.primary_color = Color("2e2b33")
	pipe_cat.spot_color = Color("f7f2e6")
	pipe_cat.ear_alt_color = Color("2e2b33")
	pipe_cat.position = _layout_position(Vector3(77.0, 0.0, 42.0)) + Vector3(-0.45, 3.55, 0.0)
	pipe_cat.rotation.y = deg_to_rad(15.0)
	pipe_cat.set_meta("layout_role", "prop")
	pipe_cat.set_meta("layout_footprint", Vector2(0.5, 0.7))
	add_child(pipe_cat)


func _build_sky_birds() -> void:
	var sky_birds := SKY_BIRDS.new()
	sky_birds.name = "SkyBirds"
	add_child(sky_birds)


func _build_sakura_petal_drift() -> void:
	var sakura := SAKURA_PETAL_DRIFT.new()
	sakura.name = "SakuraPetalDrift"
	add_child(sakura)


func _build_audio() -> void:
	var audio := NEIGHBORHOOD_AUDIO.new()
	audio.name = "NeighborhoodAudio"
	add_child(audio)


func _add_friend_npc(npc_name: String, world_pos: Vector3, yaw_degrees: float) -> void:
	var npc := FRIEND_NPC.new()
	npc.name = npc_name
	npc.position = world_pos
	npc.rotation.y = deg_to_rad(yaw_degrees)
	npc.set_meta("layout_role", "prop")
	npc.set_meta("layout_footprint", Vector2(0.8, 0.8))

	var chibi := CHIBI_CHARACTER.instantiate() as ChibiCharacter
	chibi.name = "CharacterVisual"
	chibi.apply_preset(npc_name)
	npc.add_child(chibi)

	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.70 * chibi.body_scale
	collider.shape = capsule
	collider.position = Vector3(0.0, 0.85 * chibi.body_scale, 0.0)
	npc.add_child(collider)
	add_child(npc)


func _build_anywhere_doors() -> void:
	if not FileAccess.file_exists(ANYWHERE_DOORS_PATH):
		return
	var raw := FileAccess.get_file_as_string(ANYWHERE_DOORS_PATH)
	var parsed: Variant = JSON.parse_string(raw)
	if not (parsed is Dictionary and parsed.get("doors") is Array):
		return
	for entry in parsed["doors"]:
		if not (entry is Dictionary):
			continue
		var door_id := str(entry.get("id", ""))
		var pos_arr: Array = entry.get("position", [0.0, 0.0, 0.0])
		var door := ANYWHERE_DOOR.instantiate() as AnywhereDoor
		door.name = "AnywhereDoor_%s" % door_id
		door.door_id = door_id
		door.door_title = str(entry.get("title", door_id))
		var door_y := float(pos_arr[1])
		if door_id == "ura_yama_hill":
			door_y = _hill_surface_y(float(pos_arr[2]))
		door.position = Vector3(float(pos_arr[0]), door_y, float(pos_arr[2]))
		door.rotation.y = deg_to_rad(float(entry.get("yaw_degrees", 0.0)))
		door.set_meta("layout_role", "prop")
		door.set_meta("layout_footprint", Vector2(1.4, 0.4))
		add_child(door)
		if door_id == "nobita_house":
			door.set_door_open_angle(-32.0)


func _add_debug_render_toggles() -> void:
	if not OS.is_debug_build():
		return
	var layer := CanvasLayer.new()
	layer.name = "DebugRenderToggles"
	var label := Label.new()
	label.name = "State"
	label.position = Vector2(18.0, 18.0)
	label.modulate = Color("fff3c9")
	label.add_theme_font_size_override("font_size", 16)
	layer.add_child(label)
	add_child(layer)
	_update_debug_toggle_label(label)


func _unhandled_key_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var environment := (get_parent().get_node_or_null("WorldEnvironment") as WorldEnvironment).environment
	var sun := get_parent().get_node_or_null("GoldenHourSun") as DirectionalLight3D
	var outline := get_parent().get_node_or_null("Player/CameraPivot/SpringArm3D/Camera3D/OutlinePost") as Node3D
	match event.keycode:
		KEY_7:
			if outline != null: outline.visible = not outline.visible
		KEY_8:
			environment.ssao_enabled = not environment.ssao_enabled
		KEY_9:
			if sun != null: sun.shadow_enabled = not sun.shadow_enabled
		KEY_0:
			environment.fog_enabled = not environment.fog_enabled
		_:
			return
	var label := get_node_or_null("DebugRenderToggles/State") as Label
	_update_debug_toggle_label(label)
	get_viewport().set_input_as_handled()


func _update_debug_toggle_label(label: Label) -> void:
	if label == null:
		return
	var environment := (get_parent().get_node_or_null("WorldEnvironment") as WorldEnvironment).environment
	var sun := get_parent().get_node_or_null("GoldenHourSun") as DirectionalLight3D
	var outline := get_parent().get_node_or_null("Player/CameraPivot/SpringArm3D/Camera3D/OutlinePost") as Node3D
	label.text = "Debug render: [7] outline %s  [8] SSAO %s  [9] shadows %s  [0] fog %s" % ["on" if outline != null and outline.visible else "off", "on" if environment.ssao_enabled else "off", "on" if sun != null and sun.shadow_enabled else "off", "on" if environment.fog_enabled else "off"]


func _cache_golden_hour_defaults() -> void:
	if not _golden_hour_defaults.is_empty():
		return
	var parent_node := get_parent()
	if parent_node == null:
		return
	var world_env := parent_node.get_node_or_null("WorldEnvironment") as WorldEnvironment
	var env := world_env.environment if world_env != null else null
	var sky_mat := env.sky.sky_material as ProceduralSkyMaterial if env != null and env.sky != null else null
	var sun := parent_node.get_node_or_null("GoldenHourSun") as DirectionalLight3D

	var window_entries: Array = []
	var lamp_bulb_entries: Array = []
	for child in get_children():
		if child is HouseKit:
			for sub in child.get_children():
				var mi := sub as GeometryInstance3D
				if mi != null and mi.name.contains("Window") and not mi.name.contains("Frame") and not mi.name.contains("Sill") and not mi.name.contains("Shutter") and not mi.name.contains("Mullion"):
					window_entries.append({"node": mi, "material": mi.material_override})
		elif child.name == "ElementarySchool":
			for school_win_name in ["MainWindowsGlass", "WingWindowsGlass", "WestWingGlass", "EastWingGlass"]:
				var gi := child.get_node_or_null(school_win_name) as GeometryInstance3D
				if gi != null:
					window_entries.append({"node": gi, "material": gi.material_override})
		elif (child is StreetProp and child.prop_type == "StreetLamp") or (child is LivedInProp and child.prop_kind == "FestivalLanternStand"):
			for sub in child.get_children():
				var mi := sub as MeshInstance3D
				if mi != null and (mi.name.contains("Bulb") or mi.name.contains("Lamp") or mi.name.contains("Light")) and not mi.name.contains("Cap"):
					lamp_bulb_entries.append({"node": mi, "material": mi.material_override})

	_golden_hour_defaults = {
		"fog_light_color": env.fog_light_color if env != null else Color.WHITE,
		"ambient_light_color": env.ambient_light_color if env != null else Color.WHITE,
		"ambient_light_energy": env.ambient_light_energy if env != null else 0.82,
		"sky_top_color": sky_mat.sky_top_color if sky_mat != null else Color.WHITE,
		"sky_horizon_color": sky_mat.sky_horizon_color if sky_mat != null else Color.WHITE,
		"ground_horizon_color": sky_mat.ground_horizon_color if sky_mat != null else Color.WHITE,
		"ground_bottom_color": sky_mat.ground_bottom_color if sky_mat != null else Color.WHITE,
		"sun_light_color": sun.light_color if sun != null else Color.WHITE,
		"sun_light_energy": sun.light_energy if sun != null else 1.1,
		"windows": window_entries,
		"lamp_bulbs": lamp_bulb_entries,
	}


func set_time_of_day_preset(preset: String) -> void:
	_cache_golden_hour_defaults()
	time_of_day_preset = preset

	var parent_node := get_parent()
	if parent_node == null:
		return
	var world_env := parent_node.get_node_or_null("WorldEnvironment") as WorldEnvironment
	var env := world_env.environment if world_env != null else null
	var sky_mat := env.sky.sky_material as ProceduralSkyMaterial if env != null and env.sky != null else null
	var sun := parent_node.get_node_or_null("GoldenHourSun") as DirectionalLight3D

	if preset == "golden_hour":
		if sun != null:
			sun.light_color = _golden_hour_defaults.get("sun_light_color", Color(1.0, 0.9, 0.8, 1.0))
			sun.light_energy = float(_golden_hour_defaults.get("sun_light_energy", 1.1))
		if env != null:
			env.fog_light_color = _golden_hour_defaults.get("fog_light_color", Color(0.92, 0.82, 0.74, 1.0))
			env.ambient_light_color = _golden_hour_defaults.get("ambient_light_color", Color(0.68, 0.73, 0.9, 1.0))
			env.ambient_light_energy = float(_golden_hour_defaults.get("ambient_light_energy", 0.82))
		if sky_mat != null:
			sky_mat.sky_top_color = _golden_hour_defaults.get("sky_top_color", Color(0.22, 0.50, 0.82, 1.0))
			sky_mat.sky_horizon_color = _golden_hour_defaults.get("sky_horizon_color", Color(0.92, 0.82, 0.74, 1.0))
			sky_mat.ground_horizon_color = _golden_hour_defaults.get("ground_horizon_color", Color(0.92, 0.82, 0.74, 1.0))
			sky_mat.ground_bottom_color = _golden_hour_defaults.get("ground_bottom_color", Color(0.84, 0.78, 0.72, 1.0))
		for entry in _golden_hour_defaults.get("windows", []):
			var win := entry.get("node") as GeometryInstance3D
			if win != null:
				win.material_override = entry.get("material")
		GameState.current_time_of_day = 16.0
		_update_street_lamp_lights(false, 0.0)
	elif preset == "sunset":
		if sun != null:
			sun.light_color = Color(1.0, 0.68, 0.45)
			sun.light_energy = 0.85
		if sky_mat != null:
			sky_mat.sky_top_color = Color(0.28, 0.36, 0.70)
			sky_mat.sky_horizon_color = Color(0.96, 0.64, 0.50)
			sky_mat.ground_horizon_color = Color(0.96, 0.64, 0.50)
		if env != null:
			env.fog_light_color = Color(0.95, 0.66, 0.52)
		var sunset_win_mat := STYLIZED_MATERIALS.create_toon_material(Color("f5c76b"))
		for entry in _golden_hour_defaults.get("windows", []):
			var win := entry.get("node") as GeometryInstance3D
			if win != null:
				win.material_override = sunset_win_mat
		GameState.current_time_of_day = 18.0
		_update_street_lamp_lights(true, 0.85)
	else:
		time_of_day_preset = "evening"
		if sun != null:
			sun.light_color = Color(0.66, 0.75, 0.96)
			sun.light_energy = 0.45
		if sky_mat != null:
			sky_mat.sky_top_color = Color(0.11, 0.17, 0.36)
			sky_mat.sky_horizon_color = Color(0.34, 0.33, 0.52)
			sky_mat.ground_horizon_color = Color(0.30, 0.29, 0.46)
		if env != null:
			env.fog_light_color = Color(0.30, 0.31, 0.48)
		var evening_win_mat := STYLIZED_MATERIALS.create_toon_material(Color("ffd86b"))
		for entry in _golden_hour_defaults.get("windows", []):
			var win := entry.get("node") as GeometryInstance3D
			if win != null:
				win.material_override = evening_win_mat
		GameState.current_time_of_day = 20.0
		_update_street_lamp_lights(true, 1.85)


func _update_street_lamp_lights(enabled: bool, energy: float) -> void:
	var lit_bulb_mat := STYLIZED_MATERIALS.create_toon_material(Color("ffe885")) if enabled else null
	if not enabled:
		for entry in _golden_hour_defaults.get("lamp_bulbs", []):
			var bulb := entry.get("node") as MeshInstance3D
			if bulb != null:
				bulb.material_override = entry.get("material")
	else:
		for entry in _golden_hour_defaults.get("lamp_bulbs", []):
			var bulb := entry.get("node") as MeshInstance3D
			if bulb != null:
				bulb.material_override = lit_bulb_mat

	for child in get_children():
		var is_street_lamp: bool = child is StreetProp and child.prop_type == "StreetLamp"
		var is_lantern_stand: bool = child is LivedInProp and child.prop_kind == "FestivalLanternStand"
		if not is_street_lamp and not is_lantern_stand:
			continue
		var lamp_light := child.get_node_or_null("LampOmniLight") as OmniLight3D
		if not enabled:
			if lamp_light != null:
				lamp_light.visible = false
			continue
		var light_pos := Vector3(0.75, 4.15, 0.0) if is_street_lamp else Vector3(0.0, 2.20, 0.0)
		var light_range := 16.0 if is_street_lamp else 14.0
		if lamp_light == null:
			lamp_light = OmniLight3D.new()
			lamp_light.name = "LampOmniLight"
			lamp_light.position = light_pos
			lamp_light.light_color = Color(1.0, 0.85, 0.55)
			lamp_light.omni_range = light_range
			lamp_light.shadow_enabled = false
			child.add_child(lamp_light)
		lamp_light.omni_range = light_range
		lamp_light.light_energy = energy
		lamp_light.visible = true


func cycle_time_of_day() -> String:
	var next_preset := "golden_hour"
	if time_of_day_preset == "golden_hour":
		next_preset = "sunset"
	elif time_of_day_preset == "sunset":
		next_preset = "evening"
	set_time_of_day_preset(next_preset)
	EventBus.toast_requested.emit("Time of Day: %s" % time_of_day_preset.capitalize())
	return time_of_day_preset


func toggle_copy_robot(actor: Node3D) -> Node3D:
	var existing := get_node_or_null("CopyRobot") as Node3D
	if existing != null:
		remove_child(existing)
		existing.free()
		EventBus.toast_requested.emit("Copy Robot recalled to your pocket!")
		return null
	var forward := Vector3(0.0, 0.0, -1.0)
	var spawn_pos := Vector3(-56.7, 0.0, -30.8)
	var yaw_deg := 0.0
	if actor != null:
		forward = -(actor.global_transform.basis.z)
		forward.y = 0.0
		if forward.length_squared() < 0.001:
			forward = Vector3(0.0, 0.0, -1.0)
		else:
			forward = forward.normalized()
		spawn_pos = actor.global_position + forward * 1.35
		spawn_pos.y = maxf(0.0, actor.global_position.y)
		yaw_deg = rad_to_deg(atan2(forward.x, forward.z))
	_add_friend_npc("CopyRobot", spawn_pos, yaw_deg)
	var copy_node := get_node_or_null("CopyRobot") as Node3D
	var nose := copy_node.get_node_or_null("CharacterVisual/RootPivot/TorsoPivot/HeadPivot/Nose") as MeshInstance3D if copy_node != null else null
	if nose != null:
		nose.material_override = STYLIZED_MATERIALS.create_toon_material(Color("e03c3c"))
	EventBus.toast_requested.emit("Copy Robot placed! Press [E] to talk or [G] to recall.")
	return copy_node
