## Persistent game facts belong here. Keeping state data-only makes future
## quests, NPCs, and gadgets independent from scene implementation details.
extends Node

signal quest_flags_changed
signal active_gadget_changed(gadget_id: String)

const QUESTS_PATH := "res://data/quests/neighborhood_quests.json"
const GADGETS_PATH := "res://data/gadgets/doraemon_gadgets.json"

var current_time_of_day: float = 16.0
var completed_quests: Dictionary = {}
var unlocked_gadgets: Dictionary = {}
var relationships: Dictionary = {}
var quest_flags: Dictionary = {}
var active_gadget_id := "bamboo_copter"

var _quest_definitions_cache: Array = []
var _gadget_cache: Array = []


func set_flag(key: String, value: Variant = true) -> void:
	quest_flags[key] = value
	quest_flags_changed.emit()


func get_flag(key: String, default_value: Variant = false) -> Variant:
	return quest_flags.get(key, default_value)


func reset_quest_flags() -> void:
	quest_flags.clear()
	quest_flags_changed.emit()


func get_quest_definition(quest_id: String) -> Dictionary:
	if _quest_definitions_cache.is_empty() and FileAccess.file_exists(QUESTS_PATH):
		var raw := FileAccess.get_file_as_string(QUESTS_PATH)
		var parsed: Variant = JSON.parse_string(raw)
		if parsed is Dictionary and parsed.get("quests") is Array:
			_quest_definitions_cache = parsed["quests"]
	for entry in _quest_definitions_cache:
		if entry is Dictionary and str(entry.get("id", "")) == quest_id:
			return entry
	return {}


func complete_quest(quest_id: String) -> void:
	if completed_quests.has(quest_id):
		return
	completed_quests[quest_id] = true
	EventBus.quest_completed.emit(quest_id)


func is_quest_complete(quest_id: String) -> bool:
	return completed_quests.has(quest_id)


func unlock_gadget(gadget_id: String) -> void:
	if unlocked_gadgets.has(gadget_id):
		return
	unlocked_gadgets[gadget_id] = true
	EventBus.gadget_unlocked.emit(gadget_id)


func has_gadget(gadget_id: String) -> bool:
	return unlocked_gadgets.has(gadget_id)


func get_gadgets() -> Array:
	if _gadget_cache.is_empty() and FileAccess.file_exists(GADGETS_PATH):
		var raw := FileAccess.get_file_as_string(GADGETS_PATH)
		var parsed: Variant = JSON.parse_string(raw)
		if parsed is Dictionary and parsed.get("gadgets") is Array:
			_gadget_cache = parsed["gadgets"]
	return _gadget_cache


func get_active_gadget() -> Dictionary:
	var gadgets := get_gadgets()
	for entry in gadgets:
		if entry is Dictionary and str(entry.get("id", "")) == active_gadget_id:
			return entry
	if not gadgets.is_empty() and gadgets[0] is Dictionary:
		return gadgets[0]
	return {}


func cycle_active_gadget() -> Dictionary:
	var gadgets := get_gadgets()
	if gadgets.is_empty():
		return {}
	var current_idx := -1
	for i in range(gadgets.size()):
		var entry: Variant = gadgets[i]
		if entry is Dictionary and str(entry.get("id", "")) == active_gadget_id:
			current_idx = i
			break
	var next_idx := (current_idx + 1) % gadgets.size()
	var next_entry: Dictionary = gadgets[next_idx] if gadgets[next_idx] is Dictionary else {}
	active_gadget_id = str(next_entry.get("id", active_gadget_id))
	active_gadget_changed.emit(active_gadget_id)
	EventBus.toast_requested.emit("Equipped Gadget: %s" % str(get_active_gadget().get("title", active_gadget_id)))
	return next_entry


func use_small_light_on(target: Node3D) -> bool:
	if target == null:
		return false
	if not target.has_meta("original_scale"):
		target.set_meta("original_scale", target.scale)
	var orig_scale: Vector3 = target.get_meta("original_scale", Vector3.ONE)
	var shrink_now := not bool(target.get_meta("small_light_shrunk", false))
	target.set_meta("small_light_shrunk", shrink_now)
	target.scale = orig_scale * (0.45 if shrink_now else 1.0)
	EventBus.toast_requested.emit("Small Light: %s %s!" % [target.name, "shrunk" if shrink_now else "restored"])
	return shrink_now
