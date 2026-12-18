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
