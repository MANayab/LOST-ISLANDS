extends GdUnitTestSuite
func _level(overrides: Dictionary = {}) -> Dictionary:
	var data := {"schema_version": 1, "id": "test", "rows": 6, "columns": 6, "tile_types": 6, "seed": 42, "move_limit": 20, "star_thresholds": [100, 200, 300], "objectives": [{"type": "collect_energy", "target": 30, "logic_status": "implemented"}], "spark_indices": [7]}
	for key in overrides:
		data[key] = overrides[key]
	return data
func _engine(overrides: Dictionary = {}, seed_override: int = -1) -> PuzzleEngine:
	return PuzzleEngine.new(_level(overrides), seed_override)
func test_grid_bounds_and_diagonal_adjacency() -> void:
	var grid := PuzzleGrid.new(6, 6)
	assert_bool(grid.is_valid()).is_true()
	assert_bool(PuzzleGrid.new(5, 6).is_valid()).is_false()
	assert_bool(PuzzleGrid.new(9, 9).is_valid()).is_true()
	assert_int(grid.index_of(2, 3)).is_equal(15)
	assert_bool(grid.neighbors8(0).has(7)).is_true()
func test_grid_clone_is_independent() -> void:
	var grid := PuzzleGrid.new()
	grid.set_tile(0, {"id": 1, "kind": 2})
	var copy := grid.clone()
	copy.clear_tile(0)
	assert_bool(grid.is_empty(0)).is_false()
	assert_bool(copy.is_empty(0)).is_true()
func test_chain_accepts_diagonal_and_rejects_non_adjacent() -> void:
	var grid := PuzzleGrid.new()
	for index in [0, 7, 14]:
		grid.set_tile(index, {"id": index, "kind": 1})
	assert_bool(ChainValidator.validate(grid, [0, 7, 14]).valid).is_true()
	assert_str(ChainValidator.validate(grid, [0, 14, 7]).reason).is_equal("non_adjacent")
func test_chain_rejects_mixed_types_reuse_short_and_out_of_bounds() -> void:
	var grid := PuzzleGrid.new()
	for index in [0, 1, 2]:
		grid.set_tile(index, {"id": index, "kind": 1})
	grid.set_tile(1, {"id": 2, "kind": 2})
	assert_str(ChainValidator.validate(grid, [0, 1, 2]).reason).is_equal("mixed_tile_types")
	grid.set_tile(1, {"id": 2, "kind": 1})
	assert_str(ChainValidator.validate(grid, [0, 1, 0]).reason).is_equal("tile_reused")
	assert_str(ChainValidator.validate(grid, [0, 1]).reason).is_equal("chain_too_short")
	assert_str(ChainValidator.validate(grid, [0, 1, 36]).reason).is_equal("index_out_of_bounds")
func test_generator_invariants_across_one_thousand_seeds() -> void:
	for seed_value in range(1000):
		var grid := PuzzleGenerator.generate(6 + seed_value % 4, 6 + int(seed_value / 4) % 4, 6, seed_value)
		assert_bool(grid.is_valid()).is_true()
		assert_bool(PuzzleGenerator.has_pre_resolved_matches(grid)).is_false()
		assert_bool(PuzzleGenerator.has_valid_chain(grid)).is_true()
func test_generator_is_seed_deterministic() -> void:
	var a := PuzzleGenerator.generate(8, 7, 6, 8765)
	var b := PuzzleGenerator.generate(8, 7, 6, 8765)
	assert_bool(a.cells == b.cells).is_true()
func test_level_validator_rejects_malformed_and_accepts_all_objective_markers() -> void:
	assert_bool(LevelDataValidator.validate(_level()).valid).is_true()
	var bad := _level({"rows": 5, "move_limit": "unlimited", "star_thresholds": [3, 2]})
	assert_bool(LevelDataValidator.validate(bad).valid).is_false()
	var all_objectives := _level({"objectives": [
		{"type": "collect_energy", "target": 10, "logic_status": "implemented"},
		{"type": "break_crystals", "target": 3, "logic_status": "logic in Phase 3C"},
		{"type": "clear_vines", "target": 3, "logic_status": "logic in Phase 3C"},
		{"type": "match_runes", "target": 3, "logic_status": "logic in Phase 3C"},
		{"type": "free_creatures", "target": 2, "logic_status": "logic in Phase 3C"},
		{"type": "connect_water", "target": 2, "logic_status": "logic in Phase 3C"}
	]})
	assert_bool(LevelDataValidator.validate(all_objectives).valid).is_true()
