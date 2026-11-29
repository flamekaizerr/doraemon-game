## Modular chibi calico cat (Mii-chan) built from Godot primitive meshes
## and shared StylizedMaterials.
class_name StrayCat
extends StaticBody3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")

const CREAM := Color("f7f2e6")
const GINGER := Color("e58b42")
const CHARCOAL := Color("383236")
const PINK := Color("f28ca8")
const DARK := Color("231e24")

@export var initial_position := Vector3(-7.6, 0.0, 104.2)
@export var initial_yaw_degrees := 35.0
@export var cat_name := "Mii-chan"
@export var is_quest_cat := true
@export var primary_color := CREAM
@export var spot_color := GINGER
@export var ear_alt_color := CHARCOAL
@export var custom_dialogue := "Mrrr-meow~ ♪ (Kuro stretches lazily on top of the warm Open Lot concrete pipe!)"

var _idle_time := 0.0


func _ready() -> void:
	_build_cat()


func _process(delta: float) -> void:
	var tree := get_tree()
	if tree != null and tree.current_scene != null and tree.current_scene.name == "CaptureScreens":
		return
	_idle_time += delta * 3.0
	var tail := get_node_or_null("CatTail") as Node3D
	var head := get_node_or_null("CatHead") as Node3D
	if tail != null:
		tail.rotation.z = sin(_idle_time) * 0.12
	if head != null:
		head.rotation.y = sin(_idle_time * 0.6) * 0.06


func get_interaction_prompt() -> String:
	if not is_quest_cat:
		return "Pet %s [E]" % cat_name
	return "Pet Mii-chan [E]" if bool(GameState.get_flag("cat_rescued", false)) else "Rescue Lost Cat (Mii-chan) [E]"


func interact(_actor: Node = null) -> void:
	if not is_quest_cat:
		EventBus.toast_requested.emit("%s purrs contentedly!" % cat_name)
		EventBus.dialogue_requested.emit(cat_name, custom_dialogue)
		return
	var quest := GameState.get_quest_definition("lost_cat_river")
	if bool(GameState.get_flag("cat_rescued", false)):
		EventBus.dialogue_requested.emit("Mii-chan", "Meow~ ♪ (Mii-chan purrs happily in Shizuka's front garden!)")
		return
	GameState.set_flag("cat_rescued", true)
	var rescue_arr: Array = quest.get("rescue_position", [-25.2, 0.0, 18.8])
	global_position = Vector3(float(rescue_arr[0]), float(rescue_arr[1]), float(rescue_arr[2]))
	rotation.y = deg_to_rad(float(quest.get("rescue_yaw_degrees", 180.0)))
	var title := str(quest.get("title", "The Lost Cat by the River"))
	var cat_line := str(quest.get("cat_dialogue", "Meow~ ♪ (Mii-chan purrs happily and trots home to Shizuka's front garden!)"))
	EventBus.toast_requested.emit("Quest Complete: %s!" % title)
	EventBus.dialogue_requested.emit("Mii-chan", cat_line)


func _build_cat() -> void:
	var collider := CollisionShape3D.new()
	collider.name = "CollisionShape3D"
	var box := BoxShape3D.new()
	box.size = Vector3(0.42, 0.52, 0.64)
	collider.shape = box
	collider.position = Vector3(0.0, 0.26, 0.0)
	add_child(collider)

	_add_mesh("CatBody", _sphere(0.16, 0.36, 16, 10), Vector3(0.0, 0.18, 0.04), primary_color)
	_add_mesh("CalicoSpot", _sphere(0.105, 0.19, 14, 8), Vector3(0.055, 0.275, 0.05), spot_color)
	_add_mesh("CatHead", _sphere(0.14, 0.27, 16, 10), Vector3(0.0, 0.34, -0.15), primary_color)

	for side in [-1.0, 1.0]:
		var side_idx := int(side)
		_add_mesh(
			"Ear_%d" % side_idx,
			_cylinder(0.012, 0.046, 0.095, 10),
			Vector3(side * 0.095, 0.465, -0.14),
			spot_color if side < 0.0 else ear_alt_color,
			Vector3(0.0, 0.0, -side * deg_to_rad(16.0))
		)
		_add_mesh(
			"Eye_%d" % side_idx,
			_sphere(0.022, 0.044, 10, 6),
			Vector3(side * 0.055, 0.36, -0.278),
			DARK
		)

	_add_mesh("PinkNose", _sphere(0.018, 0.036, 10, 6), Vector3(0.0, 0.32, -0.292), PINK)
	_add_mesh(
		"CatTail",
		_cylinder(0.022, 0.028, 0.24, 10),
		Vector3(0.0, 0.32, 0.24),
		spot_color,
		Vector3(deg_to_rad(-28.0), 0.0, 0.0)
	)

	var paw_positions := {
		"PawFL": Vector3(-0.08, 0.06, -0.08),
		"PawFR": Vector3(0.08, 0.06, -0.08),
		"PawBL": Vector3(-0.08, 0.06, 0.14),
		"PawBR": Vector3(0.08, 0.06, 0.14),
	}
	for paw_name in paw_positions:
		_add_mesh(paw_name, _cylinder(0.032, 0.034, 0.12, 10), paw_positions[paw_name], CREAM)


func _add_mesh(node_name: String, mesh: Mesh, pos: Vector3, color: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.material_override = STYLIZED_MATERIALS.create_toon_material(color)
	add_child(mi)
	return mi


func _cylinder(top_r: float, bottom_r: float, h: float, radial_segs: int) -> CylinderMesh:
	var cyl := CylinderMesh.new()
	cyl.top_radius = top_r
	cyl.bottom_radius = bottom_r
	cyl.height = h
	cyl.radial_segments = radial_segs
	return cyl


func _sphere(r: float, h: float, radial_segs: int, ring_count: int) -> SphereMesh:
	var sph := SphereMesh.new()
	sph.radius = r
	sph.height = h
	sph.radial_segments = radial_segs
	sph.rings = ring_count
	return sph
