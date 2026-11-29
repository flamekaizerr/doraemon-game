extends CanvasLayer

@onready var toast_label: Label = $MarginContainer/VBoxContainer/Toast
@onready var toast_timer: Timer = $ToastTimer
@onready var dialogue_box: PanelContainer = $DialogueBox
@onready var speaker_label: Label = $DialogueBox/VBoxContainer/SpeakerLabel
@onready var dialogue_text: Label = $DialogueBox/VBoxContainer/DialogueText
@onready var dialogue_timer: Timer = $DialogueTimer
@onready var interaction_prompt: Label = $InteractionPrompt
@onready var door_menu: PanelContainer = $DoorMenu
@onready var destination_list: VBoxContainer = $DoorMenu/VBoxContainer/DestinationList
@onready var teleport_flash: ColorRect = $TeleportFlash
@onready var quest_tracker: Label = $QuestTracker
@onready var gadget_status: Label = $GadgetStatus

var _active_door: Node = null
var _active_actor: Node3D = null
var _flash_tween: Tween


func _ready() -> void:
	EventBus.toast_requested.connect(_show_toast)
	EventBus.dialogue_requested.connect(show_dialogue)
	GameState.quest_flags_changed.connect(update_quest_tracker)
	GameState.active_gadget_changed.connect(_on_active_gadget_changed)
	update_quest_tracker()
	update_gadget_status()


func _on_active_gadget_changed(_gadget_id: String) -> void:
	update_gadget_status()


func update_gadget_status() -> void:
	if gadget_status == null:
		return
	var g := GameState.get_active_gadget()
	gadget_status.text = "Gadget [Q]: %s — %s" % [str(g.get("title", "Bamboo Copter")), str(g.get("hint", "[F] Fly"))]


func update_quest_tracker() -> void:
	if quest_tracker == null:
		return
	var cat_tag := "DONE" if bool(GameState.get_flag("cat_rescued", false)) else "TODO"
	var dor_tag := "DONE" if bool(GameState.get_flag("dorayaki_delivered", false)) else ("HAVE" if bool(GameState.get_flag("has_dorayaki", false)) else "TODO")
	var mus_tag := "DONE" if bool(GameState.get_flag("sheet_music_delivered", false)) else ("HAVE" if bool(GameState.get_flag("has_sheet_music", false)) else "TODO")
	var scr_tag := "DONE" if bool(GameState.get_flag("ninja_scroll_delivered", false)) else ("HAVE" if bool(GameState.get_flag("has_ninja_scroll", false)) else "TODO")
	var chi_tag := "DONE" if bool(GameState.get_flag("chikuwa_delivered", false)) else ("HAVE" if bool(GameState.get_flag("has_chikuwa", false)) else "TODO")
	var con_tag := "DONE" if bool(GameState.get_flag("concert_ticket_delivered", false)) else ("HAVE" if bool(GameState.get_flag("has_concert_ticket", false)) else "TODO")
	var pat_tag := "DONE" if bool(GameState.get_flag("perman_badge_delivered", false)) else ("HAVE" if bool(GameState.get_flag("has_perman_badge", false)) else "TODO")
	var hw_done := bool(GameState.get_flag("homework_delivered", false))
	var hw_have := bool(GameState.get_flag("has_homework_notebook", false))
	var hw_tag := "DONE" if hw_done else ("HAVE" if hw_have else "TODO")
	var rc_done := bool(GameState.get_flag("rc_plane_delivered", false))
	var rc_have := bool(GameState.get_flag("has_rc_plane", false))
	var rc_tag := "DONE" if rc_done else ("HAVE" if rc_have else "TODO")
	var fest_done := bool(GameState.get_flag("hanami_basket_delivered", false))
	var fest_have := bool(GameState.get_flag("has_hanami_basket", false))
	var fest_tag := "DONE" if fest_done else ("HAVE" if fest_have else "TODO")
	quest_tracker.text = "[%s] Lost Cat  [%s] Dorayaki  [%s] Sheet Music  [%s] Ninja Scroll  [%s] Chikuwa\n[%s] Concert  [%s] Patrol  [%s] Homework  [%s] RC Plane  [%s] Festival" % [cat_tag, dor_tag, mus_tag, scr_tag, chi_tag, con_tag, pat_tag, hw_tag, rc_tag, fest_tag]


func set_interaction_prompt(prompt_text: String) -> void:
	if interaction_prompt == null:
		return
	interaction_prompt.text = prompt_text
	interaction_prompt.visible = not prompt_text.is_empty()


func open_door_menu(door: Node, actor: Node3D) -> void:
	_active_door = door
	_active_actor = actor
	if destination_list != null:
		for child in destination_list.get_children():
			destination_list.remove_child(child)
			child.queue_free()
		var doors := AnywhereDoor._get_doors()
		for i in range(doors.size()):
			var entry: Dictionary = doors[i]
			var entry_id := str(entry.get("id", ""))
			var entry_title := str(entry.get("title", entry_id))
			var btn := Button.new()
			btn.name = "Destination_%s" % entry_id
			btn.text = "[%d] %s" % [i + 1, entry_title]
			btn.pressed.connect(select_door_destination.bind(entry_id))
			destination_list.add_child(btn)
	if door_menu != null:
		door_menu.visible = true


func close_door_menu() -> void:
	if door_menu != null:
		door_menu.visible = false
	_active_door = null
	_active_actor = null


func select_door_destination(destination_id: String) -> Dictionary:
	if _active_door == null or _active_actor == null:
		return {}
	var result: Dictionary = _active_door.call("teleport_actor", _active_actor, destination_id)
	_play_teleport_flash()
	close_door_menu()
	return result


func _play_teleport_flash() -> void:
	if teleport_flash == null:
		return
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	teleport_flash.visible = true
	teleport_flash.color = Color(1.0, 1.0, 1.0, 0.82)
	_flash_tween = create_tween()
	_flash_tween.tween_property(teleport_flash, "color:a", 0.0, 0.30)
	_flash_tween.tween_callback(teleport_flash.hide)


func _unhandled_key_input(event: InputEvent) -> void:
	if door_menu == null or not door_menu.visible:
		return
	var key_event := event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return
	if key_event.keycode == KEY_ESCAPE:
		close_door_menu()
		get_viewport().set_input_as_handled()
		return
	if key_event.keycode >= KEY_1 and key_event.keycode <= KEY_6:
		var idx: int = int(key_event.keycode) - int(KEY_1)
		var doors := AnywhereDoor._get_doors()
		if idx >= 0 and idx < doors.size():
			var entry: Dictionary = doors[idx]
			select_door_destination(str(entry.get("id", "")))
			get_viewport().set_input_as_handled()


func show_dialogue(speaker: String, text: String) -> void:
	speaker_label.text = speaker
	dialogue_text.text = text
	dialogue_box.visible = true
	dialogue_timer.start(6.0)
	update_quest_tracker()


func hide_dialogue() -> void:
	dialogue_timer.stop()
	dialogue_box.visible = false


func _show_toast(message: String) -> void:
	toast_label.text = message
	toast_label.show()
	toast_timer.start()
	update_quest_tracker()


func _on_toast_timer_timeout() -> void:
	toast_label.hide()


func _on_dialogue_timer_timeout() -> void:
	hide_dialogue()


func cleanup_for_quit() -> void:
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
		_flash_tween = null
	if toast_timer != null:
		toast_timer.stop()
	if dialogue_timer != null:
		dialogue_timer.stop()