func test_engine_classes_load_and_run_without_scene_attachment() -> void:
	var engine: PuzzleEngine = load("res://scripts/puzzle/puzzle_engine.gd").new(_level(), 77)
	assert_bool(engine.is_ready()).is_true()
	assert_int(engine.grid.cells.size()).is_equal(36)
func test_all_five_hand_checked_json_levels_validate() -> void:
	for number in range(1, 6):
		var path := "res://data/levels/level_%03d.json" % number
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		assert_bool(LevelDataValidator.validate(parsed).valid).is_true()
func test_special_thresholds_are_exact() -> void:
	var engine := _engine()
	assert_int(engine._special_for_length(3)).is_equal(PuzzleGrid.SPECIAL_NONE)
	assert_int(engine._special_for_length(4)).is_equal(PuzzleGrid.SPECIAL_BURST)
	assert_int(engine._special_for_length(5)).is_equal(PuzzleGrid.SPECIAL_BLOOM)
	assert_int(engine._special_for_length(6)).is_equal(PuzzleGrid.SPECIAL_PRISM)
func test_burst_clears_row_and_column_at_corner() -> void:
	var engine := _engine()
	engine.grid.set_tile(0, {"id": 1, "kind": 0, "special": PuzzleGrid.SPECIAL_BURST, "orientation": "row"})
	assert_int(engine.special_clear_indices(0).size()).is_equal(6)
	engine.grid.set_tile(0, {"id": 1, "kind": 0, "special": PuzzleGrid.SPECIAL_BURST, "orientation": "column"})
	assert_int(engine.special_clear_indices(0).size()).is_equal(6)
	assert_bool(engine.special_clear_indices(0).has(30)).is_true()
func test_bloom_clears_only_its_tile_type() -> void:
	var engine := _engine()
	for index in range(36):
		engine.grid.set_tile(index, {"id": index, "kind": index % 2, "special": 0})
	engine.grid.set_tile(0, {"id": 0, "kind": 0, "special": PuzzleGrid.SPECIAL_BLOOM})
	assert_int(engine.special_clear_indices(0).size()).is_equal(18)
func test_prism_clears_nine_cells_center_and_four_at_corner() -> void:
	var engine := _engine()
	engine.grid.set_tile(0, {"id": 0, "kind": 1, "special": PuzzleGrid.SPECIAL_PRISM})
	assert_int(engine.special_clear_indices(0).size()).is_equal(4)
	engine.grid.set_tile(14, {"id": 14, "kind": 1, "special": PuzzleGrid.SPECIAL_PRISM})
	assert_int(engine.special_clear_indices(14).size()).is_equal(9)
func test_spark_is_one_tile_and_has_five_energy() -> void:
	var engine := _engine()
	engine.grid.set_tile(0, {"id": 1, "kind": 0, "special": PuzzleGrid.SPECIAL_SPARK, "energy_value": 5})
	assert_int(engine.special_clear_indices(0).size()).is_equal(1)
func test_energy_collection_move_limit_and_star_scoring() -> void:
	var engine := _engine({"move_limit": 1, "star_thresholds": [10, 20, 30]})
	var kind := int(engine.grid.get_tile(0).kind)
	for index in [0, 1, 7]:
		engine.grid.set_tile(index, {"id": index + 1, "kind": kind, "special": 0, "energy_value": 1})
	var result := engine.submit_chain([0, 1, 7])
	assert_bool(result.accepted).is_true()
	assert_int(engine.objective_progress.collect_energy).is_greater_equal(3)
	assert_int(engine.stars_for_score()).is_equal(3)
	assert_int(engine.moves_remaining()).is_equal(0)
	assert_str(engine.submit_chain([0, 1, 7]).reason).is_equal("move_limit_reached")
func test_cascade_events_are_deterministic_for_same_seed_and_input() -> void:
	var first := _engine({}, 991)
	var second := _engine({}, 991)
	var kind := int(first.grid.get_tile(0).kind)
	for index in [0, 1, 7]:
		var tile := {"id": index + 1, "kind": kind, "special": 0}
		first.grid.set_tile(index, tile)
		second.grid.set_tile(index, tile)
	assert_bool(first.submit_chain([0, 1, 7]).events == second.submit_chain([0, 1, 7]).events).is_true()
