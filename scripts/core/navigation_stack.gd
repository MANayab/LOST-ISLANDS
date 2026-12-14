class_name NavigationStack
extends RefCounted

var entries: Array[Dictionary] = []

func push(screen_id: String, data: Dictionary = {}) -> void:
	entries.append({"screen_id": screen_id, "data": data.duplicate(true)})

func pop() -> Dictionary:
	if entries.size() <= 1:
		return {}
	return entries.pop_back()

func replace(screen_id: String, data: Dictionary = {}) -> void:
	var entry := {"screen_id": screen_id, "data": data.duplicate(true)}
	if entries.is_empty():
		entries.append(entry)
	else:
		entries[entries.size() - 1] = entry

func clear_to_root(screen_id: String, data: Dictionary = {}) -> void:
	entries.clear()
	push(screen_id, data)

func current() -> Dictionary:
	if entries.is_empty():
		return {}
	return entries.back().duplicate(true)

func depth() -> int:
	return entries.size()

func previous() -> Dictionary:
	if entries.size() <= 1:
		return {}
	return entries[entries.size() - 2].duplicate(true)
