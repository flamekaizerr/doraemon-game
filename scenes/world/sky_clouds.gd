## Low-poly cloud layer for Phase 2. It is deliberately independent from the
## world layout so a later sky shader can replace it without scene rewiring.
extends Node3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")

@export var drift_speed := 0.75

const CLOUDS := [
	{ "position": Vector3(-55.0, 64.0, -55.0), "scale": 1.2 },
	{ "position": Vector3(30.0, 72.0, -18.0), "scale": 1.7 },
	{ "position": Vector3(75.0, 68.0, 45.0), "scale": 1.0 },
	{ "position": Vector3(-92.0, 80.0, 70.0), "scale": 1.45 },
]

const PUFFS := [
	{ "position": Vector3(-2.0, 0.0, 0.25), "scale": Vector3(2.0, 1.15, 1.45) },
	{ "position": Vector3(-0.55, 0.55, 0.0), "scale": Vector3(2.15, 1.45, 1.6) },
	{ "position": Vector3(1.15, 0.25, -0.2), "scale": Vector3(1.9, 1.25, 1.45) },
	{ "position": Vector3(2.45, -0.05, 0.15), "scale": Vector3(1.45, 0.95, 1.2) },
]


func _ready() -> void:
	for index in CLOUDS.size():
		var specification: Dictionary = CLOUDS[index]
		var cloud := Node3D.new()
		cloud.name = "Cloud%d" % (index + 1)
		cloud.position = specification.position
		cloud.scale = Vector3.ONE * specification.scale
		cloud.set_meta("drift_multiplier", 0.7 + index * 0.18)
		add_child(cloud)
		for puff_specification in PUFFS:
			_add_puff(cloud, puff_specification.position, puff_specification.scale)


func _process(delta: float) -> void:
	for cloud in get_children():
		cloud.position.x += drift_speed * cloud.get_meta("drift_multiplier") * delta
		if cloud.position.x > 202.5:
			cloud.position.x = -202.5


func _add_puff(parent: Node3D, local_position: Vector3, size: Vector3) -> void:
	var puff := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	puff.mesh = mesh
	puff.position = local_position
	puff.scale = size
	puff.material_override = STYLIZED_MATERIALS.create_toon_material(Color("f7e9f3"))
	puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(puff)
