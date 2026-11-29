## Drifting cherry-blossom petals circling Cherry Blossom Park and Ura-yama Hilltop.
class_name SakuraPetalDrift
extends Node3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")

var _petal_time := 0.0
var _petals: Array[MeshInstance3D] = []
var _base_positions: Array[Vector3] = []


func _ready() -> void:
	for i in range(24):
		var is_park := i < 16
		var local_idx := i if is_park else (i - 16)
		var count := 16 if is_park else 8
		var center := Vector3(-98.0, 1.55, -6.5) if is_park else Vector3(10.5, 6.25, 175.0)
		var angle := float(local_idx) * (TAU / float(count)) + 0.25
		var radius := (2.1 + float(local_idx % 4) * 0.95) if is_park else (2.0 + float(local_idx % 3) * 1.05)
		var y_offset := float(local_idx % 5) * 0.38
		var pos := center + Vector3(cos(angle) * radius, y_offset, sin(angle) * radius)

		var mi := MeshInstance3D.new()
		mi.name = "SakuraPetal_%d" % i
		var box := BoxMesh.new()
		box.size = Vector3(0.12, 0.018, 0.075)
		mi.mesh = box
		mi.position = pos
		mi.rotation = Vector3(
			deg_to_rad(20.0 + float((i * 19) % 50)),
			deg_to_rad(float((i * 43) % 360)),
			deg_to_rad(15.0 + float((i * 29) % 45))
		)
		mi.material_override = STYLIZED_MATERIALS.create_toon_material(Color("f9b8d0") if (i % 2 == 0) else Color("ffd1e3"))
		add_child(mi)
		_petals.append(mi)
		_base_positions.append(pos)


func _process(delta: float) -> void:
	var tree := get_tree()
	if tree != null and tree.current_scene != null and tree.current_scene.name == "CaptureScreens":
		return
	_petal_time += delta * 1.6
	for i in range(_petals.size()):
		_petals[i].position = _base_positions[i] + Vector3(
			sin(_petal_time + float(i)) * 0.22,
			cos(_petal_time * 0.8 + float(i) * 0.7) * 0.14,
			cos(_petal_time * 0.9 + float(i)) * 0.22
		)
		_petals[i].rotation.y += delta * 0.8
