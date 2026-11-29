## Interactable neighbourhood friend NPC backed by external dialogue JSON.
class_name FriendNpc
extends StaticBody3D

const DIALOGUE_PATH := "res://data/dialogue/neighborhood_dialogue.json"

static var _dialogue_cache: Dictionary = {}

var _line_index := 0


func _process(delta: float) -> void:
	var tree := get_tree()
	if tree != null and tree.current_scene != null and tree.current_scene.name == "CaptureScreens":
		return
	var chibi := get_node_or_null("CharacterVisual") as ChibiCharacter
	if chibi != null:
		chibi.set_motion_state(&"idle", 0.0, delta)


func get_interaction_prompt() -> String:
	return "Talk to %s [E]" % name


func interact(actor: Node = null) -> void:
	_line_index = trigger_npc_dialogue(self, actor, _line_index)


static func trigger_npc_dialogue(npc: Node3D, actor: Node, line_index: int) -> int:
	if actor is Node3D:
		var d := (actor as Node3D).global_position - npc.global_position
		if Vector2(d.x, d.z).length() > 0.05:
			npc.global_rotation.y = atan2(-d.x, -d.z)

	var entry := get_dialogue_entry(npc.name)
	var speaker := str(entry.get("speaker", npc.name))
	var hud := _find_hud(npc)

	if npc.name == "Shizuka":
		if bool(GameState.get_flag("has_sheet_music", false)) and not bool(GameState.get_flag("sheet_music_delivered", false)):
			var music_quest := GameState.get_quest_definition("shizuka_sheet_music")
			GameState.set_flag("sheet_music_delivered", true)
			EventBus.toast_requested.emit("Quest Complete: Shizuka's Lost Sheet Music!")
			var music_reward_line := str(music_quest.get(
				"shizuka_music_reward_line",
				"My violin sheet music! You found it in Cherry Blossom Park—now I can practice my recital, thank you Nobita!"
			))
			if hud != null and hud.has_method("show_dialogue"):
				hud.call("show_dialogue", speaker, music_reward_line)
			EventBus.dialogue_requested.emit(speaker, music_reward_line)
			return line_index
		elif bool(GameState.get_flag("cat_rescued", false)):
			var cat_quest := GameState.get_quest_definition("lost_cat_river")
			var reward_line := str(cat_quest.get(
				"shizuka_reward_line",
				"Oh, you found Mii-chan by the river bridge! Thank you so much, Nobita!"
			))
			if hud != null and hud.has_method("show_dialogue"):
				hud.call("show_dialogue", speaker, reward_line)
			EventBus.dialogue_requested.emit(speaker, reward_line)
			return line_index
		elif bool(GameState.get_flag("sheet_music_delivered", false)):
			var music_quest := GameState.get_quest_definition("shizuka_sheet_music")
			var music_reward_line := str(music_quest.get(
				"shizuka_music_reward_line",
				"My violin sheet music! You found it in Cherry Blossom Park—now I can practice my recital, thank you Nobita!"
			))
			if hud != null and hud.has_method("show_dialogue"):
				hud.call("show_dialogue", speaker, music_reward_line)
			EventBus.dialogue_requested.emit(speaker, music_reward_line)
			return line_index

	if npc.name == "Doraemon" and bool(GameState.get_flag("has_dorayaki", false)):
		var dorayaki_quest := GameState.get_quest_definition("dorayaki_run")
		if not bool(GameState.get_flag("dorayaki_delivered", false)):
			GameState.set_flag("dorayaki_delivered", true)
			var quest_title := str(dorayaki_quest.get("title", "Dorayaki Run for Doraemon"))
			EventBus.toast_requested.emit("Quest Complete: %s!" % quest_title)
		var reward_line := str(dorayaki_quest.get(
			"doraemon_reward_line",
			"Yummy!! Fresh dorayaki from the Bakery! You're the best friend ever, Nobita!"
		))
		if hud != null and hud.has_method("show_dialogue"):
			hud.call("show_dialogue", speaker, reward_line)
		EventBus.dialogue_requested.emit(speaker, reward_line)
		return line_index

	if npc.name == "Hattori" and bool(GameState.get_flag("has_ninja_scroll", false)):
		var scroll_quest := GameState.get_quest_definition("ninja_scroll_hill")
		if not bool(GameState.get_flag("ninja_scroll_delivered", false)):
			GameState.set_flag("ninja_scroll_delivered", true)
			EventBus.toast_requested.emit("Quest Complete: Hattori's Hilltop Ninja Scroll!")
		var hattori_reward_line := str(scroll_quest.get(
			"hattori_reward_line",
			"Nin-nin! You retrieved my secret ninja scroll from Ura-yama Hilltop and flew up to the roof! True shinobi skill, de gozaru!"
		))
		if hud != null and hud.has_method("show_dialogue"):
			hud.call("show_dialogue", speaker, hattori_reward_line)
		EventBus.dialogue_requested.emit(speaker, hattori_reward_line)
		return line_index

	if npc.name == "Gian" and bool(GameState.get_flag("has_concert_ticket", false)):
		var concert_quest := GameState.get_quest_definition("gian_concert")
		if not bool(GameState.get_flag("concert_ticket_delivered", false)):
			GameState.set_flag("concert_ticket_delivered", true)
			EventBus.toast_requested.emit("Quest Complete: Gian's Open Lot Recital!")
		var gian_reward_line := str(concert_quest.get(
			"gian_reward_line",
			"BOEeee~ ♪ You brought the VIP ticket to my Open Lot solo recital, Nobita?! My heart is full—I'll sing my three-hour encore just for you!!"
		))
		if hud != null and hud.has_method("show_dialogue"):
			hud.call("show_dialogue", speaker, gian_reward_line)
		EventBus.dialogue_requested.emit(speaker, gian_reward_line)
		return line_index

	if npc.name == "Pako" and bool(GameState.get_flag("has_perman_badge", false)):
		var patrol_quest := GameState.get_quest_definition("perman_patrol_badge")
		if not bool(GameState.get_flag("perman_badge_delivered", false)):
			GameState.set_flag("perman_badge_delivered", true)
			EventBus.toast_requested.emit("Quest Complete: Perman Rooftop Patrol Badge!")
		var pako_reward_line := str(patrol_quest.get(
			"pako_reward_line",
			"You flew all the way up to the Elementary School roof and brought back the Perman Star Badge! You're an honorary Perman team member, Nobita!"
		))
		if hud != null and hud.has_method("show_dialogue"):
			hud.call("show_dialogue", speaker, pako_reward_line)
		EventBus.dialogue_requested.emit(speaker, pako_reward_line)
		return line_index

	if npc.name == "Kenichi" and bool(GameState.get_flag("has_homework_notebook", false)):
		var hw_quest := GameState.get_quest_definition("homework_help")
		if not bool(GameState.get_flag("homework_delivered", false)):
			GameState.set_flag("homework_delivered", true)
			EventBus.toast_requested.emit("Quest Complete: After-School Homework Help!")
		var kenichi_reward_line := str(hw_quest.get(
			"kenichi_reward_line",
			"You found our math homework workbook outside the Bookstore, Nobita! Now we can finish before sunset and play with Hattori!"
		))
		if hud != null and hud.has_method("show_dialogue"):
			hud.call("show_dialogue", speaker, kenichi_reward_line)
		EventBus.dialogue_requested.emit(speaker, kenichi_reward_line)
		return line_index

	if npc.name == "Suneo" and bool(GameState.get_flag("has_rc_plane", false)):
		var rc_quest := GameState.get_quest_definition("suneo_bragging")
		if not bool(GameState.get_flag("rc_plane_delivered", false)):
			GameState.set_flag("rc_plane_delivered", true)
			EventBus.toast_requested.emit("Quest Complete: Suneo's Bragging Challenge!")
		var suneo_reward_line := str(rc_quest.get(
			"suneo_reward_line",
			"W-what?! A custom Doraemon Super Jet model?! Okay, okay, Nobita—I admit that's even cooler than my imported RC plane!"
		))
		if hud != null and hud.has_method("show_dialogue"):
			hud.call("show_dialogue", speaker, suneo_reward_line)
		EventBus.dialogue_requested.emit(speaker, suneo_reward_line)
		return line_index

	if npc.name == "Kemumaki" and bool(GameState.get_flag("has_hanami_basket", false)):
		var fest_quest := GameState.get_quest_definition("cherry_blossom_festival")
		if not bool(GameState.get_flag("hanami_basket_delivered", false)):
			GameState.set_flag("hanami_basket_delivered", true)
			EventBus.toast_requested.emit("Quest Complete: Cherry Blossom Festival Picnic!")
		var kemumaki_reward_line := str(fest_quest.get(
			"kemumaki_reward_line",
			"T-tri-colored hanami dango from the Shopping Street?! Even a Koga ninja can't resist a Cherry Blossom Festival picnic with Kagechiyo—thank you, Nobita!"
		))
		if hud != null and hud.has_method("show_dialogue"):
			hud.call("show_dialogue", speaker, kemumaki_reward_line)
		EventBus.dialogue_requested.emit(speaker, kemumaki_reward_line)
		return line_index

	var lines: Array = entry.get("lines", [])
	if lines.is_empty():
		return line_index

	var safe_idx := posmod(line_index, lines.size())
	var line := str(lines[safe_idx])
	var next_idx := (safe_idx + 1) % lines.size()

	if hud != null and hud.has_method("show_dialogue"):
		hud.call("show_dialogue", speaker, line)
	EventBus.dialogue_requested.emit(speaker, line)
	return next_idx


static func get_dialogue_entry(npc_key: String) -> Dictionary:
	if _dialogue_cache.is_empty():
		if FileAccess.file_exists(DIALOGUE_PATH):
			var raw := FileAccess.get_file_as_string(DIALOGUE_PATH)
			var parsed: Variant = JSON.parse_string(raw)
			if parsed is Dictionary:
				_dialogue_cache = parsed
	var entry: Variant = _dialogue_cache.get(npc_key, {})
	return entry if entry is Dictionary else {}


static func _find_hud(node: Node) -> Node:
	var tree := node.get_tree()
	if tree == null or tree.current_scene == null:
		return null
	return tree.current_scene.find_child("HUD", true, false)
