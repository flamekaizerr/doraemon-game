## Reusable parameterized chibi character builder and procedural animator.
## Built strictly from Godot primitive meshes and shared StylizedMaterials.
class_name ChibiCharacter
extends Node3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")

@export var character_name := "Nobita"
@export var skin_color := Color("fad5b8")
@export var hair_color := Color("282326")
@export var shirt_color := Color("f2c641")
@export var collar_color := Color("f7f4eb")
@export var shorts_color := Color("2d4263")
@export var sock_color := Color("f7f4eb")
@export var shoe_color := Color("5c8bc0")
@export var has_glasses := true
@export var body_scale := 1.0
@export_enum("Nobita", "Shizuka", "Gian", "Suneo", "Kenichi", "Hattori", "Perman", "Pako", "Kemumaki", "Shinzo", "Booby") var hair_style := "Nobita"
@export var skirt_enabled := false
@export var chest_stripe_enabled := false
@export var chest_stripe_color := Color("f2dfb3")
@export var cape_enabled := false
@export var cape_color := Color("d93b38")
@export var badge_enabled := false
@export var badge_color := Color("d93b38")
@export var ninja_details_enabled := false

var current_state: StringName = &"idle"
var perman_disguise_active := false

var _anim_time := 0.0
var _root_pivot: Node3D
var _torso_pivot: Node3D
var _head_pivot: Node3D
var _left_arm_pivot: Node3D
var _right_arm_pivot: Node3D
var _left_leg_pivot: Node3D
var _right_leg_pivot: Node3D


func _ready() -> void:
	scale = Vector3.ONE * body_scale
	_build_character()
	set_motion_state(&"idle", 0.0, 0.0)


