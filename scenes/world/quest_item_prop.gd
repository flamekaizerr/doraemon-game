## Reusable quest pickup prop (SheetMusic music stand or NinjaScroll hilltop pedestal)
## built from Godot primitive meshes and shared StylizedMaterials.
class_name QuestItemProp
extends StaticBody3D

const STYLIZED_MATERIALS := preload("res://scenes/world/stylized_materials.gd")

@export_enum("SheetMusic", "NinjaScroll", "Chikuwa", "ConcertMic", "PermanBadge", "HomeworkNotebook", "RCPlane", "HanamiBasket") var item_kind := "SheetMusic"

var _collectible_meshes: Array[MeshInstance3D] = []
var _item_taken := false


func _ready() -> void:
	_build_prop()


func set_item_taken(taken: bool) -> void:
	_item_taken = taken
	for mi in _collectible_meshes:
		if mi != null:
			mi.visible = not _item_taken


func get_interaction_prompt() -> String:
	if item_kind == "SheetMusic":
		return "Pick Up Shizuka's Sheet Music [E]"
	if item_kind == "Chikuwa":
		return "Pick Up Toasted Chikuwa [E]"
	if item_kind == "ConcertMic":
		return "Pick Up Gian's Recital Ticket [E]"
	if item_kind == "PermanBadge":
		return "Pick Up Perman Star Badge [E]"
	if item_kind == "HomeworkNotebook":
		return "Pick Up Homework Workbook [E]" if not _item_taken else "Bookstore Study Table [E]"
	if item_kind == "RCPlane":
		return "Pick Up Super Jet Toy Model [E]" if not _item_taken else "Toy Display Pedestal [E]"
	if item_kind == "HanamiBasket":
		return "Pick Up Hanami Dango Basket [E]" if not _item_taken else "Festival Sweet Stand [E]"
	return "Pick Up Hattori's Ninja Scroll [E]"


func interact(_actor: Node = null) -> void:
	if item_kind == "SheetMusic":
		if bool(GameState.get_flag("has_sheet_music", false)):
			return
		GameState.set_flag("has_sheet_music", true)
		set_item_taken(true)
		var quest := GameState.get_quest_definition("shizuka_sheet_music")
		var pickup_line := str(quest.get(
			"pickup_dialogue",
			"Found Shizuka's violin sheet music in Cherry Blossom Park! Bring it back to Shizuka!"
		))
		EventBus.toast_requested.emit("Picked up Shizuka's Sheet Music!")
		EventBus.dialogue_requested.emit("Park Music Stand", pickup_line)
	elif item_kind == "Chikuwa":
		if bool(GameState.get_flag("has_chikuwa", false)):
			return
		GameState.set_flag("has_chikuwa", true)
		set_item_taken(true)
		var quest := GameState.get_quest_definition("shishimaru_chikuwa")
		var pickup_line := str(quest.get(
			"pickup_dialogue",
			"Picked up hot toasted chikuwa fish-cakes from the Ramen Shop! Bring them to Shishimaru outside Kenichi's house!"
		))
		EventBus.toast_requested.emit("Picked up Toasted Chikuwa!")
		EventBus.dialogue_requested.emit("Ramen Shop Stand", pickup_line)
	elif item_kind == "ConcertMic":
		if bool(GameState.get_flag("has_concert_ticket", false)):
			return
		GameState.set_flag("has_concert_ticket", true)
		set_item_taken(true)
		var quest := GameState.get_quest_definition("gian_concert")
		var pickup_line := str(quest.get(
			"pickup_dialogue",
			"Picked up a front-row VIP ticket from Gian's Open Lot microphone stage! Talk to Gian if you're brave enough for his recital!"
		))
		EventBus.toast_requested.emit("Picked up Gian's Recital Ticket!")
		EventBus.dialogue_requested.emit("Open Lot Recital Stage", pickup_line)
	elif item_kind == "PermanBadge":
		if bool(GameState.get_flag("has_perman_badge", false)):
			return
		GameState.set_flag("has_perman_badge", true)
		set_item_taken(true)
		var quest := GameState.get_quest_definition("perman_patrol_badge")
		var pickup_line := str(quest.get(
			"pickup_dialogue",
			"Retrieved the golden Perman Star Badge from the Elementary School rooftop! Fly back down and deliver it to Pako (Perman 2) outside Mitsuo's house!"
		))
		EventBus.toast_requested.emit("Picked up Perman Star Badge!")
		EventBus.dialogue_requested.emit("School Rooftop Patrol Post", pickup_line)
	elif item_kind == "HomeworkNotebook":
		if not _item_taken:
			set_item_taken(true)
			GameState.set_flag("has_homework_notebook", true)
			EventBus.toast_requested.emit("Picked up the Homework Workbook! Bring it to Kenichi outside his house.")
			EventBus.dialogue_requested.emit("Bookstore Table", "You found the math homework workbook! Bring it to Kenichi before sunset.")
		else:
			EventBus.dialogue_requested.emit("Bookstore Table", "You already picked up the homework workbook for Kenichi.")
	elif item_kind == "RCPlane":
		if not _item_taken:
			set_item_taken(true)
			GameState.set_flag("has_rc_plane", true)
			EventBus.toast_requested.emit("Picked up the Super Jet Toy Model! Show it to Suneo at the Open Lot!")
			EventBus.dialogue_requested.emit("Toy Display Pedestal", "You found a sleek blue-and-gold Super Jet model! Bring it to Suneo at the Open Lot pipes.")
		else:
			EventBus.dialogue_requested.emit("Toy Display Pedestal", "You already picked up the Super Jet model for Suneo.")
	elif item_kind == "HanamiBasket":
		if not _item_taken:
			set_item_taken(true)
			GameState.set_flag("has_hanami_basket", true)
			EventBus.toast_requested.emit("Picked up the Hanami Dango Basket! Bring it to Kemumaki in Cherry Blossom Park!")
			EventBus.dialogue_requested.emit("Festival Sweet Stand", "You picked up a tray of tri-colored pink, white, and green hanami dango! Bring it to Kemumaki in Cherry Blossom Park.")
		else:
			EventBus.dialogue_requested.emit("Festival Sweet Stand", "You already picked up the hanami dango basket for the park festival.")
	else:
		if bool(GameState.get_flag("has_ninja_scroll", false)):
			return
		GameState.set_flag("has_ninja_scroll", true)
		set_item_taken(true)
		var quest := GameState.get_quest_definition("ninja_scroll_hill")
		var pickup_line := str(quest.get(
			"pickup_dialogue",
			"Found Hattori's golden ninja scroll on Ura-yama Hilltop! Fly up to Kenichi's roof to return it to Hattori!"
		))
		EventBus.toast_requested.emit("Picked up Hattori's Ninja Scroll!")
		EventBus.dialogue_requested.emit("Hilltop Shrine Pedestal", pickup_line)


