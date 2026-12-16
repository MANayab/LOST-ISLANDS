extends Control

const PHASE_STATUS := "Content pending Phase 4"

func _ready() -> void:
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	column.custom_minimum_size = Vector2(320, 260)
	column.add_theme_constant_override("separation", 18)
	add_child(column)
	var title := Label.new()
	title.text = "World Map"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	column.add_child(title)
	var status := Label.new()
	status.text = PHASE_STATUS
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(status)
	var play := Button.new()
	play.text = "Play level 1"
	play.custom_minimum_size = Vector2(0, 52)
	play.pressed.connect(_on_play_level_pressed)
	column.add_child(play)
	var back := Button.new()
	back.text = "Back to Main Menu"
	back.custom_minimum_size = Vector2(0, 52)
	back.pressed.connect(_on_back_pressed)
	column.add_child(back)

func _on_play_level_pressed() -> void:
	await SceneManager.push("puzzle")

func _on_back_pressed() -> void:
	await SceneManager.clear_to_root("main_menu")
