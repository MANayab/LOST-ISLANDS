extends Control

var status_label: Label
var quit_dialog: ConfirmationDialog

func _ready() -> void:
	_build_layout()
	quit_dialog = ConfirmationDialog.new()
	quit_dialog.dialog_text = "Quit Lost Islands?"
	quit_dialog.ok_button_text = "Quit"
	quit_dialog.confirmed.connect(SceneManager.quit_after_confirmation)
	quit_dialog.canceled.connect(_on_quit_cancelled)
	add_child(quit_dialog)
	if not SceneManager.confirm_quit_requested.is_connected(_show_quit_confirmation):
		SceneManager.confirm_quit_requested.connect(_show_quit_confirmation)

func _build_layout() -> void:
	var safe := MarginContainer.new()
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margins := Vector4i(28, 36, 28, 36)
	var safe_rect: Rect2i = DisplayServer.get_display_safe_area()
	var screen_size: Vector2i = DisplayServer.screen_get_size()
	var viewport_size: Vector2 = get_viewport_rect().size
	if safe_rect.size.x > 0 and safe_rect.size.y > 0 and screen_size.x > 0 and screen_size.y > 0:
		margins.x = maxi(margins.x, roundi(float(safe_rect.position.x) / screen_size.x * viewport_size.x))
		margins.y = maxi(margins.y, roundi(float(safe_rect.position.y) / screen_size.y * viewport_size.y))
		margins.z = maxi(margins.z, roundi(float(screen_size.x - safe_rect.end.x) / screen_size.x * viewport_size.x))
		margins.w = maxi(margins.w, roundi(float(screen_size.y - safe_rect.end.y) / screen_size.y * viewport_size.y))
	safe.add_theme_constant_override("margin_left", margins.x)
	safe.add_theme_constant_override("margin_top", margins.y)
	safe.add_theme_constant_override("margin_right", margins.z)
	safe.add_theme_constant_override("margin_bottom", margins.w)
	add_child(safe)
	var center := CenterContainer.new()
	safe.add_child(center)
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 320
	column.add_theme_constant_override("separation", 16)
	center.add_child(column)
	var title := Label.new()
	title.text = "LOST ISLANDS\nTHE AWAKENING"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	column.add_child(title)
	_add_button(column, "Continue", _on_continue)
	_add_button(column, "New Game", _on_new_game)
	_add_button(column, "World Map", _on_world_map)
	_add_button(column, "Settings", _on_settings)
	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.text = "Foundation build — content is scheduled for later phases."
	column.add_child(status_label)

func _add_button(parent: VBoxContainer, label: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size.y = 54
	button.pressed.connect(callback)
	parent.add_child(button)

func _on_continue() -> void:
	if SaveManager.has_profile():
		SaveManager.load_game()
		status_label.text = "Saved profile loaded. Gameplay content is planned for later phases." if SaveManager.profile_loaded else "No valid save found. A fresh profile is ready."
	else:
		status_label.text = "No saved journey yet. Choose New Game to create one."

func _on_new_game() -> void:
	status_label.text = "New journey saved." if SaveManager.create_new_game() else "Save failed. Check device storage."

func _on_world_map() -> void:
	await SceneManager.push("world_map")

func _on_settings() -> void:
	await SceneManager.push("settings")

func _show_quit_confirmation() -> void:
	SceneManager.modal_open = true
	quit_dialog.popup_centered()

func _on_quit_cancelled() -> void:
	SceneManager.modal_open = false

func close_back_modal() -> void:
	if quit_dialog != null and quit_dialog.visible:
		quit_dialog.hide()
	SceneManager.modal_open = false
