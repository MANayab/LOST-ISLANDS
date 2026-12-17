extends GdUnitTestSuite

func _find_valid_chain(grid: PuzzleGrid) -> Array[int]:
	for first in range(grid.cells.size()):
		var first_tile := grid.get_tile(first)
		if first_tile.is_empty():
			continue
		var kind := int(first_tile.get("kind", -1))
		for second in grid.neighbors8(first):
			if int(grid.get_tile(second).get("kind", -2)) != kind:
				continue
			for third in grid.neighbors8(second):
				if third == first or third == second:
					continue
				if int(grid.get_tile(third).get("kind", -2)) != kind:
					continue
				var candidate: Array[int] = [first, second, third]
				if ChainValidator.validate(grid, candidate).valid:
					return candidate
	return []

func test_puzzle_scene_plays_valid_chain_through_real_engine() -> void:
	var previous: Variant = SettingsManager.settings.get("reduced_motion", false)
	SettingsManager.settings["reduced_motion"] = true
	var packed: PackedScene = ResourceLoader.load("res://scenes/puzzle/puzzle_screen.tscn") as PackedScene
	assert_bool(packed != null).is_true()
	var screen := packed.instantiate()
	assert_bool(screen != null).is_true()
	add_child(screen)
	await get_tree().process_frame
	assert_bool(screen.engine is PuzzleEngine).is_true()
	assert_bool(screen.board_view is PuzzleBoardView).is_true()
	var chain := _find_valid_chain(screen.engine.grid)
	assert_int(chain.size()).is_greater_equal(3)
	var old_score: int = int(screen.engine.score)
	await screen._on_chain_submitted(chain)
	assert_int(screen.engine.moves_used).is_equal(1)
	assert_int(screen.engine.score).is_greater(old_score)
	assert_bool(screen.board_view.is_playback_active()).is_false()
	screen.queue_free()
	await get_tree().process_frame
	SettingsManager.settings["reduced_motion"] = previous

func test_puzzle_scene_board_layout_and_hit_testing_in_720x1280_viewport() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(720, 1280)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	var packed: PackedScene = ResourceLoader.load("res://scenes/puzzle/puzzle_screen.tscn") as PackedScene
	assert_bool(packed != null).is_true()
	var screen := packed.instantiate()
	assert_bool(screen != null).is_true()
	viewport.add_child(screen)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_bool(screen.board_view.size.x >= 300.0).is_true()
	assert_bool(screen.board_view.size.y >= 300.0).is_true()
	screen.board_view.queue_redraw()
	await get_tree().process_frame
	var board_rect: Rect2 = screen.board_view.board_rect
	assert_bool(board_rect.size.x > 0.0).is_true()
	assert_bool(board_rect.size.y > 0.0).is_true()
	var grid: PuzzleGrid = screen.engine.grid
	var cell_size := Vector2(board_rect.size.x / float(grid.columns), board_rect.size.y / float(grid.rows))
	var cell_zero_center := board_rect.position + cell_size * 0.5
	assert_int(PuzzleGridHitTest.cell_at(cell_zero_center, board_rect, grid.rows, grid.columns)).is_equal(0)
	var center_row := int(grid.rows / 2)
	var center_column := int(grid.columns / 2)
	var board_center_cell := center_row * grid.columns + center_column
	var board_center_cell_point := board_rect.position + Vector2(
		(float(center_column) + 0.5) * cell_size.x,
		(float(center_row) + 0.5) * cell_size.y
	)
	assert_int(PuzzleGridHitTest.cell_at(board_center_cell_point, board_rect, grid.rows, grid.columns)).is_equal(board_center_cell)
	screen.queue_free()
	viewport.queue_free()
	await get_tree().process_frame

func test_puzzle_view_scripts_never_reference_economy_manager() -> void:
	var directory := DirAccess.open("res://scripts/ui/puzzle")
	assert_bool(directory != null).is_true()
	directory.list_dir_begin()
	var file_name := directory.get_next()
	while not file_name.is_empty():
		if not directory.current_is_dir() and file_name.ends_with(".gd"):
			var file := FileAccess.open("res://scripts/ui/puzzle".path_join(file_name), FileAccess.READ)
			assert_bool(file != null).is_true()
			var source := file.get_as_text()
			assert_bool(source.contains("EconomyManager")).is_false()
		file_name = directory.get_next()
	directory.list_dir_end()
