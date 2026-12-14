extends Node

func _ready() -> void:
	_ensure_bus("Music")
	_ensure_bus("SFX")

func _ensure_bus(bus_name: String) -> int:
	var index := AudioServer.get_bus_index(bus_name)
	if index >= 0:
		return index
	AudioServer.add_bus()
	index = AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, "Master")
	return index

func apply_settings(settings: Dictionary) -> void:
	var master_index := AudioServer.get_bus_index("Master")
	var music_index := _ensure_bus("Music")
	var sfx_index := _ensure_bus("SFX")
	_set_volume(master_index, float(settings.get("master_volume", 1.0)))
	_set_volume(music_index, float(settings.get("music_volume", 0.8)))
	_set_volume(sfx_index, float(settings.get("sfx_volume", 1.0)))
	AudioServer.set_bus_mute(master_index, bool(settings.get("muted", false)))

func _set_volume(bus_index: int, linear_volume: float) -> void:
	var safe_volume := clampf(linear_volume, 0.0, 1.0)
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(safe_volume, 0.0001)))