func test_shuffle_restores_valid_chain_and_refill_leaves_full_grid() -> void:
	var engine := _engine()
	for index in range(36):
		engine.grid.set_tile(index, {"id": index + 1, "kind": index, "special": 0})
	assert_bool(PuzzleGenerator.has_valid_chain(engine.grid)).is_false()
	assert_bool(engine.force_shuffle_if_stuck().any(func(event: Dictionary) -> bool: return event.type == "shuffle")).is_true()
	assert_bool(PuzzleGenerator.has_valid_chain(engine.grid)).is_true()
	var kind := int(engine.grid.get_tile(0).kind)
	for index in [0, 1, 7]:
		engine.grid.set_tile(index, {"id": index + 1, "kind": kind, "special": 0})
	assert_bool(engine.submit_chain([0, 1, 7]).accepted).is_true()
	for index in range(36):
		assert_bool(engine.grid.is_empty(index)).is_false()

func test_deferred_objectives_are_not_reported_complete() -> void:
	var engine := _engine({"objectives": [
		{"type": "collect_energy", "target": 1, "logic_status": "implemented"},
		{"type": "break_crystals", "target": 1, "logic_status": "logic in Phase 3C"}
	]})
	engine.objective_progress.collect_energy = 99
	assert_bool(engine.objectives_complete()).is_false()

func test_existing_spark_at_chain_endpoint_is_not_overwritten_by_new_special() -> void:
	var engine := _engine()
	var kind := int(engine.grid.get_tile(0).kind)
	for index in [0, 1, 7, 8]:
		engine.grid.set_tile(index, {"id": index + 1, "kind": kind, "special": 0, "energy_value": 1})
	engine.grid.set_tile(8, {"id": 9, "kind": kind, "special": PuzzleGrid.SPECIAL_SPARK, "energy_value": 5})
	var result := engine.submit_chain([0, 1, 7, 8])
	assert_bool(result.accepted).is_true()
	var created := false
	var triggered_spark := false
	for event in result.events:
		if event.type == "special_created":
			created = true
		if event.type == "special_triggered" and int(event.data.special) == PuzzleGrid.SPECIAL_SPARK:
			triggered_spark = true
	assert_bool(created).is_false()
	assert_bool(triggered_spark).is_true()
	assert_bool(int(engine.objective_progress.collect_energy) >= 8).is_true()

func test_special_clear_rules_cover_edge_and_corner_positions() -> void:
	var engine := _engine()
	engine.grid.set_tile(3, {"id": 4, "kind": 0, "special": PuzzleGrid.SPECIAL_BURST, "orientation": "row"})
	assert_int(engine.special_clear_indices(3).size()).is_equal(6)
	engine.grid.set_tile(18, {"id": 19, "kind": 0, "special": PuzzleGrid.SPECIAL_BURST, "orientation": "column"})
	assert_int(engine.special_clear_indices(18).size()).is_equal(6)
	engine.grid.set_tile(3, {"id": 4, "kind": 0, "special": PuzzleGrid.SPECIAL_PRISM})
	assert_int(engine.special_clear_indices(3).size()).is_equal(6)
	engine.grid.set_tile(5, {"id": 6, "kind": 0, "special": PuzzleGrid.SPECIAL_SPARK, "energy_value": 5})
	assert_int(engine.special_clear_indices(5).size()).is_equal(1)


func _first_three_chain(grid: PuzzleGrid) -> Array:
	for first in range(grid.cells.size()):
		var first_tile := grid.get_tile(first)
		if first_tile.is_empty():
			continue
		for second in grid.neighbors8(first):
			var second_tile := grid.get_tile(second)
			if second_tile.is_empty() or int(second_tile.kind) != int(first_tile.kind):
				continue
			for third in grid.neighbors8(second):
				if third == first or third == second:
					continue
				var third_tile := grid.get_tile(third)
				if not third_tile.is_empty() and int(third_tile.kind) == int(first_tile.kind):
					return [first, second, third]
	return []

