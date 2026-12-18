extends GdUnitTestSuite

const PUZZLE_UI_DIRECTORY := "res://scripts/ui/puzzle"
const PUZZLE_SCENE_PATH := "res://scenes/puzzle/puzzle_screen.tscn"

func test_every_puzzle_ui_script_loads_without_parse_errors() -> void:
	var directory := DirAccess.open(PUZZLE_UI_DIRECTORY)
	assert_bool(directory != null).is_true()
	directory.list_dir_begin()
	var file_name := directory.get_next()
	var loaded_count := 0
	while not file_name.is_empty():
		if not directory.current_is_dir() and file_name.ends_with(".gd"):
			var script: Script = load(PUZZLE_UI_DIRECTORY.path_join(file_name)) as Script
			assert_bool(script != null).is_true()
			loaded_count += 1
		file_name = directory.get_next()
	directory.list_dir_end()
	assert_int(loaded_count).is_greater(0)

func test_puzzle_screen_scene_loads_and_instantiates_headlessly() -> void:
	var packed: PackedScene = ResourceLoader.load(PUZZLE_SCENE_PATH) as PackedScene
	assert_bool(packed != null).is_true()
	var instance := packed.instantiate()
	assert_bool(instance != null).is_true()
	add_child(instance)
	await get_tree().process_frame
	assert_bool(instance.is_inside_tree()).is_true()
	instance.queue_free()
	await get_tree().process_frame
