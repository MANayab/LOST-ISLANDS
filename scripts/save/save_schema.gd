class_name SaveSchema
extends RefCounted

const CURRENT_VERSION := 2

static func default_data() -> Dictionary:
	return {
		"profile": {
			"id": "",
			"created_at": "",
			"play_time": 0
		},
		"settings": {
			"storage": "user://settings.cfg"
		},
		"economy": {
			"balances": {"heartlight": 0},
			"applied_transaction_ids": []
		},
		"progression": {
			"xp": 0,
			"level": 1
		},
		"islands": {
			"unlocked": [],
			"restoration": {}
		},
		"creatures": {
			"collected": [],
			"friendship": {}
		},
		"quests": {
			"active": [],
			"completed": []
		},
		"daily": {
			"last_claim_utc": ""
		},
		"stats": {},
		"flags": {},
		"legacy_phase1": {}
	}

static func validate_data(value: Variant) -> bool:
	if typeof(value) != TYPE_DICTIONARY:
		return false
	var data: Dictionary = value
	for key in ["profile", "settings", "economy", "progression", "islands", "creatures", "quests", "daily", "stats", "flags", "legacy_phase1"]:
		if typeof(data.get(key)) != TYPE_DICTIONARY:
			return false

	var profile: Dictionary = data.profile
	if typeof(profile.get("id")) != TYPE_STRING or typeof(profile.get("created_at")) != TYPE_STRING:
		return false
	if not _is_non_negative_number(profile.get("play_time")):
		return false

	if typeof(data.settings.get("storage")) != TYPE_STRING:
		return false

	var economy: Dictionary = data.economy
	if typeof(economy.get("balances")) != TYPE_DICTIONARY or typeof(economy.get("applied_transaction_ids")) != TYPE_ARRAY:
		return false
	for balance in economy.balances.values():
		if not _is_non_negative_number(balance):
			return false
	for transaction_id in economy.applied_transaction_ids:
		if typeof(transaction_id) != TYPE_STRING or transaction_id.is_empty():
			return false

	var progression: Dictionary = data.progression
	if not _is_non_negative_number(progression.get("xp")) or not _is_non_negative_number(progression.get("level")):
		return false
	if typeof(data.islands.get("unlocked")) != TYPE_ARRAY or typeof(data.islands.get("restoration")) != TYPE_DICTIONARY:
		return false
	if typeof(data.creatures.get("collected")) != TYPE_ARRAY or typeof(data.creatures.get("friendship")) != TYPE_DICTIONARY:
		return false
	if typeof(data.quests.get("active")) != TYPE_ARRAY or typeof(data.quests.get("completed")) != TYPE_ARRAY:
		return false
	if typeof(data.daily.get("last_claim_utc")) != TYPE_STRING:
		return false
	return true

static func migrate_payload(payload: Dictionary) -> Dictionary:
	var result := payload.duplicate(true)
	var version_value: Variant = result.get("schema_version", -1)
	if not _is_non_negative_number(version_value):
		return {}
	var version := int(version_value)
	if float(version_value) != float(version) or version > CURRENT_VERSION:
		return {}
	while version < CURRENT_VERSION:
		match version:
			0:
				result = _migrate_v0_to_v1(result)
			1:
				result = _migrate_v1_to_v2(result)
			_:
				return {}
		if result.is_empty():
			return {}
		version = int(result.get("schema_version", -1))
	if version != CURRENT_VERSION or not validate_data(result.get("data")):
		return {}
	# The caller recalculates the envelope checksum after migration.
	result["checksum"] = ""
	return result

static func _migrate_v0_to_v1(payload: Dictionary) -> Dictionary:
	var result := payload.duplicate(true)
	var data_value: Variant = result.get("data", {})
	if typeof(data_value) != TYPE_DICTIONARY:
		return {}
	var data: Dictionary = data_value.duplicate(true)
	if typeof(data.get("heartlight", 0)) not in [TYPE_INT, TYPE_FLOAT]:
		return {}
	if typeof(data.get("inventory", [])) != TYPE_ARRAY or typeof(data.get("progress", {})) != TYPE_DICTIONARY:
		return {}
	data["heartlight"] = data.get("heartlight", 0)
	data["inventory"] = data.get("inventory", [])
	data["progress"] = data.get("progress", {})
	result["schema_version"] = 1
	result["data"] = data
	return result

static func _migrate_v1_to_v2(payload: Dictionary) -> Dictionary:
	var old_value: Variant = payload.get("data", {})
	if typeof(old_value) != TYPE_DICTIONARY:
		return {}
	var old_data: Dictionary = old_value
	if not _is_non_negative_number(old_data.get("heartlight", 0)):
		return {}
	if typeof(old_data.get("inventory", [])) != TYPE_ARRAY or typeof(old_data.get("progress", {})) != TYPE_DICTIONARY:
		return {}

	var data := default_data()
	data.economy.balances.heartlight = old_data.get("heartlight", 0)
	# Keep the complete original Phase 1 payload so no fields are silently lost
	# while the new typed sections are introduced.
	data["legacy_phase1"] = old_data.duplicate(true)
	var result := payload.duplicate(true)
	result["schema_version"] = CURRENT_VERSION
	result["data"] = data
	return result

static func _is_non_negative_number(value: Variant) -> bool:
	if typeof(value) not in [TYPE_INT, TYPE_FLOAT]:
		return false
	var number := float(value)
	return number >= 0.0 and number <= 9007199254740991.0 and not is_nan(number) and not is_inf(number)
