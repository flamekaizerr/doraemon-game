## Perched neighborhood songbirds and high-altitude soaring sky birds built from
## Godot primitive meshes and shared StylizedMaterials.
class_name SkyBirds
extends Node3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")

var _bird_time := 0.0
var _soaring_birds: Array[Node3D] = []
var _soaring_centers: Array[Vector3] = []


func _ready() -> void:
	_build_perched_bird("PerchedBird_0", Vector3(-99.4, 2.715, -6.8), -140.0, Color("5ca4d9"))
	_build_perched_bird("PerchedBird_1", Vector3(12.03, 6.82, 175.39), -18.0, Color("e58b42"))
	_build_perched_bird("PerchedBird_2", Vector3(92.55, 1.81, 64.06), 0.0, Color("5ca4d9"))

	var centers: Array[Vector3] = [
		Vector3(-52.0, 28.0, 76.0),
		Vector3(-42.0, 29.5, 82.0),
		Vector3(-30.0, 28.5, 88.0),
		Vector3(-18.0, 30.0, 94.0),
		Vector3(-6.0, 29.0, 102.0),
	]
	for i in range(centers.size()):
		_build_soaring_bird("SoaringBird_%d" % i, centers[i], i)


func _process(delta: float) -> void:
	var tree := get_tree()
	if tree != null and tree.current_scene != null and tree.current_scene.name == "CaptureScreens":
		return
	_bird_time += delta * 2.0
	for i in range(_soaring_birds.size()):
		var bird := _soaring_birds[i]
		var center := _soaring_centers[i]
		var angle := _bird_time * 0.35 + float(i) * 1.25
		bird.position = center + Vector3(cos(angle) * 4.5, 0.0, sin(angle) * 4.5)
		bird.rotation = Vector3(deg_to_rad(18.0), -angle, deg_to_rad(-14.0))
		for side in [-1.0, 1.0]:
			var wing_pivot := bird.get_node_or_null("WingPivot_%d" % int(side)) as Node3D
			if wing_pivot != null:
				wing_pivot.rotation.z = side * (deg_to_rad(22.0) + sin(_bird_time * 3.2 + float(i)) * 0.28)
	for i in range(3):
		var head := get_node_or_null("PerchedBird_%d/BirdHead" % i) as Node3D
		if head != null:
			head.rotation.y = sin(_bird_time * 1.5 + float(i)) * 0.12


func _build_perched_bird(bird_name: String, pos: Vector3, yaw_deg: float, body_color: Color) -> Node3D:
	var bird := Node3D.new()
	bird.name = bird_name
	bird.position = pos
	bird.rotation.y = deg_to_rad(yaw_deg)
	add_child(bird)

	_add_mesh(bird, "BirdBody", _sphere(0.09, 0.18, 12, 8), Vector3(0.0, 0.11, 0.0), body_color)
	_add_mesh(bird, "BirdHead", _sphere(0.065, 0.13, 12, 8), Vector3(0.0, 0.21, -0.08), body_color.lightened(0.12))
	_add_mesh(bird, "BirdBeak", _cylinder(0.004, 0.022, 0.06, 8), Vector3(0.0, 0.21, -0.165), Color("f2a93b"), Vector3(deg_to_rad(-90.0), 0.0, 0.0))
	_add_mesh(bird, "BirdTail", _box(Vector3(0.06, 0.024, 0.11)), Vector3(0.0, 0.13, 0.12), body_color.darkened(0.22), Vector3(deg_to_rad(22.0), 0.0, 0.0))
	return bird


func _build_soaring_bird(bird_name: String, center_pos: Vector3, idx: int) -> Node3D:
	var bird := Node3D.new()
	bird.name = bird_name
	bird.position = center_pos
	bird.rotation = Vector3(deg_to_rad(18.0), deg_to_rad(-25.0) - float(idx) * 0.15, deg_to_rad(-14.0))
	add_child(bird)

	_add_mesh(bird, "BirdBody", _sphere(0.22, 0.64, 12, 8), Vector3.ZERO, Color("f7f4eb"), Vector3(deg_to_rad(90.0), 0.0, 0.0))
	_add_mesh(bird, "BirdTail", _box(Vector3(0.28, 0.045, 0.26)), Vector3(0.0, 0.0, 0.34), Color("526b87"), Vector3(deg_to_rad(-14.0), 0.0, 0.0))
	for side in [-1.0, 1.0]:
		var side_idx := int(side)
		var wing_pivot := Node3D.new()
		wing_pivot.name = "WingPivot_%d" % side_idx
		wing_pivot.position = Vector3(side * 0.14, 0.03, -0.02)
		wing_pivot.rotation.z = side * deg_to_rad(22.0)
		bird.add_child(wing_pivot)
		_add_mesh(wing_pivot, "Wing", _box(Vector3(0.96, 0.055, 0.34)), Vector3(side * 0.46, 0.0, 0.0), Color("7393b3"), Vector3(0.0, 0.0, side * deg_to_rad(12.0)))
	_soaring_birds.append(bird)
	_soaring_centers.append(center_pos)
	return bird


func _add_mesh(parent: Node3D, node_name: String, mesh: Mesh, pos: Vector3, color: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.material_override = STYLIZED_MATERIALS.create_toon_material(color)
	parent.add_child(mi)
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