func _build_prop() -> void:
	_collectible_meshes.clear()
	if item_kind == "SheetMusic":
		_build_sheet_music_stand()
	elif item_kind == "Chikuwa":
		_build_chikuwa_stand()
	elif item_kind == "ConcertMic":
		_build_concert_mic_stand()
	elif item_kind == "PermanBadge":
		_build_perman_badge_pedestal()
	elif item_kind == "HomeworkNotebook":
		_build_homework_stand()
	elif item_kind == "RCPlane":
		_build_rc_plane_stand()
	elif item_kind == "HanamiBasket":
		_build_hanami_basket_stand()
	else:
		_build_ninja_scroll_pedestal()


func _build_sheet_music_stand() -> void:
	_add_mesh("StandBase", _cylinder(0.06, 0.18, 0.06, 14), Vector3(0.0, 0.03, 0.0), Color("5c5346"))
	_add_mesh("StandStem", _cylinder(0.028, 0.028, 0.66, 12), Vector3(0.0, 0.41, 0.0), Color("5c5346"))
	# Tilt the desk backward (-22 deg around X) so its upward-facing +Z surface
	# presents ScorePage cleanly above StandDesk with >= 2.0 cm face separation.
	_add_mesh(
		"StandDesk",
		_box(Vector3(0.56, 0.38, 0.028)),
		Vector3(0.0, 0.84, -0.01),
		Color("7a5230"),
		Vector3(deg_to_rad(-22.0), 0.0, 0.0)
	)
	var score_page := _add_mesh(
		"ScorePage",
		_box(Vector3(0.44, 0.28, 0.024)),
		Vector3(0.0, 0.86, 0.04),
		Color("fffdf5"),
		Vector3(deg_to_rad(-22.0), 0.0, 0.0)
	)
	_collectible_meshes.append(score_page)
	_add_collider(Vector3(0.60, 1.05, 0.45), Vector3(0.0, 0.525, 0.0))


