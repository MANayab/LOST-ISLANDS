class_name PuzzleEngine
extends RefCounted
const MAX_CASCADE_STEPS := 100
var level_data: Dictionary = {}
var grid: PuzzleGrid
var rng: PuzzleRng
var move_limit := 0
var moves_used := 0
var score := 0
var objective_progress: Dictionary = {}
var last_events: Array[Dictionary] = []
func _init(level: Dictionary = {}, seed_override: int = -1) -> void:
	if not LevelDataValidator.validate(level).valid:
		return
	level_data = level.duplicate(true)
	move_limit = int(level_data.move_limit)
	rng = PuzzleRng.new(int(level_data.seed) if seed_override < 0 else seed_override)
	grid = PuzzleGenerator.generate(int(level_data.rows), int(level_data.columns), int(level_data.tile_types), int(level_data.seed) if seed_override < 0 else seed_override, level_data.get("spark_indices", []))
	for objective in level_data.objectives:
		objective_progress[str(objective.type)] = 0
func is_ready() -> bool:
	return not level_data.is_empty() and grid != null and grid.is_valid() and rng != null
func moves_remaining() -> int:
	return maxi(0, move_limit - moves_used)
func stars_for_score() -> int:
	var thresholds: Array = level_data.get("star_thresholds", [])
	if thresholds.size() != 3:
		return 0
	if score >= int(thresholds[2]):
		return 3
	if score >= int(thresholds[1]):
		return 2
	if score >= int(thresholds[0]):
		return 1
	return 0
func objectives_complete() -> bool:
	for objective in level_data.get("objectives", []):
		if str(objective.type) != "collect_energy":
			return false
		if int(objective_progress.get("collect_energy", 0)) < int(objective.target):
			return false
	return true
func submit_chain(chain: Array) -> Dictionary:
	if not is_ready():
		return {"accepted": false, "reason": "engine_not_ready", "events": []}
	if moves_remaining() <= 0:
		return {"accepted": false, "reason": "move_limit_reached", "events": []}
	var validation := ChainValidator.validate(grid, chain)
	if not validation.valid:
		return {"accepted": false, "reason": validation.reason, "events": []}
	moves_used += 1
	last_events = []
	_emit("move_accepted", {"move": moves_used, "chain": chain.duplicate()})
	score += chain.size() * 10
	var special := _special_for_length(chain.size())
	var anchor := int(chain[chain.size() - 1])
	# An authored special at the chain endpoint keeps its identity and effect.
	if special != PuzzleGrid.SPECIAL_NONE and int(grid.get_tile(anchor).get("special", 0)) != PuzzleGrid.SPECIAL_NONE:
		special = PuzzleGrid.SPECIAL_NONE
	var activated: Array[int] = []
	var clear_list: Array[int] = []
	for index in chain:
		var tile := grid.get_tile(int(index))
		if int(tile.get("special", 0)) != PuzzleGrid.SPECIAL_NONE:
			activated.append(int(index))
		if special == PuzzleGrid.SPECIAL_NONE or int(index) != anchor:
			clear_list.append(int(index))
	if special != PuzzleGrid.SPECIAL_NONE:
		var anchor_tile := grid.get_tile(anchor)
		anchor_tile.special = special
		anchor_tile.orientation = _orientation(chain)
		grid.set_tile(anchor, anchor_tile)
		_emit("special_created", {"index": anchor, "special": special})
	for special_index in activated:
		var activated_tile := grid.get_tile(special_index)
		for affected in _special_clear_indices(special_index):
			if not clear_list.has(affected):
				clear_list.append(affected)
		_emit("special_triggered", {"index": special_index, "special": int(activated_tile.special)})
	_clear_tiles(clear_list)
	_run_cascades()
	if not PuzzleGenerator.has_valid_chain(grid):
		_shuffle()
	_emit("score_changed", {"score": score, "stars": stars_for_score()})
	if moves_remaining() == 0:
		_emit("move_limit_reached", {"score": score, "stars": stars_for_score()})
	return {"accepted": true, "reason": "", "events": last_events.duplicate(true)}
func force_shuffle_if_stuck() -> Array[Dictionary]:
	if is_ready() and not PuzzleGenerator.has_valid_chain(grid):
		last_events = []
		_shuffle()
	return last_events.duplicate(true)
func special_clear_indices(index: int) -> Array[int]:
	return _special_clear_indices(index)
func _special_for_length(length: int) -> int:
	if length >= 6:
		return PuzzleGrid.SPECIAL_PRISM
	if length == 5:
		return PuzzleGrid.SPECIAL_BLOOM
	if length == 4:
		return PuzzleGrid.SPECIAL_BURST
	return PuzzleGrid.SPECIAL_NONE
func _orientation(chain: Array) -> String:
	var first := int(chain[0])
	var last := int(chain[chain.size() - 1])
	return "row" if absi(grid.column_of(last) - grid.column_of(first)) >= absi(grid.row_of(last) - grid.row_of(first)) else "column"
