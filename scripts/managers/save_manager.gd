extends Node

const SAVE_PATH := "user://save.json"
const BACKUP_PATH := "user://save.bak"
const TEMP_PATH := "user://save.tmp"
const CORRUPT_PATH := "user://save.corrupt.json"
const CORRUPT_BACKUP_PATH := "user://save.backup.corrupt.json"
const SCHEMA_VERSION := SaveSchema.CURRENT_VERSION
const MAX_SAFE_INTEGER := 9007199254740991
const AUTOSAVE_DEBOUNCE_MSEC := 750

var _autosave_pending := false
var _autosave_deadline_msec := 0
var _autosave_clock_override: Callable = Callable()
var current_data: Dictionary = {}
var revision := 0
var profile_loaded := false
var main_save_invalid := false
var main_save_preserved := false

func _process(_delta: float) -> void:
	process_autosave()

func _notification(what: int) -> void:
	if what in [
		NOTIFICATION_APPLICATION_PAUSED,
		NOTIFICATION_APPLICATION_FOCUS_OUT,
		NOTIFICATION_WM_CLOSE_REQUEST,
		NOTIFICATION_WM_GO_BACK_REQUEST
	]:
		flush_autosave(true)

func _now_msec() -> int:
	if _autosave_clock_override.is_valid():
		return int(_autosave_clock_override.call())
	return Time.get_ticks_msec()

func request_autosave() -> void:
	_autosave_pending = true
	_autosave_deadline_msec = _now_msec() + AUTOSAVE_DEBOUNCE_MSEC

func process_autosave() -> void:
	if _autosave_pending and _now_msec() >= _autosave_deadline_msec:
		flush_autosave()

func flush_autosave(force: bool = false) -> bool:
	if not _autosave_pending:
		return true
	if not force and _now_msec() < _autosave_deadline_msec:
		return false
	_autosave_pending = false
	if not save_game():
		_autosave_pending = true
		_autosave_deadline_msec = _now_msec() + AUTOSAVE_DEBOUNCE_MSEC
		push_warning("SaveManager: autosave flush failed; pending save retained for retry.")
		return false
	return true

func _default_profile() -> Dictionary:
	return SaveSchema.default_data()

func has_profile() -> bool:
	return FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(BACKUP_PATH)

func _checksum(schema: int, save_revision: int, data: Dictionary) -> String:
	var payload := {"schema_version": schema, "revision": save_revision, "data": data}
	# JSON numbers decode as floats. Normalize before hashing so saved and loaded
	# values produce the same canonical checksum.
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
	var text := file.get_as_text()
	file.close()
	var parser := JSON.new()
	if parser.parse(text) != OK:
		push_warning("SaveManager: JSON parse failed at %s (line %d)." % [path, parser.get_error_line()])
		return {}
	var parsed: Variant = parser.data
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("SaveManager: invalid save envelope at %s." % path)
		return {}
	for key in ["schema_version", "revision", "checksum", "data"]:
		if not parsed.has(key):
			push_warning("SaveManager: missing envelope field '%s' at %s." % [key, path])
			return {}
	if not _is_valid_integer(parsed.schema_version) or not _is_valid_integer(parsed.revision):
		push_warning("SaveManager: invalid version or revision at %s." % path)
		return {}
	if typeof(parsed.checksum) != TYPE_STRING or typeof(parsed.data) != TYPE_DICTIONARY:
		push_warning("SaveManager: invalid checksum or data type at %s." % path)
		return {}
	var version := int(parsed.schema_version)
	var save_revision := int(parsed.revision)
	if version > SCHEMA_VERSION:
		push_warning("SaveManager: unsupported future save schema at %s." % path)
		return {}
	if parsed.checksum != _checksum(version, save_revision, parsed.data):
		push_warning("SaveManager: checksum validation failed at %s." % path)
		return {}
	var migrated := SaveSchema.migrate_payload(parsed)
	if migrated.is_empty() or not SaveSchema.validate_data(migrated.get("data")):
		push_warning("SaveManager: schema validation or migration failed at %s." % path)
		return {}
	return migrated

func _is_valid_integer(value: Variant) -> bool:
	if typeof(value) not in [TYPE_INT, TYPE_FLOAT]:
		return false
	var number := float(value)
	return number >= 0.0 and number <= float(MAX_SAFE_INTEGER) and not is_nan(number) and not is_inf(number) and floor(number) == number

func load_game() -> Dictionary:
	main_save_invalid = false
	main_save_preserved = false
	var loaded := _read_valid(SAVE_PATH)
	if loaded.is_empty() and FileAccess.file_exists(SAVE_PATH):
		main_save_invalid = true
		main_save_preserved = _preserve_corrupt_file(SAVE_PATH, CORRUPT_PATH)
	var backup := _read_valid(BACKUP_PATH)
	if backup.is_empty() and FileAccess.file_exists(BACKUP_PATH):
		_preserve_corrupt_file(BACKUP_PATH, CORRUPT_BACKUP_PATH)
	if loaded.is_empty():
		loaded = backup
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
	return save_game()

func save_game() -> bool:
	if current_data.is_empty():
		current_data = _default_profile()
	if not SaveSchema.validate_data(current_data):
		push_warning("SaveManager: refusing to write invalid schema data.")
		return false
	if main_save_invalid and not main_save_preserved:
		push_warning("SaveManager: refusing to replace an unpreserved corrupt main save.")
		return false

	var next_revision := revision + 1
	var envelope := {
		"schema_version": SCHEMA_VERSION,
		"revision": next_revision,
		"checksum": _checksum(SCHEMA_VERSION, next_revision, current_data),
		"data": current_data.duplicate(true)
	}
	var file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(envelope, "\t"))
	file.flush()
	file.close()

	var main_path := ProjectSettings.globalize_path(SAVE_PATH)
	var backup_path := ProjectSettings.globalize_path(BACKUP_PATH)
	var temp_path := ProjectSettings.globalize_path(TEMP_PATH)
	if FileAccess.file_exists(SAVE_PATH):
		if main_save_invalid:
			if DirAccess.remove_absolute(main_path) != OK:
				DirAccess.remove_absolute(temp_path)
				return false
		else:
			if FileAccess.file_exists(BACKUP_PATH) and DirAccess.remove_absolute(backup_path) != OK:
				DirAccess.remove_absolute(temp_path)
				return false
			if DirAccess.rename_absolute(main_path, backup_path) != OK:
				DirAccess.remove_absolute(temp_path)
				return false
	if DirAccess.rename_absolute(temp_path, main_path) != OK:
		if not main_save_invalid and FileAccess.file_exists(BACKUP_PATH) and not FileAccess.file_exists(SAVE_PATH):
			DirAccess.rename_absolute(backup_path, main_path)
		return false

	revision = next_revision
	profile_loaded = true
	main_save_invalid = false
	main_save_preserved = false
	return true

func _preserve_corrupt_file(source_path: String, preferred_target: String) -> bool:
	if not FileAccess.file_exists(source_path):
		return true
	var target := preferred_target
	if FileAccess.file_exists(target):
		var suffix := 1
		while FileAccess.file_exists("%s.%d" % [preferred_target, suffix]):
			suffix += 1
		target = "%s.%d" % [preferred_target, suffix]
	return DirAccess.copy_absolute(
		ProjectSettings.globalize_path(source_path),
		ProjectSettings.globalize_path(target)
	) == OK
