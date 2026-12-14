extends Node

const SETTINGS_PATH := "user://settings.cfg"
const DEFAULT_SETTINGS := {
	"master_volume": 1.0,
	"music_volume": 0.8,
	"sfx_volume": 1.0,
	"graphics_profile": "Medium",
	"reduced_motion": false
}

var settings: Dictionary = DEFAULT_SETTINGS.duplicate(true)

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		settings = DEFAULT_SETTINGS.duplicate(true)
		return
	for key in DEFAULT_SETTINGS:
		settings[key] = config.get_value("settings", key, DEFAULT_SETTINGS[key])

func save_settings() -> bool:
	var config := ConfigFile.new()
	for key in DEFAULT_SETTINGS:
		config.set_value("settings", key, settings.get(key, DEFAULT_SETTINGS[key]))
	return config.save(SETTINGS_PATH) == OK
