## Modular Doraemon chibi character built from Godot primitive meshes and
## shared StylizedMaterials.
class_name DoraemonCharacter
extends StaticBody3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")
const FRIEND_NPC := preload("res://scenes/characters/friend_npc.gd")

const BLUE := Color("2b9fe3")
const WHITE := Color("f8f7f2")
const POCKET_WHITE := Color("e8e6de")
const RED := Color("d93b38")
const BELL_GOLD := Color("f2c641")
const DARK := Color("231e24")

const HEIGHT_SCALE := 1.32 / 1.44

var _line_index := 0
var _idle_time := 0.0


func _ready() -> void:
	_build_character()


func _process(delta: float) -> void:
	var tree := get_tree()
	if tree != null and tree.current_scene != null and tree.current_scene.name == "CaptureScreens":
		return
	_idle_time += delta * 2.4
	var root_pivot := get_node_or_null("RootPivot") as Node3D
	var head_pivot := get_node_or_null("RootPivot/BodyPivot/HeadPivot") as Node3D
	if root_pivot != null:
		root_pivot.position.y = 0.56 * HEIGHT_SCALE + sin(_idle_time) * 0.010
	if head_pivot != null:
		head_pivot.rotation.y = sin(_idle_time * 0.5) * 0.04


func get_interaction_prompt() -> String:
	return "Talk to %s [E]" % name


func interact(actor: Node = null) -> void:
	_line_index = FRIEND_NPC.trigger_npc_dialogue(self, actor, _line_index)


func _build_character() -> void:
	var collider := CollisionShape3D.new()
	collider.name = "CollisionShape3D"
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.36
	capsule.height = 1.32
	collider.shape = capsule
	collider.position = Vector3(0.0, 0.66, 0.0)
	add_child(collider)

	# Scale RootPivot uniformly so feet remain at y = 0.0 m and the head crown sits at y = 1.32 m.
	var root_pivot := _create_pivot(self, "RootPivot", Vector3(0.0, 0.56 * HEIGHT_SCALE, 0.0))
	root_pivot.scale = Vector3.ONE * HEIGHT_SCALE

	var body_pivot := _create_pivot(root_pivot, "BodyPivot", Vector3.ZERO)
	_add_mesh(body_pivot, "BlueBody", _sphere(0.29, 0.52, 20, 12), Vector3(0.0, 0.04, 0.0), BLUE)
	_add_mesh(body_pivot, "BellyPatch", _sphere(0.22, 0.36, 19, 11), Vector3(0.0, 0.03, -0.125), WHITE)
	_add_mesh(body_pivot, "Pocket", _cylinder(0.112, 0.112, 0.048, 16), Vector3(0.0, 0.01, -0.342), POCKET_WHITE, Vector3(deg_to_rad(90.0), 0.0, 0.0))

	var collar_mesh := TorusMesh.new()
	collar_mesh.inner_radius = 0.20
	collar_mesh.outer_radius = 0.255
	collar_mesh.rings = 18
	collar_mesh.ring_segments = 12
	_add_mesh(body_pivot, "Collar", collar_mesh, Vector3(0.0, 0.28, 0.0), RED)

	_add_mesh(body_pivot, "Bell", _sphere(0.052, 0.104, 14, 8), Vector3(0.0, 0.26, -0.285), BELL_GOLD)
	_add_mesh(body_pivot, "Tail", _sphere(0.045, 0.09, 12, 8), Vector3(0.0, -0.06, 0.325), RED)

	var head_pivot := _create_pivot(body_pivot, "HeadPivot", Vector3(0.0, 0.30, 0.0))
	_add_mesh(head_pivot, "BlueHead", _sphere(0.32, 0.62, 22, 14), Vector3(0.0, 0.27, 0.0), BLUE)
	_add_mesh(head_pivot, "WhiteFace", _sphere(0.22, 0.40, 19, 11), Vector3(0.0, 0.23, -0.135), WHITE)

	for side in [-1.0, 1.0]:
		var side_idx := int(side)
		_add_mesh(
			head_pivot,
			"EyeWhite_%d" % side_idx,
			_cylinder(0.068, 0.068, 0.024, 16),
			Vector3(side * 0.074, 0.39, -0.315),
			WHITE,
			Vector3(deg_to_rad(90.0), 0.0, 0.0)
		)
		_add_mesh(
			head_pivot,
			"Pupil_%d" % side_idx,
			_cylinder(0.023, 0.023, 0.020, 12),
			Vector3(side * 0.056, 0.39, -0.332),
			DARK,
			Vector3(deg_to_rad(90.0), 0.0, 0.0)
		)

	_add_mesh(head_pivot, "RedNose", _sphere(0.046, 0.092, 14, 8), Vector3(0.0, 0.31, -0.362), RED)

	var mouth_mesh := BoxMesh.new()
	mouth_mesh.size = Vector3(0.18, 0.024, 0.020)
	_add_mesh(head_pivot, "MouthLine", mouth_mesh, Vector3(0.0, 0.15, -0.358), DARK)

	for side in [-1.0, 1.0]:
		var side_idx := int(side)
		for w_idx in [0, 1, 2]:
			var whisker_mesh := BoxMesh.new()
			whisker_mesh.size = Vector3(0.13, 0.014, 0.014)
			_add_mesh(
				head_pivot,
				"Whisker_%d_%d" % [side_idx, w_idx],
				whisker_mesh,
				Vector3(side * 0.19, 0.27 - float(w_idx) * 0.045, -0.335),
				DARK,
				Vector3(0.0, 0.0, side * deg_to_rad(10.0 - float(w_idx) * 10.0))
			)

	for arm_spec in [["LeftArmPivot", -0.28], ["RightArmPivot", 0.28]]:
		var arm_pivot := _create_pivot(body_pivot, arm_spec[0], Vector3(arm_spec[1], 0.18, 0.0))
		_add_mesh(arm_pivot, "Arm", _cylinder(0.065, 0.060, 0.20, 12), Vector3(0.0, -0.09, 0.0), BLUE)
		_add_mesh(arm_pivot, "Paw", _sphere(0.078, 0.156, 14, 10), Vector3(0.0, -0.22, 0.0), WHITE)

	for leg_spec in [["LeftLegPivot", -0.135], ["RightLegPivot", 0.135]]:
		var leg_pivot := _create_pivot(root_pivot, leg_spec[0], Vector3(leg_spec[1], -0.22, 0.0))
		_add_mesh(leg_pivot, "Leg", _cylinder(0.088, 0.082, 0.18, 12), Vector3(0.0, -0.09, 0.0), BLUE)
		var foot_mesh := BoxMesh.new()
		foot_mesh.size = Vector3(0.18, 0.09, 0.26)
		_add_mesh(leg_pivot, "Foot", foot_mesh, Vector3(0.0, -0.295, -0.025), WHITE)


func _create_pivot(parent: Node3D, node_name: String, pos: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = node_name
	pivot.position = pos
	parent.add_child(pivot)
	return pivot


func _add_mesh(parent: Node3D, node_name: String, mesh: Mesh, pos: Vector3, color: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.material_override = STYLIZED_MATERIALS.create_toon_material(color)
	parent.add_child(mi)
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