func _build_ninja_scroll_pedestal() -> void:
	_add_mesh("StonePedestal", _box(Vector3(0.52, 0.56, 0.52)), Vector3(0.0, 0.28, 0.0), Color("8d8b84"))
	_add_mesh("PedestalCap", _box(Vector3(0.64, 0.09, 0.64)), Vector3(0.0, 0.605, 0.0), Color("9e9c95"))
	var scroll_body := _add_mesh(
		"ScrollBody",
		_cylinder(0.072, 0.072, 0.44, 14),
		Vector3(0.0, 0.722, 0.0),
		Color("f2c641"),
		Vector3(0.0, 0.0, deg_to_rad(90.0))
	)
	var roller_l := _add_mesh(
		"ScrollRollerL",
		_cylinder(0.042, 0.042, 0.07, 12),
		Vector3(-0.255, 0.722, 0.0),
		Color("d93b38"),
		Vector3(0.0, 0.0, deg_to_rad(90.0))
	)
	var roller_r := _add_mesh(
		"ScrollRollerR",
		_cylinder(0.042, 0.042, 0.07, 12),
		Vector3(0.255, 0.722, 0.0),
		Color("d93b38"),
		Vector3(0.0, 0.0, deg_to_rad(90.0))
	)
	_collectible_meshes.append(scroll_body)
	_collectible_meshes.append(roller_l)
	_collectible_meshes.append(roller_r)
	_add_collider(Vector3(0.66, 0.88, 0.66), Vector3(0.0, 0.44, 0.0))


func _build_chikuwa_stand() -> void:
	_add_mesh("StandCrate", _box(Vector3(0.72, 0.68, 0.52)), Vector3(0.0, 0.34, 0.0), Color("a67244"))
	_add_mesh("ServingTray", _box(Vector3(0.46, 0.04, 0.34)), Vector3(0.0, 0.70, 0.0), Color("d93b38"))
	var roll_1 := _add_mesh(
		"ChikuwaRoll1",
		_cylinder(0.048, 0.048, 0.26, 12),
		Vector3(-0.045, 0.768, -0.065),
		Color("e8b86d"),
		Vector3(0.0, 0.0, deg_to_rad(90.0))
	)
	var roll_2 := _add_mesh(
		"ChikuwaRoll2",
		_cylinder(0.048, 0.048, 0.26, 12),
		Vector3(0.045, 0.768, 0.065),
		Color("e8b86d"),
		Vector3(0.0, 0.0, deg_to_rad(90.0))
	)
	_collectible_meshes.append(roll_1)
	_collectible_meshes.append(roll_2)
	_add_collider(Vector3(0.74, 0.86, 0.54), Vector3(0.0, 0.43, 0.0))


func _build_concert_mic_stand() -> void:
	_add_mesh("StageCrate", _box(Vector3(0.84, 0.22, 0.64)), Vector3(0.0, 0.11, 0.0), Color("b8834a"))
	_add_mesh("MicBase", _cylinder(0.05, 0.16, 0.05, 12), Vector3(-0.14, 0.245, 0.0), Color("3e4148"))
	_add_mesh("MicStem", _cylinder(0.022, 0.022, 0.78, 10), Vector3(-0.14, 0.66, 0.0), Color("5a6068"))
	_add_mesh("MicHead", _sphere(0.055, 0.11, 12, 8), Vector3(-0.14, 1.09, 0.0), Color("c4cbd2"))
	var ticket := _add_mesh("ConcertTicket", _box(Vector3(0.28, 0.028, 0.20)), Vector3(0.20, 0.234, 0.06), Color("f26b5e"))
	_collectible_meshes.append(ticket)
	_add_collider(Vector3(0.86, 1.18, 0.66), Vector3(0.0, 0.59, 0.0))


func _build_perman_badge_pedestal() -> void:
	_add_mesh("BadgePillar", _box(Vector3(0.50, 0.48, 0.50)), Vector3(0.0, 0.24, 0.0), Color("5c6773"))
	_add_mesh("BadgeCushion", _box(Vector3(0.58, 0.08, 0.58)), Vector3(0.0, 0.52, 0.0), Color("d94b43"))
	var badge_disc := _add_mesh(
		"BadgeDisc",
		_cylinder(0.19, 0.19, 0.06, 16),
		Vector3(0.0, 0.78, 0.0),
		Color("f5d042"),
		Vector3(deg_to_rad(90.0), 0.0, 0.0)
	)
	var badge_core := _add_mesh(
		"BadgeCore",
		_cylinder(0.10, 0.10, 0.11, 14),
		Vector3(0.0, 0.78, 0.0),
		Color("e03c3c"),
		Vector3(deg_to_rad(90.0), 0.0, 0.0)
	)
	_collectible_meshes.append(badge_disc)
	_collectible_meshes.append(badge_core)
	_add_collider(Vector3(0.62, 1.00, 0.62), Vector3(0.0, 0.50, 0.0))


