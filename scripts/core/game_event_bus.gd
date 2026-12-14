extends Node

signal screen_changed(screen_id: String)
signal game_state_changed(previous_state: int, next_state: int)

func publish_screen_changed(screen_id: String) -> void:
	screen_changed.emit(screen_id)

func publish_game_state_changed(previous_state: int, next_state: int) -> void:
	game_state_changed.emit(previous_state, next_state)
