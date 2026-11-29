## Modular lived-in neighborhood props (Suneo's family sports car, yard
## laundry drying racks, and festival lantern stands) built from Godot primitive
## meshes and StylizedMaterials.
class_name LivedInProp
extends StaticBody3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")

@export_enum("FancyCar", "LaundryPole", "FestivalLanternStand", "HanamiPicnicMat", "NinjaTrainingTarget") var prop_kind := "FancyCar"

var _shuriken_hit_count := 0


func _ready() -> void:
	_build_prop()


func get_interaction_prompt() -> String:
	if prop_kind == "FancyCar":
		return "Inspect Suneo's Family Sports Car [E]"
	if prop_kind == "FestivalLanternStand":
		return "Inspect Cherry Blossom Park Lanterns [E]"
	if prop_kind == "HanamiPicnicMat":
		return "Inspect Hanami Picnic Blanket [E]"
	if prop_kind == "NinjaTrainingTarget":
		return "Practice Ninja Shuriken Target [E]"
	return "Check Fresh Laundry [E]"


func interact(_actor: Node = null) -> void:
	if prop_kind == "FancyCar":
		EventBus.dialogue_requested.emit(
			"Suneo's Family Car",
			"A shiny red imported sports car parked outside the Honekawa residence. Suneo brags about going to Hawaii in it every weekend!"
		)
	elif prop_kind == "FestivalLanternStand":
		EventBus.toast_requested.emit("Cherry Blossom Park Festival Lanterns!")
		EventBus.dialogue_requested.emit(
			"Park Festival Lanterns",
			"Traditional paper lanterns for the Cherry Blossom Park gathering! Try cycling the Time Cloth [T] to see them glow at sunset and evening!"
		)
	elif prop_kind == "HanamiPicnicMat":
		EventBus.toast_requested.emit("Cherry Blossom Park Hanami Picnic Spot!")
		EventBus.dialogue_requested.emit(
			"Hanami Picnic Blanket",
			"A cozy red-and-cream picnic blanket spread beneath the cherry blossoms with a lacquer bento box and warm green tea!"
		)
	elif prop_kind == "NinjaTrainingTarget":
		EventBus.toast_requested.emit("Nin-nin! Bullseye on Hattori's Hilltop Shuriken Target!")
		EventBus.dialogue_requested.emit(
			"Ninja Training Target",
			"Clang!! You threw a practice ninja shuriken right into the center bullseye on Ura-yama Hilltop, de gozaru!"
		)
	else:
		EventBus.dialogue_requested.emit(
			"Laundry Line",
			"Warm laundry drying in the afternoon breeze—it smells like sunshine and soap!"
		)


func _build_prop() -> void:
	if prop_kind == "FancyCar":
		_build_fancy_car()
	elif prop_kind == "FestivalLanternStand":
		_build_festival_lantern_stand()
	elif prop_kind == "HanamiPicnicMat":
		_build_hanami_picnic_mat()
	elif prop_kind == "NinjaTrainingTarget":
		_build_ninja_training_target()
	else:
		_build_laundry_pole()


func _build_fancy_car() -> void:
	_add_mesh("CarChassis", _box(Vector3(1.52, 0.54, 3.20)), Vector3(0.0, 0.49, 0.0), Color("d9413b"))
	_add_mesh("CarCabin", _box(Vector3(1.34, 0.44, 1.56)), Vector3(0.0, 0.98, -0.10), Color("e3524b"))
	_add_mesh("WindshieldFront", _box(Vector3(1.20, 0.32, 0.04)), Vector3(0.0, 0.98, -0.90), Color("bfe3f7"))
	_add_mesh("WindshieldRear", _box(Vector3(1.20, 0.30, 0.04)), Vector3(0.0, 0.98, 0.70), Color("bfe3f7"))
	_add_mesh("BumperFront", _box(Vector3(1.58, 0.14, 0.12)), Vector3(0.0, 0.34, -1.66), Color("e8e4dc"))
	_add_mesh("BumperRear", _box(Vector3(1.58, 0.14, 0.12)), Vector3(0.0, 0.34, 1.66), Color("e8e4dc"))

	for side in [-1, 1]:
		_add_mesh(
			"Headlight_%d" % side,
			_cylinder(0.11, 0.11, 0.06, 12),
			Vector3(float(side) * 0.50, 0.56, -1.63),
			Color("fff4b8"),
			Vector3(deg_to_rad(90.0), 0.0, 0.0)
		)

	var wheels := {
		"WheelFL": Vector3(-0.79, 0.28, -0.98),
		"WheelFR": Vector3(0.79, 0.28, -0.98),
		"WheelBL": Vector3(-0.79, 0.28, 0.98),
		"WheelBR": Vector3(0.79, 0.28, 0.98),
	}
	for wheel_name in wheels:
		_add_mesh(
			wheel_name,
			_cylinder(0.28, 0.28, 0.18, 14),
			wheels[wheel_name],
			Color("2b292e"),
			Vector3(0.0, 0.0, deg_to_rad(90.0))
		)

	_add_collider(Vector3(1.76, 1.25, 3.44), Vector3(0.0, 0.625, 0.0))


