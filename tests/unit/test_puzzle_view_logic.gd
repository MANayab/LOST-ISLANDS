extends GdUnitTestSuite

func _grid() -> PuzzleGrid:
	var grid := PuzzleGrid.new(6, 6)
	for index in range(36):
		grid.set_tile(index, {"id": index + 1, "kind": 1, "special": 0})
	return grid

func test_hit_test_maps_inner_cell_centres_and_edge_cells() -> void:
	var board := Rect2(Vector2(10, 20), Vector2(600, 600))
	assert_int(PuzzleGridHitTest.cell_at(Vector2(60, 70), board, 6, 6)).is_equal(0)
	assert_int(PuzzleGridHitTest.cell_at(Vector2(560, 570), board, 6, 6)).is_equal(35)

func test_hit_test_rejects_outer_gutter_and_outside_points() -> void:
	var board := Rect2(Vector2.ZERO, Vector2(600, 600))
	assert_int(PuzzleGridHitTest.cell_at(Vector2(2, 50), board, 6, 6)).is_equal(-1)
	assert_int(PuzzleGridHitTest.cell_at(Vector2(601, 50), board, 6, 6)).is_equal(-1)
	assert_int(PuzzleGridHitTest.cell_at(Vector2(50, -1), board, 6, 6)).is_equal(-1)

func test_chain_input_accepts_diagonal_path_and_previews_live() -> void:
	var state := PuzzleChainInputState.new()
	assert_bool(state.begin(4, 0, _grid())).is_true()
	assert_bool(state.add_cell(4, 7)).is_true()
	assert_bool(state.add_cell(4, 14)).is_true()
	assert_array(state.chain()).is_equal([0, 7, 14])

func test_chain_input_drag_back_undoes_previous_tile() -> void:
	var state := PuzzleChainInputState.new()
	state.begin(2, 0, _grid())
	state.add_cell(2, 1)
	state.add_cell(2, 2)
	assert_bool(state.add_cell(2, 1)).is_true()
	assert_array(state.chain()).is_equal([0, 1])

func test_chain_input_rejects_non_adjacent_reuse_and_extra_pointer() -> void:
	var state := PuzzleChainInputState.new()
	state.begin(7, 0, _grid())
	assert_bool(state.begin(8, 1, _grid())).is_false()
	assert_bool(state.add_cell(8, 1)).is_false()
	assert_bool(state.add_cell(7, 14)).is_false()
	assert_bool(state.add_cell(7, 0)).is_false()

func test_short_chain_release_cancels_without_submission() -> void:
	var state := PuzzleChainInputState.new()
	state.begin(1, 0, _grid())
	state.add_cell(1, 1)
	assert_array(state.release(1)).is_empty()
	assert_bool(state.is_active()).is_false()

func test_release_submits_valid_chain_and_cancel_clears_pointer() -> void:
	var state := PuzzleChainInputState.new()
	state.begin(3, 0, _grid())
	state.add_cell(3, 1)
	state.add_cell(3, 7)
	assert_array(state.release(3)).is_equal([0, 1, 7])
	assert_bool(state.is_active()).is_false()
	state.begin(9, 0, _grid())
	assert_bool(state.cancel(9)).is_true()
	assert_bool(state.is_active()).is_false()

func test_animation_timing_maps_real_engine_events_and_reduced_motion() -> void:
	var event_types := ["tile_cleared","special_created","special_triggered","gravity","refill","cascade_started","cascade_completed","shuffle"]
	for event_type in event_types:
		var normal := PuzzleAnimationTiming.duration_for(event_type,false)
		var reduced := PuzzleAnimationTiming.duration_for(event_type,true)
		assert_float(normal).is_greater(0.0)
		assert_float(reduced).is_greater(0.0)
		assert_float(reduced).is_less(normal)
	assert_float(PuzzleAnimationTiming.duration_for("tile_cleared",false)).is_equal(0.32)
	assert_float(PuzzleAnimationTiming.duration_for("tile_cleared",true)).is_equal(0.08)
	assert_float(PuzzleAnimationTiming.duration_for("special_triggered",false)).is_equal(0.38)
	assert_float(PuzzleAnimationTiming.duration_for("unknown",false)).is_equal(0.0)

func test_screen_touch_cancel_clears_active_drag() -> void:
	var board := PuzzleBoardView.new()
	board.configure(_grid(), false)
	board.input_state.begin(6, 0, _grid())
	board.active_chain = [0]
	var touch := InputEventScreenTouch.new()
	touch.index = 6
	touch.canceled = true
	board.handle_screen_touch(touch)
	assert_bool(board.input_state.is_active()).is_false()
	assert_array(board.active_chain).is_empty()
	board.free()

func test_focus_loss_clears_active_drag() -> void:
	var board := PuzzleBoardView.new()
	board.configure(_grid(), false)
	board.input_state.begin(4, 0, _grid())
	board.active_chain = [0]
	board._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_bool(board.input_state.is_active()).is_false()
	assert_array(board.active_chain).is_empty()
	board.free()

func test_reduced_motion_setting_selects_short_playback_duration() -> void:
	var previous: Variant = SettingsManager.settings.get("reduced_motion", false)
	var board := PuzzleBoardView.new()
	board.configure(_grid(), false)
	SettingsManager.settings["reduced_motion"] = false
	assert_float(board.event_duration("gravity")).is_equal(0.42)
	SettingsManager.settings["reduced_motion"] = true
	assert_bool(board.effective_reduced_motion()).is_true()
	assert_float(board.event_duration("gravity")).is_equal(0.105)
	SettingsManager.settings["reduced_motion"] = previous
	board.free()
