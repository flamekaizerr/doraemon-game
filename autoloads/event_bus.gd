## Cross-module signals. Content modules communicate here instead of reaching
## into one another directly.
extends Node

signal player_spawned(position: Vector3)
signal player_started_moving
signal player_stopped_moving
signal flight_started
signal flight_landing_requested
signal flight_landed
signal interaction_requested(target: Node)
signal dialogue_requested(speaker: String, text: String)
signal quest_completed(quest_id: String)
signal gadget_unlocked(gadget_id: String)
signal toast_requested(message: String)
