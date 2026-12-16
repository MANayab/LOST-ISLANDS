extends GdUnitTestSuite

const PUZZLE_SCRIPT_PATHS := [
	"res://scripts/ui/puzzle/animation_timing.gd",
	"res://scripts/ui/puzzle/chain_input_state.gd",
	"res://scripts/ui/puzzle/grid_hit_test.gd",
	"res://scripts/ui/puzzle/puzzle_board_view.gd",
	"res://scripts/ui/puzzle/puzzle_screen.gd"
]
const PUZZLE_SCENE_PATH := "res://scenes/puzzle/puzzle_screen.tscn"

func test_every_puzzle_ui_script_loads_without_parse_errors() -> void:
	for path in PUZZLE_SCRIPT_PATHS:
		var script: Script = ResourceLoader.load(path) as Script
		assert_bool(script != null).is_true()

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