func _special_clear_indices(index: int) -> Array[int]:
	var tile := grid.get_tile(index)
	var result: Array[int] = []
	if tile.is_empty():
		return result
	match int(tile.get("special", 0)):
		PuzzleGrid.SPECIAL_BURST:
			if str(tile.get("orientation", "row")) == "column":
				for row in range(grid.rows):
					result.append(grid.index_of(row, grid.column_of(index)))
			else:
				for column in range(grid.columns):
					result.append(grid.index_of(grid.row_of(index), column))
		PuzzleGrid.SPECIAL_BLOOM:
			for cell_index in range(grid.cells.size()):
				var candidate := grid.get_tile(cell_index)
				if not candidate.is_empty() and int(candidate.kind) == int(tile.kind):
					result.append(cell_index)
		PuzzleGrid.SPECIAL_PRISM:
			for row in range(grid.row_of(index) - 1, grid.row_of(index) + 2):
				for column in range(grid.column_of(index) - 1, grid.column_of(index) + 2):
					var affected := grid.index_of(row, column)
					if affected >= 0:
						result.append(affected)
		PuzzleGrid.SPECIAL_SPARK:
			result.append(index)
	return result
func _clear_tiles(indices: Array) -> void:
	var unique := {}
	for index in indices:
		if typeof(index) == TYPE_INT and int(index) >= 0 and int(index) < grid.cells.size():
			unique[int(index)] = true
	var ordered: Array[int] = []
	for index in unique.keys():
		ordered.append(int(index))
	ordered.sort()
	for index in ordered:
		var tile := grid.get_tile(index)
		if tile.is_empty():
			continue
		var energy := int(tile.get("energy_value", 1))
		if int(tile.get("special", 0)) == PuzzleGrid.SPECIAL_SPARK:
			energy = maxi(5, energy)
		objective_progress["collect_energy"] = int(objective_progress.get("collect_energy", 0)) + energy
		score += energy * 10
		grid.clear_tile(index)
		_emit("tile_cleared", {"index": index, "kind": int(tile.kind), "energy": energy})
	_emit("objective_progress", {"type": "collect_energy", "value": int(objective_progress.get("collect_energy", 0))})
	_gravity_refill()
func _gravity_refill() -> void:
	var refilled: Array[Dictionary] = []
	for column in range(grid.columns):
		var survivors: Array[Dictionary] = []
		for row in range(grid.rows - 1, -1, -1):
			var tile := grid.get_tile(grid.index_of(row, column))
			if not tile.is_empty():
				survivors.append(tile)
		for row in range(grid.rows - 1, -1, -1):
			var index := grid.index_of(row, column)
			if not survivors.is_empty():
				grid.set_tile(index, survivors.pop_front())
			else:
				var fresh := {"id": rng.next_u32(), "kind": rng.next_int(int(level_data.tile_types)), "special": PuzzleGrid.SPECIAL_NONE, "orientation": "row", "energy_value": 1}
				grid.set_tile(index, fresh)
				refilled.append({"index": index, "id": int(fresh.id), "kind": int(fresh.kind)})
	_emit("gravity", {"columns": grid.columns})
	if not refilled.is_empty():
		_emit("refill", {"tiles": refilled})
func _find_line_matches() -> Array[int]:
	var found := {}
	for row in range(grid.rows):
		var run: Array[int] = []
		var last_kind := -1
		for column in range(grid.columns):
			var index := grid.index_of(row, column)
			var tile := grid.get_tile(index)
			var kind := int(tile.get("kind", -2))
			if tile.is_empty() or kind != last_kind:
				if run.size() >= 3:
					for cell in run:
						found[cell] = true
				run = []
			last_kind = kind
			if not tile.is_empty():
				run.append(index)
		if run.size() >= 3:
			for cell in run:
				found[cell] = true
	for column in range(grid.columns):
		var run: Array[int] = []
		var last_kind := -1
		for row in range(grid.rows):
			var index := grid.index_of(row, column)
			var tile := grid.get_tile(index)
			var kind := int(tile.get("kind", -2))
			if tile.is_empty() or kind != last_kind:
				if run.size() >= 3:
					for cell in run:
						found[cell] = true
				run = []
			last_kind = kind
			if not tile.is_empty():
				run.append(index)
		if run.size() >= 3:
			for cell in run:
				found[cell] = true
	var result: Array[int] = []
	for cell in found:
		result.append(int(cell))
	result.sort()
	return result
func _run_cascades() -> void:
	for step in range(MAX_CASCADE_STEPS):
		var matches := _find_line_matches()
		if matches.is_empty():
			return
		_emit("cascade_started", {"step": step + 1, "tiles": matches.duplicate()})
		_clear_tiles(matches)
		_emit("cascade_completed", {"step": step + 1})
	_emit("cascade_limit_reached", {"limit": MAX_CASCADE_STEPS})
func _shuffle() -> void:
	var next_seed := rng.next_u32()
	grid = PuzzleGenerator.generate(int(level_data.rows), int(level_data.columns), int(level_data.tile_types), next_seed, level_data.get("spark_indices", []))
	_emit("shuffle", {"seed": next_seed, "valid_chain": PuzzleGenerator.has_valid_chain(grid)})
func _emit(kind: String, data: Dictionary = {}) -> void:
	last_events.append({"type": kind, "data": data.duplicate(true)})
