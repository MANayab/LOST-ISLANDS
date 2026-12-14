extends Node

const MAX_APPLIED_TRANSACTION_IDS := 1024
const MAX_SAFE_INTEGER := 9007199254740991
const RESOURCE_KEYS := ["heartlight", "materials", "artifacts", "xp"]

func apply_transaction(transaction_id: String, source: String, deltas: Dictionary) -> Dictionary:
	if not _is_valid_identifier(transaction_id, 128) or not _is_valid_identifier(source, 64):
		return _result("invalid", "invalid_transaction_metadata")
	if deltas.is_empty():
		return _result("invalid", "empty_deltas")

	var previous_data: Dictionary = SaveManager.current_data.duplicate(true)
	var candidate: Dictionary = previous_data.duplicate(true)
	if candidate.is_empty():
		candidate = SaveSchema.default_data()

	var applied_ids: Array = candidate.economy.applied_transaction_ids
	if applied_ids.has(transaction_id):
		return _result("duplicate", "transaction_already_applied")

	var next_values: Dictionary = {}
	for resource in deltas.keys():
		if typeof(resource) != TYPE_STRING or not RESOURCE_KEYS.has(resource):
			return _result("invalid", "unknown_resource")
		var delta: Variant = deltas[resource]
		if not _is_safe_integer(delta):
			return _result("invalid", "delta_must_be_finite_safe_integer")
		var current_value: Variant
		if resource == "xp":
			current_value = candidate.progression.xp
		else:
			current_value = candidate.economy.balances.get(resource, 0)
		if not _is_safe_integer(current_value):
			return _result("invalid", "stored_balance_invalid")
		var next_value := int(current_value) + int(delta)
		if next_value < 0:
			return _result("insufficient", "balance_would_be_negative")
		if next_value > MAX_SAFE_INTEGER:
			return _result("invalid", "balance_exceeds_safe_integer")
		next_values[resource] = next_value

	# Prepare the balance changes and transaction ID in one candidate snapshot.
	for resource in next_values:
		if resource == "xp":
			candidate.progression.xp = next_values[resource]
		else:
			candidate.economy.balances[resource] = next_values[resource]

	# Keep the most recent 1,024 successful transaction IDs. A duplicate inside
	# this rolling window is rejected; only IDs older than 1,024 later successes
	# can be pruned.
	while applied_ids.size() >= MAX_APPLIED_TRANSACTION_IDS:
		applied_ids.pop_front()
	applied_ids.append(transaction_id)

	if not SaveSchema.validate_data(candidate):
		return _result("invalid", "candidate_save_schema_invalid")

	SaveManager.current_data = candidate
	if not SaveManager.save_game():
		SaveManager.current_data = previous_data
		push_warning("EconomyManager: transaction persistence failed; in-memory balances were rolled back.")
		return _result("invalid", "persistence_failed")

	GameManager.set_profile(candidate)
	return _result("ok", "")

func get_balance(resource: String) -> int:
	if SaveManager.current_data.is_empty():
		return 0
	if resource == "xp":
		return int(SaveManager.current_data.progression.xp)
	return int(SaveManager.current_data.economy.balances.get(resource, 0))

func _is_valid_identifier(value: String, maximum_length: int) -> bool:
	if value.is_empty() or value.length() > maximum_length:
		return false
	var pattern := RegEx.new()
	if pattern.compile("^[A-Za-z0-9][A-Za-z0-9._:-]*$") != OK:
		return false
	return pattern.search(value) != null

func _is_safe_integer(value: Variant) -> bool:
	if typeof(value) not in [TYPE_INT, TYPE_FLOAT]:
		return false
	var number := float(value)
	return not is_nan(number) and not is_inf(number) and floor(number) == number and absf(number) <= float(MAX_SAFE_INTEGER)

func _result(status: String, reason: String) -> Dictionary:
	return {"status": status, "reason": reason}