func apply_preset(preset_name: String) -> void:
	skin_color = Color("fad5b8")
	cape_enabled = false
	badge_enabled = false
	ninja_details_enabled = false
	match preset_name:
		"Shizuka":
			character_name = "Shizuka"
			shirt_color = Color("f48fb1")
			collar_color = Color("fff9f5")
			shorts_color = Color("d85a7f")
			shoe_color = Color("a8433f")
			hair_color = Color("3b2720")
			has_glasses = false
			hair_style = "Shizuka"
			skirt_enabled = true
			chest_stripe_enabled = false
			body_scale = 0.96
		"Gian":
			character_name = "Gian"
			shirt_color = Color("e07a34")
			collar_color = Color("4a382b")
			shorts_color = Color("4a382b")
			shoe_color = Color("594132")
			hair_color = Color("231e20")
			has_glasses = false
			hair_style = "Gian"
			skirt_enabled = false
			chest_stripe_enabled = true
			chest_stripe_color = Color("f2dfb3")
			body_scale = 1.12
		"Suneo":
			character_name = "Suneo"
			shirt_color = Color("4eb5c4")
			collar_color = Color("f7f4eb")
			shorts_color = Color("b89660")
			shoe_color = Color("785238")
			hair_color = Color("231e24")
			has_glasses = false
			hair_style = "Suneo"
			skirt_enabled = false
			chest_stripe_enabled = false
			body_scale = 0.90
		"Kenichi":
			character_name = "Kenichi"
			shirt_color = Color("4a9c6d")
			collar_color = Color("f7f4eb")
			shorts_color = Color("2b3a55")
			shoe_color = Color("6e4b3a")
			hair_color = Color("2a2220")
			has_glasses = true
			hair_style = "Kenichi"
			skirt_enabled = false
			chest_stripe_enabled = false
			body_scale = 0.98
		"Hattori":
			character_name = "Hattori"
			shirt_color = Color("284b8c")
			collar_color = Color("c8cf45")
			shorts_color = Color("284b8c")
			shoe_color = Color("c93b38")
			hair_color = Color("1f2b48")
			has_glasses = false
			hair_style = "Hattori"
			skirt_enabled = false
			chest_stripe_enabled = false
			ninja_details_enabled = true
			body_scale = 0.88
		"Perman":
			character_name = "Perman"
			shirt_color = Color("3a89c9")
			collar_color = Color("d93b38")
			shorts_color = Color("263d66")
			shoe_color = Color("d93b38")
			hair_color = Color("1d3f7a")
			has_glasses = false
			hair_style = "Perman"
			skirt_enabled = false
			chest_stripe_enabled = false
			cape_enabled = true
			cape_color = Color("d93b38")
			badge_enabled = true
			badge_color = Color("d93b38")
			body_scale = 0.96
		"Pako":
			character_name = "Pako"
			body_scale = 0.95
			has_glasses = false
			hair_style = "Pako"
			skirt_enabled = true
			chest_stripe_enabled = false
			cape_enabled = true
			cape_color = Color("f5d76e")
			badge_enabled = true
			badge_color = Color("f5d042")
			hair_color = Color("d94b43")
			shirt_color = Color("f0788c")
			collar_color = Color("fff5e4")
			shorts_color = Color("e05a70")
			shoe_color = Color("d94b43")
		"Kemumaki":
			character_name = "Kemumaki"
			body_scale = 0.98
			has_glasses = false
			hair_style = "Kemumaki"
			skirt_enabled = false
			chest_stripe_enabled = true
			chest_stripe_color = Color("c93b3b")
			hair_color = Color("1f2924")
			shirt_color = Color("274e3b")
			collar_color = Color("a8c2a5")
			shorts_color = Color("1e3b2d")
			shoe_color = Color("26292e")
		"Shinzo":
			character_name = "Shinzo"
			body_scale = 0.85
			has_glasses = false
			hair_style = "Shinzo"
			skirt_enabled = false
			chest_stripe_enabled = false
			ninja_details_enabled = true
			hair_color = Color("b8322c")
			shirt_color = Color("d9413b")
			collar_color = Color("7cc7e8")
			shorts_color = Color("d9413b")
			shoe_color = Color("3a7bbf")
		"Booby":
			character_name = "Booby"
			body_scale = 0.85
			skin_color = Color("9c6644")
			has_glasses = false
			hair_style = "Booby"
			skirt_enabled = false
			chest_stripe_enabled = false
			cape_enabled = true
			cape_color = Color("f5d76e")
			badge_enabled = true
			badge_color = Color("f5d042")
			hair_color = Color("3fa34d")
			shirt_color = Color("d99b66")
			collar_color = Color("f5d76e")
			shorts_color = Color("6e472b")
			shoe_color = Color("3fa34d")
		_:
			character_name = "Nobita"
			skin_color = Color("fad5b8")
			hair_color = Color("282326")
			shirt_color = Color("f2c641")
			collar_color = Color("f7f4eb")
			shorts_color = Color("2d4263")
			sock_color = Color("f7f4eb")
			shoe_color = Color("5c8bc0")
			has_glasses = true
			hair_style = "Nobita"
			skirt_enabled = false
			chest_stripe_enabled = false
			body_scale = 1.0
	if is_node_ready():
		for child in get_children():
			child.free()
		scale = Vector3.ONE * body_scale
		_build_character()
		set_motion_state(&"idle", 0.0, 0.0)


