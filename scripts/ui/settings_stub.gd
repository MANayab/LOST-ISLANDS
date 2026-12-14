extends Control

func _ready() -> void:
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	column.custom_minimum_size = Vector2(300, 160)
	column.add_theme_constant_override("separation", 16)
	add_child(column)
	var title := Label.new()
	title.text = "Settings"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var note := Label.new()
	note.text = "Settings controls arrive in Phase 2C-2."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(note)
	var back := Button.new()
	back.text = "Back"
	back.custom_minimum_size.y = 52
	back.pressed.connect(_on_back_pressed)
	column.add_child(back)

func _on_back_pressed() -> void:
	await SceneManager.pop()