func _build_laundry_pole() -> void:
	_add_mesh("BaseLeft", _box(Vector3(0.28, 0.14, 0.34)), Vector3(-1.05, 0.07, 0.0), Color("8f8b84"))
	_add_mesh("BaseRight", _box(Vector3(0.28, 0.14, 0.34)), Vector3(1.05, 0.07, 0.0), Color("8f8b84"))
	_add_mesh("PostLeft", _cylinder(0.032, 0.036, 1.62, 10), Vector3(-1.05, 0.95, 0.0), Color("737b82"))
	_add_mesh("PostRight", _cylinder(0.032, 0.036, 1.62, 10), Vector3(1.05, 0.95, 0.0), Color("737b82"))
	_add_mesh(
		"BambooPole",
		_cylinder(0.024, 0.024, 2.50, 10),
		Vector3(0.0, 1.68, 0.05),
		Color("d9bd78"),
		Vector3(0.0, 0.0, deg_to_rad(90.0))
	)
	_add_mesh("GarmentYellow", _box(Vector3(0.50, 0.58, 0.032)), Vector3(-0.62, 1.35, 0.05), Color("f5cb5c"))
	_add_mesh("GarmentPink", _box(Vector3(0.42, 0.50, 0.032)), Vector3(0.0, 1.39, 0.05), Color("f598b6"))
	_add_mesh("GarmentBlue", _box(Vector3(0.46, 0.64, 0.032)), Vector3(0.62, 1.32, 0.05), Color("74b9e8"))
	_add_collider(Vector3(2.40, 1.78, 0.40), Vector3(0.0, 0.89, 0.0))


func _build_festival_lantern_stand() -> void:
	_add_mesh("PostBase", _box(Vector3(0.44, 0.08, 0.44)), Vector3(0.0, 0.04, 0.0), Color("8d8b84"))
	_add_mesh("WoodPost", _cylinder(0.055, 0.065, 2.40, 12), Vector3(0.0, 1.32, 0.0), Color("6e472b"))
	_add_mesh("CrossBeam", _box(Vector3(1.36, 0.09, 0.09)), Vector3(0.0, 2.58, 0.0), Color("6e472b"))
	for side in [-1.0, 1.0]:
		var side_idx := int(side)
		_add_mesh("LanternCapTop_%d" % side_idx, _cylinder(0.09, 0.11, 0.05, 12), Vector3(side * 0.50, 2.46, 0.0), Color("2b2628"))
		_add_mesh("LanternBulb_%d" % side_idx, _sphere(0.17, 0.34, 14, 8), Vector3(side * 0.50, 2.22, 0.0), Color("f26b5e"))
		_add_mesh("LanternCapBottom_%d" % side_idx, _cylinder(0.10, 0.08, 0.05, 12), Vector3(side * 0.50, 1.98, 0.0), Color("2b2628"))
	_add_collider(Vector3(1.40, 2.65, 0.50), Vector3(0.0, 1.325, 0.0))


func _build_hanami_picnic_mat() -> void:
	_add_mesh("MatBorder", _box(Vector3(1.80, 0.04, 1.40)), Vector3(0.0, 0.055, 0.0), Color("c93b38"))
	_add_mesh("MatCenter", _box(Vector3(1.52, 0.032, 1.12)), Vector3(0.0, 0.091, 0.0), Color("f7efd8"))
	_add_mesh("BentoBox", _box(Vector3(0.34, 0.12, 0.26)), Vector3(-0.32, 0.167, 0.08), Color("3b2720"))
	_add_mesh("BentoLid", _box(Vector3(0.36, 0.035, 0.28)), Vector3(-0.32, 0.2445, 0.08), Color("e0483e"))
	_add_mesh("TeaThermos", _cylinder(0.075, 0.085, 0.28, 12), Vector3(0.35, 0.247, -0.10), Color("568a44"))
	_add_mesh("ThermosCap", _cylinder(0.068, 0.075, 0.07, 12), Vector3(0.35, 0.422, -0.10), Color("f5ead3"))
	_add_collider(Vector3(1.80, 0.46, 1.40), Vector3(0.0, 0.23, 0.0))