func set_motion_state(state: StringName, speed_ratio: float, delta: float) -> void:
	current_state = state
	_anim_time += delta * (11.5 if state == &"jog" else (7.5 if state == &"walk" else 2.6))

	match state:
		&"walk":
			var swing := sin(_anim_time) * clampf(speed_ratio, 0.35, 1.0)
			_root_pivot.position.y = 0.78 + absf(sin(_anim_time)) * 0.032
			_root_pivot.rotation = Vector3(deg_to_rad(-3.0), 0.0, 0.0)
			_left_leg_pivot.rotation = Vector3(swing * deg_to_rad(28.0), 0.0, 0.0)
			_right_leg_pivot.rotation = Vector3(-swing * deg_to_rad(28.0), 0.0, 0.0)
			_left_arm_pivot.rotation = Vector3(-swing * deg_to_rad(24.0), 0.0, deg_to_rad(6.0))
			_right_arm_pivot.rotation = Vector3(swing * deg_to_rad(24.0), 0.0, deg_to_rad(-6.0))
			_head_pivot.rotation = Vector3.ZERO
		&"jog":
			var swing := sin(_anim_time) * clampf(speed_ratio, 0.5, 1.0)
			_root_pivot.position.y = 0.78 + absf(sin(_anim_time)) * 0.055
			_root_pivot.rotation = Vector3(deg_to_rad(-11.0), 0.0, 0.0)
			_left_leg_pivot.rotation = Vector3(swing * deg_to_rad(46.0), 0.0, 0.0)
			_right_leg_pivot.rotation = Vector3(-swing * deg_to_rad(46.0), 0.0, 0.0)
			_left_arm_pivot.rotation = Vector3(-swing * deg_to_rad(42.0), 0.0, deg_to_rad(9.0))
			_right_arm_pivot.rotation = Vector3(swing * deg_to_rad(42.0), 0.0, deg_to_rad(-9.0))
			_head_pivot.rotation = Vector3(deg_to_rad(8.0), 0.0, 0.0)
		&"fly_idle":
			_root_pivot.position.y = 0.82 + sin(_anim_time) * 0.035
			_root_pivot.rotation = Vector3(deg_to_rad(-6.0), 0.0, 0.0)
			_left_leg_pivot.rotation = Vector3(deg_to_rad(14.0), 0.0, 0.0)
			_right_leg_pivot.rotation = Vector3(deg_to_rad(20.0), 0.0, 0.0)
			_left_arm_pivot.rotation = Vector3(deg_to_rad(8.0), 0.0, deg_to_rad(14.0))
			_right_arm_pivot.rotation = Vector3(deg_to_rad(8.0), 0.0, deg_to_rad(-14.0))
			_head_pivot.rotation = Vector3.ZERO
		&"fly_move":
			_root_pivot.position.y = 0.82 + sin(_anim_time) * 0.025
			_root_pivot.rotation = Vector3(deg_to_rad(-24.0), 0.0, 0.0)
			_left_leg_pivot.rotation = Vector3(deg_to_rad(22.0), 0.0, 0.0)
			_right_leg_pivot.rotation = Vector3(deg_to_rad(28.0), 0.0, 0.0)
			_left_arm_pivot.rotation = Vector3(deg_to_rad(18.0), 0.0, deg_to_rad(12.0))
			_right_arm_pivot.rotation = Vector3(deg_to_rad(18.0), 0.0, deg_to_rad(-12.0))
			_head_pivot.rotation = Vector3(deg_to_rad(18.0), 0.0, 0.0)
		_:
			_root_pivot.position.y = 0.78 + sin(_anim_time) * 0.012
			_root_pivot.rotation = Vector3.ZERO
			_left_leg_pivot.rotation = Vector3.ZERO
			_right_leg_pivot.rotation = Vector3.ZERO
			_left_arm_pivot.rotation = Vector3(sin(_anim_time) * 0.04, 0.0, deg_to_rad(6.0))
			_right_arm_pivot.rotation = Vector3(-sin(_anim_time) * 0.04, 0.0, deg_to_rad(-6.0))
			_head_pivot.rotation = Vector3(0.0, sin(_anim_time * 0.5) * 0.05, 0.0)

	if perman_disguise_active and _torso_pivot != null:
		var d_cape := _torso_pivot.get_node_or_null("DisguiseCape") as Node3D
		if d_cape != null:
			var base_tilt := deg_to_rad(28.0) if (state == &"fly_move" or state == &"fly_idle") else deg_to_rad(14.0)
			var flutter := sin(_anim_time * 2.2) * (0.09 if state == &"fly_move" else 0.03)
			d_cape.rotation.x = base_tilt + flutter


func get_head_top_global_transform() -> Transform3D:
	var attachment := _head_pivot.get_node_or_null("HeadTopAttachment") as Node3D
	if attachment != null:
		return attachment.global_transform
	return global_transform