func _build_homework_stand() -> void:
	_add_mesh("BookTable", _box(Vector3(0.68, 0.72, 0.48)), Vector3(0.0, 0.36, 0.0), Color("8f5e3b"))
	var notebook_cover := _add_mesh("NotebookCover", _box(Vector3(0.36, 0.04, 0.28)), Vector3(0.0, 0.74, 0.0), Color("4a90d9"))
	var notebook_page := _add_mesh("NotebookPage", _box(Vector3(0.22, 0.032, 0.16)), Vector3(0.0, 0.776, 0.0), Color("fcfaf2"))
	var pencil_prop := _add_mesh(
		"PencilProp",
		_cylinder(0.016, 0.016, 0.24, 10),
		Vector3(0.23, 0.738, 0.02),
		Color("f2c641"),
		Vector3(deg_to_rad(90.0), 0.0, 0.0)
	)
	_collectible_meshes.append(notebook_cover)
	_collectible_meshes.append(notebook_page)
	_collectible_meshes.append(pencil_prop)
	_add_collider(Vector3(0.72, 0.84, 0.52), Vector3(0.0, 0.42, 0.0))


func _build_rc_plane_stand() -> void:
	_add_mesh("DisplayPedestal", _box(Vector3(0.64, 0.68, 0.50)), Vector3(0.0, 0.34, 0.0), Color("6e7885"))
	var plane_fuselage := _add_mesh("PlaneFuselage", _box(Vector3(0.18, 0.12, 0.62)), Vector3(0.0, 0.74, 0.0), Color("2b9fe3"))
	var plane_wing := _add_mesh("PlaneWing", _box(Vector3(0.76, 0.032, 0.18)), Vector3(0.0, 0.816, -0.02), Color("f5d042"))
	var plane_tail_fin := _add_mesh("PlaneTailFin", _box(Vector3(0.04, 0.14, 0.15)), Vector3(0.0, 0.87, 0.21), Color("e03c3c"))
	_collectible_meshes.append(plane_fuselage)
	_collectible_meshes.append(plane_wing)
	_collectible_meshes.append(plane_tail_fin)
	_add_collider(Vector3(0.78, 0.96, 0.64), Vector3(0.0, 0.48, 0.0))


func _build_hanami_basket_stand() -> void:
	_add_mesh("BasketTable", _box(Vector3(0.68, 0.68, 0.48)), Vector3(0.0, 0.34, 0.0), Color("9e6b43"))
	_add_mesh("PicnicCloth", _box(Vector3(0.56, 0.032, 0.38)), Vector3(0.0, 0.696, 0.0), Color("d93b38"))
	var dango_tray := _add_mesh("DangoTray", _box(Vector3(0.38, 0.032, 0.26)), Vector3(0.0, 0.728, 0.0), Color("f5ead3"))
	var dango_pink := _add_mesh("DangoPink", _sphere(0.044, 0.088, 12, 8), Vector3(-0.11, 0.788, 0.0), Color("f48fb1"))
	var dango_white := _add_mesh("DangoWhite", _sphere(0.044, 0.088, 12, 8), Vector3(0.0, 0.788, 0.0), Color("fffdf7"))
	var dango_green := _add_mesh("DangoGreen", _sphere(0.044, 0.088, 12, 8), Vector3(0.11, 0.788, 0.0), Color("7bc47f"))
	_collectible_meshes.append(dango_tray)
	_collectible_meshes.append(dango_pink)
	_collectible_meshes.append(dango_white)
	_collectible_meshes.append(dango_green)
	_add_collider(Vector3(0.72, 0.88, 0.52), Vector3(0.0, 0.44, 0.0))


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


func _sphere(r: float, h: float, radial_segs: int, ring_count: int) -> SphereMesh:
	var sph := SphereMesh.new()
	sph.radius = r
	sph.height = h
	sph.radial_segments = radial_segs
	sph.rings = ring_count
	return sph
