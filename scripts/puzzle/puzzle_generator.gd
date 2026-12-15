class_name PuzzleGenerator
extends RefCounted
static func generate(rows: int, columns: int, tile_types: int, seed_value: int, spark_indices: Array = []) -> PuzzleGrid:
	var grid := PuzzleGrid.new(rows, columns)
	if not grid.is_valid() or tile_types < 6 or tile_types > 8:
		return PuzzleGrid.new(0, 0)
	var rng := PuzzleRng.new(seed_value)
	var anchor_kind := rng.next_int(tile_types)
	for index in [0, 1, columns + 1]:
		grid.set_tile(index, _tile(index + 1, anchor_kind, spark_indices.has(index)))
	var next_id := 4
	for index in range(grid.cells.size()):
		if not grid.is_empty(index):
			continue
		var candidates: Array[int] = []
		for kind in range(tile_types):
			grid.set_tile(index, _tile(next_id, kind, spark_indices.has(index)))
			if not has_pre_resolved_matches(grid):
				candidates.append(kind)
		if candidates.is_empty():
			return PuzzleGrid.new(0, 0)
		grid.set_tile(index, _tile(next_id, candidates[rng.next_int(candidates.size())], spark_indices.has(index)))
		next_id += 1
	return grid if not has_pre_resolved_matches(grid) and has_valid_chain(grid) else PuzzleGrid.new(0, 0)
static func has_pre_resolved_matches(grid: PuzzleGrid) -> bool:
	if grid == null or not grid.is_valid():
		return true
	for row in range(grid.rows):
		var count := 0
		var last_kind := -1
		for column in range(grid.columns):
			var tile := grid.get_tile(grid.index_of(row, column))
			var kind := int(tile.get("kind", -2))
			count = count + 1 if not tile.is_empty() and kind == last_kind else (1 if not tile.is_empty() else 0)
			last_kind = kind
			if count >= 3:
				return true
	for column in range(grid.columns):
		var count := 0
		var last_kind := -1
		for row in range(grid.rows):
			var tile := grid.get_tile(grid.index_of(row, column))
			var kind := int(tile.get("kind", -2))
			count = count + 1 if not tile.is_empty() and kind == last_kind else (1 if not tile.is_empty() else 0)
			last_kind = kind
			if count >= 3:
				return true
	return false
static func has_valid_chain(grid: PuzzleGrid) -> bool:
	if grid == null or not grid.is_valid():
		return false
	for start in range(grid.cells.size()):
		var tile := grid.get_tile(start)
		if tile.is_empty():
			continue
		var kind := int(tile.kind)
		var visited := {start: true}
		var queue: Array[int] = [start]
		while not queue.is_empty():
			var current: int = queue.pop_front()
			for neighbor in grid.neighbors8(current):
				var candidate := grid.get_tile(neighbor)
				if not visited.has(neighbor) and not candidate.is_empty() and int(candidate.kind) == kind:
					visited[neighbor] = true
					queue.append(neighbor)
			if visited.size() >= 3:
				return true
	return false
static func _tile(tile_id: int, kind: int, spark: bool) -> Dictionary:
	return {"id": tile_id, "kind": kind, "special": PuzzleGrid.SPECIAL_SPARK if spark else PuzzleGrid.SPECIAL_NONE, "orientation": "row", "energy_value": 5 if spark else 1}