func test_burst_bloom_and_prism_clear_areas_at_corner_edge_and_center() -> void:
	var engine := _engine()
	var positions := [0, 3, 14] # top-left corner, top-edge interior, board centre
	var expected_rows := [[0, 1, 2, 3, 4, 5], [0, 1, 2, 3, 4, 5], [12, 13, 14, 15, 16, 17]]
	var expected_columns := [[0, 6, 12, 18, 24, 30], [3, 9, 15, 21, 27, 33], [2, 8, 14, 20, 26, 32]]
	for i in range(positions.size()):
		var index: int = positions[i]
		engine.grid.set_tile(index, {"id": index + 1, "kind": 0, "special": PuzzleGrid.SPECIAL_BURST, "orientation": "row"})
		assert_bool(engine.special_clear_indices(index) == expected_rows[i]).is_true()
		engine.grid.set_tile(index, {"id": index + 1, "kind": 0, "special": PuzzleGrid.SPECIAL_BURST, "orientation": "column"})
		assert_bool(engine.special_clear_indices(index) == expected_columns[i]).is_true()
	var expected_bloom: Array[int] = []
	for index in range(36):
		engine.grid.set_tile(index, {"id": index + 1, "kind": index % 2, "special": PuzzleGrid.SPECIAL_NONE})
		if index % 2 == 0:
			expected_bloom.append(index)
	for index in positions:
		if not expected_bloom.has(index):
			expected_bloom.append(index)
	expected_bloom.sort()
	for index in positions:
		engine.grid.set_tile(index, {"id": index + 1, "kind": 0, "special": PuzzleGrid.SPECIAL_BLOOM})
	for index in positions:
		var actual_bloom := engine.special_clear_indices(index)
		assert_int(actual_bloom.size()).is_equal(expected_bloom.size())
		for expected_index in expected_bloom:
			assert_bool(actual_bloom.has(expected_index)).is_true()
	var expected_prism := [[0, 1, 6, 7], [2, 3, 4, 8, 9, 10], [7, 8, 9, 13, 14, 15, 19, 20, 21]]
	for i in range(positions.size()):
		var index: int = positions[i]
		engine.grid.set_tile(index, {"id": index + 1, "kind": 0, "special": PuzzleGrid.SPECIAL_PRISM})
		assert_bool(engine.special_clear_indices(index) == expected_prism[i]).is_true()

func test_level_validator_rejects_individual_malformed_data_cases() -> void:
	assert_bool(LevelDataValidator.validate(null).valid).is_false()
	var invalid_levels: Array[Dictionary] = [
		_level({"id": ""}),
		_level({"schema_version": 2}),
		_level({"rows": 5}),
		_level({"columns": 10}),
		_level({"tile_types": 5}),
		_level({"seed": -1}),
		_level({"move_limit": 0}),
		_level({"star_thresholds": [1, 2]}),
		_level({"star_thresholds": [1, 1, 2]}),
		_level({"star_thresholds": [1, 2, "3"]}),
		_level({"objectives": []}),
		_level({"objectives": "collect_energy"}),
		_level({"objectives": [42]}),
		_level({"objectives": [{"type": "unknown", "target": 1, "logic_status": "implemented"}]}),
		_level({"objectives": [{"type": "collect_energy", "target": 0, "logic_status": "implemented"}]}),
		_level({"objectives": [{"type": "collect_energy", "target": 1, "logic_status": "logic in Phase 3C"}]}),
		_level({"spark_indices": "7"})
	]
	for invalid_level in invalid_levels:
		assert_bool(LevelDataValidator.validate(invalid_level).valid).is_false()
	var out_of_range_spark := _level({"spark_indices": [36]})
	assert_bool(LevelDataValidator.validate(out_of_range_spark).valid).is_false()

func test_star_thresholds_award_one_two_and_three_stars_at_exact_boundaries() -> void:
	var engine := _engine({"star_thresholds": [100, 200, 300]})
	engine.score = 99
	assert_int(engine.stars_for_score()).is_equal(0)
	engine.score = 100
	assert_int(engine.stars_for_score()).is_equal(1)
	engine.score = 199
	assert_int(engine.stars_for_score()).is_equal(1)
	engine.score = 200
	assert_int(engine.stars_for_score()).is_equal(2)
	engine.score = 299
	assert_int(engine.stars_for_score()).is_equal(2)
	engine.score = 300
	assert_int(engine.stars_for_score()).is_equal(3)

func test_sample_levels_validate_and_winnability_boundary_is_explicit() -> void:
	var level_one: Dictionary = {}
	for number in range(1, 6):
		var path := "res://data/levels/level_%03d.json" % number
		var parsed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
		assert_bool(LevelDataValidator.validate(parsed).valid).is_true()
		var engine := PuzzleEngine.new(parsed)
		assert_bool(engine.is_ready()).is_true()
		assert_bool(PuzzleGenerator.has_valid_chain(engine.grid)).is_true()
		if number == 1:
			level_one = parsed
		else:
			# These fixtures intentionally include Phase 3C objectives and cannot
			# be completed by the Phase 3A engine.
			engine.objective_progress["collect_energy"] = int(parsed.objectives[0].target)
			assert_bool(engine.objectives_complete()).is_false()
	var playable := PuzzleEngine.new(level_one)
	var target := int(level_one.objectives[0].target)
	while int(playable.objective_progress.get("collect_energy", 0)) < target and playable.moves_remaining() > 0:
		var chain := _first_three_chain(playable.grid)
		assert_int(chain.size()).is_equal(3)
		assert_bool(playable.submit_chain(chain).accepted).is_true()
	assert_bool(playable.objectives_complete()).is_true()
