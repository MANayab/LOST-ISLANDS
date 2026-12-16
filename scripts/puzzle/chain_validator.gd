class_name ChainValidator
extends RefCounted
static func validate(grid: PuzzleGrid, chain: Array) -> Dictionary:
	if grid == null or not grid.is_valid():
		return _bad("invalid_grid")
	if chain.size() < 3:
		return _bad("chain_too_short")
	var seen := {}
	var kind := -1
	var previous := -1
	for raw in chain:
		if typeof(raw) != TYPE_INT:
			return _bad("index_not_integer")
		var index: int = raw
		if index < 0 or index >= grid.cells.size():
			return _bad("index_out_of_bounds")
		if seen.has(index):
			return _bad("tile_reused")
		seen[index] = true
		var tile := grid.get_tile(index)
		if tile.is_empty():
			return _bad("empty_tile")
		if kind == -1:
			kind = int(tile.kind)
		elif int(tile.kind) != kind:
			return _bad("mixed_tile_types")
		if previous >= 0 and not grid.neighbors8(previous).has(index):
			return _bad("non_adjacent")
		previous = index
	return {"valid": true, "reason": "", "kind": kind}
static func _bad(reason: String) -> Dictionary:
	return {"valid": false, "reason": reason, "kind": -1}
