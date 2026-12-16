class_name LevelDataValidator
extends RefCounted
const OBJECTIVES := ["collect_energy", "break_crystals", "clear_vines", "match_runes", "free_creatures", "connect_water"]
static func validate(data: Variant) -> Dictionary:
	var errors: Array[String] = []
	if typeof(data) != TYPE_DICTIONARY:
		return {"valid": false, "errors": ["level_must_be_object"]}
	var level: Dictionary = data
	if typeof(level.get("id")) != TYPE_STRING or str(level.get("id", "")).is_empty():
		errors.append("id_required")
	if not _int_range(level.get("schema_version"), 1, 1):
		errors.append("schema_version_must_be_1")
	if not _int_range(level.get("rows"), 6, 9):
		errors.append("rows_out_of_range")
	if not _int_range(level.get("columns"), 6, 9):
		errors.append("columns_out_of_range")
	if not _int_range(level.get("tile_types"), 6, 8):
		errors.append("tile_types_out_of_range")
	if not _int_range(level.get("seed"), 0, 2147483647):
		errors.append("seed_invalid")
	if not _int_range(level.get("move_limit"), 1, 100):
		errors.append("move_limit_invalid")
	var stars: Variant = level.get("star_thresholds")
	if typeof(stars) != TYPE_ARRAY or stars.size() != 3:
		errors.append("three_star_thresholds_required")
	else:
		var last := 0
		for value in stars:
			if not _int_range(value, 1, 1000000000) or int(value) <= last:
				errors.append("star_thresholds_must_be_positive_and_ascending")
				break
			last = int(value)
	var objectives: Variant = level.get("objectives")
	if typeof(objectives) != TYPE_ARRAY or objectives.is_empty():
		errors.append("objectives_required")
	else:
		for objective in objectives:
			if typeof(objective) != TYPE_DICTIONARY:
				errors.append("objective_must_be_object")
				continue
			var kind := str(objective.get("type", ""))
			if not OBJECTIVES.has(kind):
				errors.append("unknown_objective:" + kind)
				continue
			if not _int_range(objective.get("target"), 1, 100000):
				errors.append("objective_target_invalid:" + kind)
			var status := "implemented" if kind == "collect_energy" else "logic in Phase 3C"
			if str(objective.get("logic_status", "")) != status:
				errors.append("objective_logic_status_invalid:" + kind)
	var sparks: Variant = level.get("spark_indices", [])
	if typeof(sparks) != TYPE_ARRAY:
		errors.append("spark_indices_must_be_array")
	else:
		var maximum := int(level.get("rows", 6)) * int(level.get("columns", 6)) - 1
		for index in sparks:
			if not _int_range(index, 0, maximum):
				errors.append("spark_index_invalid")
				break
	return {"valid": errors.is_empty(), "errors": errors}
static func _int_range(value: Variant, minimum: int, maximum: int) -> bool:
	if typeof(value) not in [TYPE_INT, TYPE_FLOAT]:
		return false
	var number := float(value)
	return not is_nan(number) and not is_inf(number) and floor(number) == number and int(number) >= minimum and int(number) <= maximum
