## Shishimaru (Kenichi and Hattori's chubby golden-yellow and white ninja dog)
## built from Godot primitive meshes and shared StylizedMaterials.
class_name NinjaDog
extends StaticBody3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")

const FUR_GOLD := Color("f2c14e")
const FUR_WHITE := Color("faf6eb")
const STEEL_GREY := Color("b8c0c8")
const NOSE_DARK := Color("231e24")
const TONGUE_PINK := Color("f0829c")

var _idle_time := 0.0


func _ready() -> void:
	_build_dog()


func _process(delta: float) -> void:
	var tree := get_tree()
	if tree != null and tree.current_scene != null and tree.current_scene.name == "CaptureScreens":
		return
	_idle_time += delta * 4.2
	var tail := get_node_or_null("DogTail") as Node3D
	var head := get_node_or_null("DogHead") as Node3D
	if tail != null:
		tail.rotation.z = sin(_idle_time) * 0.16
	if head != null:
		head.rotation.y = sin(_idle_time * 0.5) * 0.07


func get_interaction_prompt() -> String:
	if bool(GameState.get_flag("has_chikuwa", false)) and not bool(GameState.get_flag("chikuwa_delivered", false)):
		return "Give Chikuwa to Shishimaru [E]"
	return "Talk to Shishimaru [E]"


func interact(_actor: Node = null) -> void:
	if bool(GameState.get_flag("has_chikuwa", false)):
		var quest := GameState.get_quest_definition("shishimaru_chikuwa")
		if not bool(GameState.get_flag("chikuwa_delivered", false)):
			GameState.set_flag("chikuwa_delivered", true)
			EventBus.toast_requested.emit("Quest Complete: Chikuwa Treat for Shishimaru!")
		var reward_line := str(quest.get(
			"shishimaru_reward_line",
			"Woof-woof!! Chikuwa!! ♪ (Shishimaru does a happy ninja backflip and gobbles up the toasted chikuwa!)"
		))
		EventBus.dialogue_requested.emit("Shishimaru", reward_line)
		return
	EventBus.dialogue_requested.emit(
		"Shishimaru",
		"Arf! Woof! I'm Shishimaru the ninja dog! Nothing beats hot toasted chikuwa from the Ramen Shop!"
	)


func _build_dog() -> void:
	var collider := CollisionShape3D.new()
	collider.name = "CollisionShape3D"
	var box := BoxShape3D.new()
	box.size = Vector3(0.48, 0.62, 0.68)
	collider.shape = box
	collider.position = Vector3(0.0, 0.31, 0.0)
	add_child(collider)

	_add_mesh("DogBody", _sphere(0.20, 0.40, 16, 10), Vector3(0.0, 0.24, 0.04), FUR_GOLD)
	_add_mesh("BellyPatch", _sphere(0.145, 0.28, 14, 8), Vector3(0.0, 0.22, -0.075), FUR_WHITE)
	_add_mesh("DogHead", _sphere(0.18, 0.34, 16, 10), Vector3(0.0, 0.45, -0.12), FUR_GOLD)

	for side in [-1.0, 1.0]:
		var side_idx := int(side)
		_add_mesh(
			"CheekPuff_%d" % side_idx,
			_sphere(0.085, 0.16, 12, 8),
			Vector3(side * 0.14, 0.41, -0.20),
			FUR_WHITE
		)
		_add_mesh(
			"Eye_%d" % side_idx,
			_sphere(0.024, 0.048, 10, 6),
			Vector3(side * 0.068, 0.475, -0.282),
			NOSE_DARK
		)
		_add_mesh(
			"Ear_%d" % side_idx,
			_cylinder(0.028, 0.056, 0.13, 10),
			Vector3(side * 0.155, 0.54, -0.11),
			FUR_GOLD,
			Vector3(0.0, 0.0, -side * deg_to_rad(28.0))
		)

	_add_mesh("Muzzle", _sphere(0.068, 0.12, 12, 8), Vector3(0.0, 0.41, -0.275), FUR_WHITE)
	_add_mesh("DogNose", _sphere(0.024, 0.048, 10, 6), Vector3(0.0, 0.435, -0.340), NOSE_DARK)
	_add_mesh("Tongue", _box(Vector3(0.042, 0.018, 0.036)), Vector3(0.0, 0.372, -0.315), TONGUE_PINK)
	_add_mesh("ForeheadMark", _box(Vector3(0.070, 0.036, 0.024)), Vector3(0.0, 0.535, -0.272), STEEL_GREY)
	_add_mesh("DogTail", _sphere(0.075, 0.15, 12, 8), Vector3(0.0, 0.34, 0.25), FUR_WHITE)

	var paw_positions := {
		"PawFL": Vector3(-0.10, 0.06, -0.08),
		"PawFR": Vector3(0.10, 0.06, -0.08),
		"PawBL": Vector3(-0.10, 0.06, 0.14),
		"PawBR": Vector3(0.10, 0.06, 0.14),
	}
	for paw_name in paw_positions:
		_add_mesh(paw_name, _cylinder(0.042, 0.045, 0.12, 10), paw_positions[paw_name], FUR_WHITE)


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


func _sphere(r: float, h: float, radial_segs: int, ring_count: int) -> SphereMesh:
	var sph := SphereMesh.new()
	sph.radius = r
	sph.height = h
	sph.radial_segments = radial_segs
	sph.rings = ring_count
	return sph
