extends MainLoop

func _initialize() -> void:
	var level = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels/level_001.json"))
	var engine = load("res://scripts/puzzle/puzzle_engine.gd").new(level, 314159)
	assert(engine.is_ready(), "PuzzleEngine must initialize under MainLoop without a SceneTree.")
	assert(engine.grid.is_valid(), "PuzzleGrid must be usable without a SceneTree.")
	print("Pure puzzle core MainLoop probe passed without a SceneTree.")

func _process(_delta: float) -> bool:
	return true
