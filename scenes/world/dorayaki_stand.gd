## Bakery takeaway stand holding fresh dorayaki for the Dorayaki Run quest.
class_name DorayakiStand
extends StaticBody3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")

const TABLE_WOOD := Color("b8834a")
const PLATE_WHITE := Color("f8f7f2")
const DORAYAKI_BROWN := Color("c97a36")

var _dorayaki_1: MeshInstance3D
var _dorayaki_2: MeshInstance3D


func _ready() -> void:
	_build_stand()


func set_dorayaki_taken(taken: bool) -> void:
	if _dorayaki_1 != null:
		_dorayaki_1.visible = not taken
	if _dorayaki_2 != null:
		_dorayaki_2.visible = not taken


func get_interaction_prompt() -> String:
	return "Pick Up Fresh Dorayaki [E]"


func interact(_actor: Node = null) -> void:
	if bool(GameState.get_flag("has_dorayaki", false)):
		return
	GameState.set_flag("has_dorayaki", true)
	set_dorayaki_taken(true)
	var quest := GameState.get_quest_definition("dorayaki_run")
	var pickup_line := str(quest.get(
		"pickup_dialogue",
		"Picked up a warm box of fresh dorayaki from the Bakery! Bring it to Doraemon!"
	))
	EventBus.toast_requested.emit("Picked up Fresh Dorayaki!")
	EventBus.dialogue_requested.emit("Bakery", pickup_line)


func _build_stand() -> void:
	var table_mesh := BoxMesh.new()
	table_mesh.size = Vector3(0.76, 0.72, 0.54)
	_add_mesh("StandTable", table_mesh, Vector3(0.0, 0.36, 0.0), TABLE_WOOD)

	_add_mesh("Plate", _cylinder(0.18, 0.15, 0.03, 14), Vector3(0.0, 0.755, 0.0), PLATE_WHITE)
	_dorayaki_1 = _add_mesh("Dorayaki1", _cylinder(0.085, 0.085, 0.045, 14), Vector3(-0.05, 0.815, 0.02), DORAYAKI_BROWN)
	_dorayaki_2 = _add_mesh("Dorayaki2", _cylinder(0.085, 0.085, 0.045, 14), Vector3(0.035, 0.855, -0.015), DORAYAKI_BROWN)

	var collider := CollisionShape3D.new()
	collider.name = "CollisionShape3D"
	var box := BoxShape3D.new()
	box.size = Vector3(0.76, 0.90, 0.54)
	collider.shape = box
	collider.position = Vector3(0.0, 0.45, 0.0)
	add_child(collider)


func _add_mesh(node_name: String, mesh: Mesh, pos: Vector3, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.position = pos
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
