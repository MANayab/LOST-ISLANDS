extends Node

const SAVE_PATH := "user://save.json"
const BACKUP_PATH := "user://save.bak"
const TEMP_PATH := "user://save.tmp"
const CORRUPT_PATH := "user://save.corrupt.json"
const SCHEMA_VERSION := 1
const SETTINGS_PATH := "user://settings.cfg"
const DEFAULT_SETTINGS := {"master_volume": 1.0, "music_volume": 0.8, "sfx_volume": 1.0, "graphics_profile": "Medium", "reduced_motion": false}

var current_profile: Dictionary = {}
var has_loaded_profile := false
var settings: Dictionary = DEFAULT_SETTINGS.duplicate(true)
var current_data: Dictionary = {}
var revision := 0
var profile_loaded := false
var main_save_invalid := false
var ad_service: AdService
var billing_service: BillingService

func _ready() -> void:
	if name == "GameManager":
		ad_service = NullAdService.new()
		billing_service = NullBillingService.new()
	if name == "SceneManager":
		set_process_unhandled_key_input(true)

# GameManager API
func set_profile(profile: Dictionary) -> void:
	current_profile = profile.duplicate(true)
	has_loaded_profile = true

# SceneManager API
func change_scene(scene_path: String) -> void:
	if ResourceLoader.exists(scene_path):
		get_tree().change_scene_to_file(scene_path)

func _unhandled_key_input(event: InputEvent) -> void:
	if name != "SceneManager":
		return
	if OS.get_name() == "Android" and event.is_action_pressed("ui_cancel"):
		var current := get_tree().current_scene
		if current != null and current.has_method("handle_android_back") and current.handle_android_back():
			get_viewport().set_input_as_handled()
			return
		if current != null and current.scene_file_path != "res://scenes/ui/main_menu.tscn":
			change_scene("res://scenes/ui/main_menu.tscn")
		else:
			get_tree().quit()
		get_viewport().set_input_as_handled()

# SettingsManager API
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

# SaveManager API
func _default_profile() -> Dictionary:
	return {"heartlight": 0, "inventory": [], "progress": {}}

func has_profile() -> bool:
	return FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(BACKUP_PATH)

func _checksum(schema: int, save_revision: int, data: Dictionary) -> String:
	var payload := {"schema_version": schema, "revision": save_revision, "data": data}
	# JSON numbers are decoded as floats by Godot. Normalize through the same JSON
	# round-trip before hashing so saved integers and loaded numbers hash identically.
	var normalized = JSON.parse_string(JSON.stringify(payload, "", true, true))
	var canonical := JSON.stringify(normalized, "", true, true)
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(canonical.to_utf8_buffer())
	return hash.finish().hex_encode()

func _read_valid(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has_all(["schema_version", "revision", "checksum", "data"]):
		push_warning("SaveManager: invalid save envelope at %s." % path)
		return {}
	if typeof(parsed.data) != TYPE_DICTIONARY:
		push_warning("SaveManager: save data is not an object at %s." % path)
		return {}
	var version := int(parsed.schema_version)
	if version < 0 or version > SCHEMA_VERSION:
		push_warning("SaveManager: unsupported save schema at %s." % path)
		return {}
	if str(parsed.checksum) != _checksum(version, int(parsed.revision), parsed.data):
		push_warning("SaveManager: checksum validation failed at %s." % path)
		return {}
	return migrate_payload(parsed)

func migrate_payload(payload: Dictionary) -> Dictionary:
	var result := payload.duplicate(true)
	var version := int(result.get("schema_version", -1))
	while version < SCHEMA_VERSION:
		match version:
			0:
				result = _migrate_v0_to_v1(result)
			_:
				return {}
		version = int(result.get("schema_version", -1))
	return result if version == SCHEMA_VERSION else {}

func _migrate_v0_to_v1(payload: Dictionary) -> Dictionary:
	var result := payload.duplicate(true)
	var data: Dictionary = result.get("data", {}).duplicate(true)
	data["heartlight"] = data.get("heartlight", 0)
	data["inventory"] = data.get("inventory", [])
	data["progress"] = data.get("progress", {})
	result["schema_version"] = 1
	result["data"] = data
	result["checksum"] = _checksum(1, int(result.get("revision", 0)), data)
	return result

func load_game() -> Dictionary:
	var loaded := _read_valid(SAVE_PATH)
	main_save_invalid = loaded.is_empty() and FileAccess.file_exists(SAVE_PATH)
	if main_save_invalid:
		_preserve_corrupt_main()
	if loaded.is_empty():
		loaded = _read_valid(BACKUP_PATH)
	if loaded.is_empty():
		current_data = _default_profile()
		revision = 0
		profile_loaded = false
	else:
		current_data = loaded.data.duplicate(true)
		revision = int(loaded.revision)
		profile_loaded = true
	GameManager.set_profile(current_data)
	return current_data.duplicate(true)

func create_new_game() -> bool:
	current_data = _default_profile()
	revision = 0
	profile_loaded = true
	GameManager.set_profile(current_data)
	return save_game()

func save_game() -> bool:
	if current_data.is_empty():
		current_data = _default_profile()
	var next_revision := revision + 1
	var envelope := {"schema_version": SCHEMA_VERSION, "revision": next_revision, "checksum": _checksum(SCHEMA_VERSION, next_revision, current_data), "data": current_data.duplicate(true)}
	var file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(envelope, "\t"))
	file.flush()
	file.close()
	if FileAccess.file_exists(SAVE_PATH) and main_save_invalid:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	elif FileAccess.file_exists(SAVE_PATH):
		if FileAccess.file_exists(BACKUP_PATH):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(BACKUP_PATH))
		if DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE_PATH), ProjectSettings.globalize_path(BACKUP_PATH)) != OK:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(TEMP_PATH))
			return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(TEMP_PATH), ProjectSettings.globalize_path(SAVE_PATH)) != OK:
		if FileAccess.file_exists(BACKUP_PATH):
			DirAccess.rename_absolute(ProjectSettings.globalize_path(BACKUP_PATH), ProjectSettings.globalize_path(SAVE_PATH))
		return false
	revision = next_revision
	profile_loaded = true
	main_save_invalid = false
	return true

func _preserve_corrupt_main() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var target := CORRUPT_PATH
	if FileAccess.file_exists(target):
		target = "user://save.corrupt.%d.json" % Time.get_unix_time_from_system()
	DirAccess.copy_absolute(ProjectSettings.globalize_path(SAVE_PATH), ProjectSettings.globalize_path(target))