func set_perman_disguise(enabled: bool) -> void:
	perman_disguise_active = enabled
	if _torso_pivot == null or _head_pivot == null:
		return
	var hair_cap := _head_pivot.get_node_or_null("HairCap") as MeshInstance3D
	if hair_cap != null:
		hair_cap.material_override = STYLIZED_MATERIALS.create_toon_material(Color("1d3f7a") if enabled else hair_color)
	var hair_fringe := _head_pivot.get_node_or_null("HairFringe") as MeshInstance3D
	if hair_fringe != null:
		hair_fringe.visible = not enabled
	var cape := _torso_pivot.get_node_or_null("DisguiseCape") as MeshInstance3D
	var badge := _torso_pivot.get_node_or_null("DisguiseBadge") as MeshInstance3D
	var visor := _head_pivot.get_node_or_null("DisguiseVisor") as MeshInstance3D
	var ear_l := _head_pivot.get_node_or_null("DisguiseEar_-1") as MeshInstance3D
	var ear_r := _head_pivot.get_node_or_null("DisguiseEar_1") as MeshInstance3D
	if enabled and cape == null:
		var cape_mesh := BoxMesh.new()
		cape_mesh.size = Vector3(0.68, 0.56, 0.028)
		cape = _add_mesh(_torso_pivot, "DisguiseCape", cape_mesh, Vector3(0.0, 0.14, 0.245), Color("d93b38"), deg_to_rad(14.0))
		badge = _add_mesh(_torso_pivot, "DisguiseBadge", _cylinder(0.055, 0.055, 0.024, 14), Vector3(0.0, 0.27, -0.218), Color("d93b38"), deg_to_rad(90.0))
		var visor_mesh := BoxMesh.new()
		visor_mesh.size = Vector3(0.38, 0.085, 0.16)
		visor = _add_mesh(_head_pivot, "DisguiseVisor", visor_mesh, Vector3(0.0, 0.31, -0.222), Color("2b62b8"))
		ear_l = _add_mesh(_head_pivot, "DisguiseEar_-1", _cylinder(0.055, 0.055, 0.036, 12), Vector3(-0.255, 0.20, -0.01), Color("1d3f7a"))
		ear_l.rotation.z = deg_to_rad(90.0)
		ear_r = _add_mesh(_head_pivot, "DisguiseEar_1", _cylinder(0.055, 0.055, 0.036, 12), Vector3(0.255, 0.20, -0.01), Color("1d3f7a"))
		ear_r.rotation.z = deg_to_rad(90.0)
	for node in [cape, badge, visor, ear_l, ear_r]:
		if node != null:
			node.visible = enabled


func _build_character() -> void:
	_root_pivot = _create_pivot(self, "RootPivot", Vector3(0.0, 0.78, 0.0))
	_torso_pivot = _create_pivot(_root_pivot, "TorsoPivot", Vector3.ZERO)

	_add_mesh(_torso_pivot, "ShirtTorso", _cylinder(0.19, 0.21, 0.44, 16), Vector3(0.0, 0.22, 0.0), shirt_color)
	if chest_stripe_enabled:
		_add_mesh(_torso_pivot, "ChestStripe", _cylinder(0.214, 0.220, 0.11, 16), Vector3(0.0, 0.21, 0.0), chest_stripe_color)
	_add_mesh(_torso_pivot, "Collar", _cylinder(0.14, 0.17, 0.06, 16), Vector3(0.0, 0.47, 0.0), collar_color)
	if skirt_enabled:
		_add_mesh(_torso_pivot, "ShortsPelvis", _cylinder(0.19, 0.26, 0.22, 16), Vector3(0.0, -0.10, 0.0), shorts_color)
	else:
		_add_mesh(_torso_pivot, "ShortsPelvis", _cylinder(0.21, 0.20, 0.18, 16), Vector3(0.0, -0.09, 0.0), shorts_color)
	if cape_enabled:
		var cape_mesh := BoxMesh.new()
		cape_mesh.size = Vector3(0.58, 0.54, 0.028)
		_add_mesh(_torso_pivot, "Cape", cape_mesh, Vector3(0.0, 0.14, 0.245), cape_color, deg_to_rad(14.0))
	if badge_enabled:
		_add_mesh(_torso_pivot, "ChestBadge", _cylinder(0.055, 0.055, 0.024, 14), Vector3(0.0, 0.27, -0.218), badge_color, deg_to_rad(90.0))
	if ninja_details_enabled:
		var sash_mesh := BoxMesh.new()
		sash_mesh.size = Vector3(0.14, 0.34, 0.032)
		_add_mesh(_torso_pivot, "NinjaSash", sash_mesh, Vector3(0.0, 0.12, 0.245), Color("d93b38"), deg_to_rad(18.0))

	_build_head(_torso_pivot)
	_left_arm_pivot = _build_arm(_torso_pivot, "LeftArmPivot", Vector3(-0.25, 0.38, 0.0))
	_right_arm_pivot = _build_arm(_torso_pivot, "RightArmPivot", Vector3(0.25, 0.38, 0.0))
	_left_leg_pivot = _build_leg(_root_pivot, "LeftLegPivot", Vector3(-0.105, -0.18, 0.0))
	_right_leg_pivot = _build_leg(_root_pivot, "RightLegPivot", Vector3(0.105, -0.18, 0.0))