func _build_ninja_training_target() -> void:
	_add_mesh("PostLeft", _cylinder(0.045, 0.055, 1.45, 10), Vector3(-0.34, 0.725, 0.0), Color("6e472b"))
	_add_mesh("PostRight", _cylinder(0.045, 0.055, 1.45, 10), Vector3(0.34, 0.725, 0.0), Color("6e472b"))
	_add_mesh("TargetBoard", _cylinder(0.36, 0.36, 0.06, 16), Vector3(0.0, 1.05, -0.09), Color("e0c078"), Vector3(deg_to_rad(90.0), 0.0, 0.0))
	_add_mesh("BullseyeOuter", _cylinder(0.24, 0.24, 0.036, 16), Vector3(0.0, 1.05, -0.138), Color("d93b38"), Vector3(deg_to_rad(90.0), 0.0, 0.0))
	_add_mesh("BullseyeInner", _cylinder(0.11, 0.11, 0.036, 14), Vector3(0.0, 1.05, -0.174), Color("faf6eb"), Vector3(deg_to_rad(90.0), 0.0, 0.0))
	_add_mesh("BullseyeCore", _cylinder(0.045, 0.045, 0.036, 12), Vector3(0.0, 1.05, -0.210), Color("231e24"), Vector3(deg_to_rad(90.0), 0.0, 0.0))
	_build_star_shuriken("PinnedShuriken_0", Vector3(0.0, 0.96, -0.256))
	_build_star_shuriken("PinnedShuriken_1", Vector3(-0.17, 1.13, -0.256))
	_build_star_shuriken("PinnedShuriken_2", Vector3(0.17, 0.82, -0.256))
	_add_collider(Vector3(0.84, 1.50, 0.36), Vector3(0.0, 0.75, -0.05))


func _build_star_shuriken(shuriken_name: String, pos: Vector3) -> Node3D:
	var shuriken := Node3D.new()
	shuriken.name = shuriken_name
	shuriken.position = pos
	shuriken.visible = false
	add_child(shuriken)

	var blade_a := MeshInstance3D.new()
	blade_a.name = "BladeA"
	blade_a.mesh = _box(Vector3(0.16, 0.16, 0.020))
	blade_a.position = Vector3.ZERO
	blade_a.material_override = STYLIZED_MATERIALS.create_toon_material(Color("364152"))
	shuriken.add_child(blade_a)

	var blade_b := MeshInstance3D.new()
	blade_b.name = "BladeB"
	blade_b.mesh = _box(Vector3(0.16, 0.16, 0.020))
	blade_b.position = Vector3(0.0, 0.0, -0.028)
	blade_b.rotation.z = deg_to_rad(45.0)
	blade_b.material_override = STYLIZED_MATERIALS.create_toon_material(Color("4a586e"))
	shuriken.add_child(blade_b)

	var center_stud := MeshInstance3D.new()
	center_stud.name = "CenterStud"
	center_stud.mesh = _cylinder(0.028, 0.028, 0.020, 12)
	center_stud.position = Vector3(0.0, 0.0, -0.056)
	center_stud.rotation.x = deg_to_rad(90.0)
	center_stud.material_override = STYLIZED_MATERIALS.create_toon_material(Color("f0c24b"))
	shuriken.add_child(center_stud)
	return shuriken


func set_pinned_shuriken_count(count: int) -> void:
	_shuriken_hit_count = clampi(count, 0, 3)
	for i in range(3):
		var shuriken := get_node_or_null("PinnedShuriken_%d" % i) as Node3D
		if shuriken != null:
			shuriken.visible = (i < _shuriken_hit_count)


func practice_shuriken_throw(actor: Node3D = null) -> int:
	if prop_kind != "NinjaTrainingTarget":
		return 0
	set_pinned_shuriken_count((_shuriken_hit_count % 3) + 1)
	var line := "Nin-nin! Your decorative shuriken lands right on the hilltop target (%d/3)!" % _shuriken_hit_count
	if actor != null and actor.get_parent() != null:
		var hud := actor.get_parent().get_node_or_null("HUD")
		if hud != null and hud.has_method("show_dialogue"):
			hud.call("show_dialogue", "Ninja Training Target", line)
	EventBus.dialogue_requested.emit("Ninja Training Target", line)
	EventBus.toast_requested.emit("Shuriken bullseye! (%d/3)" % _shuriken_hit_count)
	return _shuriken_hit_count


func _add_collider(size: Vector3, pos: Vector3) -> void:
	var collider := CollisionShape3D.new()
	collider.name = "CollisionShape3D"
	var box := BoxShape3D.new()
	box.size = size
	collider.shape = box
	collider.position = pos
	add_child(collider)


func _add_mesh(node_name: String, mesh: Mesh, pos: Vector3, color: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.material_override = STYLIZED_MATERIALS.create_toon_material(color)
	add_child(mi)
	return mi


func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


func _cylinder(top_r: float, bottom_r: float, h: float, radial_segs: int) -> CylinderMesh:
	var cyl := CylinderMesh.new()
	cyl.top_radius = top_r
	cyl.bottom_radius = bottom_r
	cyl.height = h
	cyl.radial_segments = radial_segs
	return cyl


func _sphere(radius: float, height: float, radial_segs: int, rings: int) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = radius
	s.height = height
	s.radial_segments = radial_segs
	s.rings = rings
	return s
