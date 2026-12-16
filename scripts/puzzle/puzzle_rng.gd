class_name PuzzleRng
extends RefCounted
var state: int = 1
func _init(seed_value: int = 1) -> void:
	state = seed_value & 0xffffffff
	if state == 0:
		state = 1
func next_u32() -> int:
	state = (state * 1664525 + 1013904223) & 0xffffffff
	return state
func next_int(max_exclusive: int) -> int:
	return 0 if max_exclusive <= 0 else next_u32() % max_exclusive