func _build_head(parent: Node3D) -> void:
	_head_pivot = _create_pivot(parent, "HeadPivot", Vector3(0.0, 0.50, 0.0))

	_add_mesh(_head_pivot, "Head", _sphere(0.23, 0.44, 20, 12), Vector3(0.0, 0.20, 0.0), skin_color)
	_add_mesh(_head_pivot, "HairCap", _sphere(0.245, 0.30, 20, 10), Vector3(0.0, 0.285, 0.012), hair_color)

	if hair_style == "Suneo" or hair_style == "Kemumaki":
		var peak_mesh := BoxMesh.new()
		peak_mesh.size = Vector3(0.24, 0.09, 0.22)
		var peak := _add_mesh(_head_pivot, "HairPeak", peak_mesh, Vector3(0.035, 0.350, -0.248), hair_color)
		peak.rotation = Vector3(deg_to_rad(-14.0), deg_to_rad(18.0), deg_to_rad(-10.0))
	elif hair_style == "Perman" or hair_style == "Pako" or hair_style == "Booby":
		var visor_mesh := BoxMesh.new()
		visor_mesh.size = Vector3(0.34, 0.08, 0.14)
		_add_mesh(_head_pivot, "HelmetVisor", visor_mesh, Vector3(0.0, 0.31, -0.215), hair_color)
		for side in [-1.0, 1.0]:
			var ear := _add_mesh(
				_head_pivot,
				"HelmetEar_%d" % int(side),
				_cylinder(0.055, 0.055, 0.036, 12),
				Vector3(side * 0.255, 0.20, -0.01),
				hair_color
			)
			ear.rotation.z = deg_to_rad(90.0)
	elif hair_style == "Hattori" or hair_style == "Shinzo":
		_add_mesh(_head_pivot, "ForeheadKnot", _sphere(0.034, 0.068, 12, 8), Vector3(0.0, 0.33, -0.245), Color("d93b38"))
		for side in [-1.0, 1.0]:
			var flap_mesh := BoxMesh.new()
			flap_mesh.size = Vector3(0.045, 0.18, 0.10)
			_add_mesh(_head_pivot, "HoodFlap_%d" % int(side), flap_mesh, Vector3(side * 0.255, 0.11, -0.02), collar_color)
	else:
		var fringe_mesh := BoxMesh.new()
		fringe_mesh.size = Vector3(0.30, 0.09, 0.12)
		_add_mesh(_head_pivot, "HairFringe", fringe_mesh, Vector3(0.0, 0.34, -0.17), hair_color)

	if hair_style == "Shizuka":
		for side in [-1.0, 1.0]:
			var pigtail := _add_mesh(
				_head_pivot,
				"Pigtail_%d" % int(side),
				_cylinder(0.042, 0.062, 0.20, 12),
				Vector3(side * 0.255, 0.13, 0.04),
				hair_color
			)
			pigtail.rotation.z = -side * deg_to_rad(18.0)

	_add_mesh(_head_pivot, "Nose", _sphere(0.026, 0.052, 12, 8), Vector3(0.0, 0.16, -0.235), skin_color.darkened(0.08))

	var mouth_mesh := BoxMesh.new()
	mouth_mesh.size = Vector3(0.064, 0.016, 0.018)
	_add_mesh(_head_pivot, "Mouth", mouth_mesh, Vector3(0.0, 0.11, -0.228), Color("8c4a42"))

	if ninja_details_enabled:
		for side in [-1.0, 1.0]:
			_add_mesh(
				_head_pivot,
				"CheekSpiral_%d" % int(side),
				_cylinder(0.025, 0.025, 0.020, 12),
				Vector3(side * 0.135, 0.15, -0.232),
				Color("f28ca8"),
				deg_to_rad(90.0)
			)

	if has_glasses:
		for side in [-1.0, 1.0]:
			var side_idx := int(side)
			_add_mesh(
				_head_pivot,
				"GlassLens_%d" % side_idx,
				_cylinder(0.068, 0.068, 0.024, 16),
				Vector3(side * 0.088, 0.21, -0.222),
				Color("ffffff"),
				deg_to_rad(90.0)
			)
			var rim_mesh := TorusMesh.new()
			rim_mesh.inner_radius = 0.056
			rim_mesh.outer_radius = 0.076
			rim_mesh.rings = 16
			rim_mesh.ring_segments = 12
			_add_mesh(
				_head_pivot,
				"GlassRim_%d" % side_idx,
				rim_mesh,
				Vector3(side * 0.088, 0.21, -0.230),
				hair_color,
				deg_to_rad(90.0)
			)
			_add_mesh(
				_head_pivot,
				"Pupil_%d" % side_idx,
				_cylinder(0.022, 0.022, 0.020, 12),
				Vector3(side * 0.082, 0.21, -0.236),
				Color("1d1a1f"),
				deg_to_rad(90.0)
			)

		var bridge_mesh := BoxMesh.new()
		bridge_mesh.size = Vector3(0.05, 0.018, 0.02)
		_add_mesh(_head_pivot, "GlassBridge", bridge_mesh, Vector3(0.0, 0.21, -0.232), hair_color)
	else:
		for side in [-1.0, 1.0]:
			var side_idx := int(side)
			_add_mesh(
				_head_pivot,
				"EyeWhite_%d" % side_idx,
				_cylinder(0.042, 0.042, 0.072, 14),
				Vector3(side * 0.080, 0.21, -0.208),
				Color("ffffff"),
				deg_to_rad(90.0)
			)
			_add_mesh(
				_head_pivot,
				"Pupil_%d" % side_idx,
				_cylinder(0.024, 0.024, 0.020, 12),
				Vector3(side * 0.076, 0.21, -0.252),
				Color("1d1a1f"),
				deg_to_rad(90.0)
			)

	var attachment := Marker3D.new()
	attachment.name = "HeadTopAttachment"
	attachment.position = Vector3(0.0, 0.43, 0.0)
	_head_pivot.add_child(attachment)


