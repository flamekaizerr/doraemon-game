## Universal interaction entry point. Future doors, NPCs, items, and cats only
## need to implement `interact(actor)`; the player controller stays unchanged.
extends Node

const INTERACTION_DISTANCE := 3.25
const PROXIMITY_INTERACTION_DISTANCE := 2.8


func _raycast_hit(actor: Node3D, camera: Camera3D) -> Dictionary:
	if actor == null or camera == null or not actor.is_inside_tree():
		return {}
	var space_state := actor.get_world_3d().direct_space_state
	var from := camera.global_position
	var to := from + -camera.global_transform.basis.z * INTERACTION_DISTANCE
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [actor.get_rid()]
	return space_state.intersect_ray(query)


func find_best_interactable(actor: Node3D, camera: Camera3D) -> Node:
	if actor == null:
		return null
	var hit := _raycast_hit(actor, camera)
	if not hit.is_empty():
		var target := hit.collider as Node
		if target != null and target != actor and target.has_method("interact"):
			return target

	# Third-person camera raycasts often pass over or beside nearby NPCs/props,
	# so fall back to the nearest interactable within 2.8 m of the player.
	var search_root := actor.get_tree().current_scene if actor.is_inside_tree() else null
	if search_root == null:
		search_root = actor.get_parent()
	return _find_nearest_interactable(search_root, actor, PROXIMITY_INTERACTION_DISTANCE)


func get_current_prompt(actor: Node3D, camera: Camera3D) -> String:
	var target := find_best_interactable(actor, camera)
	if target == null:
		return ""
	if target.has_method("get_interaction_prompt"):
		return str(target.call("get_interaction_prompt"))
	return "Interact [E]"


func try_interact(actor: Node3D, camera: Camera3D) -> bool:
	var target := find_best_interactable(actor, camera)
	if target != null:
		target.interact(actor)
		EventBus.interaction_requested.emit(target)
		return true

	var hit := _raycast_hit(actor, camera)
	if not hit.is_empty() and hit.collider != actor:
		EventBus.toast_requested.emit("That can't be interacted with yet.")
		return false

	EventBus.toast_requested.emit("Nothing to interact with nearby.")
	return false


func _find_nearest_interactable(root: Node, actor: Node3D, max_distance: float) -> Node3D:
	if root == null:
		return null
	var nearest: Node3D = null
	var best_dist := max_distance
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var current := stack.pop_back() as Node
		for child in current.get_children():
			stack.append(child)
		if current == actor or not (current is Node3D):
			continue
		var node3d := current as Node3D
		if not node3d.is_visible_in_tree() or not node3d.has_method("interact"):
			continue
		var dist := actor.global_position.distance_to(node3d.global_position)
		if dist <= best_dist:
			best_dist = dist
			nearest = node3d
	return nearest