func _build_arm(parent: Node3D, pivot_name: String, pos: Vector3) -> Node3D:
	var pivot := _create_pivot(parent, pivot_name, pos)
	_add_mesh(pivot, "Sleeve", _cylinder(0.068, 0.074, 0.16, 12), Vector3(0.0, -0.08, 0.0), shirt_color)
	_add_mesh(pivot, "Forearm", _cylinder(0.052, 0.048, 0.20, 12), Vector3(0.0, -0.26, 0.0), skin_color)
	_add_mesh(pivot, "Hand", _sphere(0.062, 0.124, 12, 8), Vector3(0.0, -0.39, 0.0), skin_color)
	return pivot


func _build_leg(parent: Node3D, pivot_name: String, pos: Vector3) -> Node3D:
	var pivot := _create_pivot(parent, pivot_name, pos)
	var upper_top_r := 0.058 if skirt_enabled else 0.082
	var upper_bot_r := 0.056 if skirt_enabled else 0.078
	var upper_col := skin_color if skirt_enabled else shorts_color
	_add_mesh(pivot, "ShortLeg", _cylinder(upper_top_r, upper_bot_r, 0.16, 12), Vector3(0.0, -0.08, 0.0), upper_col)
	_add_mesh(pivot, "Calf", _cylinder(0.056, 0.050, 0.24, 12), Vector3(0.0, -0.28, 0.0), skin_color)
	_add_mesh(pivot, "Sock", _cylinder(0.058, 0.060, 0.09, 12), Vector3(0.0, -0.45, 0.0), sock_color)

	var shoe_mesh := BoxMesh.new()
	shoe_mesh.size = Vector3(0.13, 0.10, 0.24)
	_add_mesh(pivot, "Shoe", shoe_mesh, Vector3(0.0, -0.55, -0.035), shoe_color)
	return pivot


func _create_pivot(parent: Node3D, node_name: String, pos: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = node_name
	pivot.position = pos
	parent.add_child(pivot)
	return pivot


func _add_mesh(parent: Node3D, node_name: String, mesh: Mesh, pos: Vector3, color: Color, rot_x := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.position = pos
	mi.rotation.x = rot_x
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
