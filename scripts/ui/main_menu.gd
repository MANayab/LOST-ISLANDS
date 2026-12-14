extends Control

var status_label: Label
var menu_column: VBoxContainer
var settings_column: VBoxContainer

func _ready() -> void:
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
	menu_column = VBoxContainer.new()
	menu_column.custom_minimum_size.x = 320
	menu_column.add_theme_constant_override("separation", 16)
	center.add_child(menu_column)
	_build_main_menu()
	_build_settings()

func _build_main_menu() -> void:
	var title := Label.new()
	title.text = "LOST ISLANDS\nTHE AWAKENING"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	menu_column.add_child(title)
	_add_button(menu_column, "Continue", _on_continue)
	_add_button(menu_column, "New Game", _on_new_game)
	_add_button(menu_column, "Settings", _show_settings)
	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	menu_column.add_child(status_label)
	status_label.text = "Foundation build — content is scheduled for later phases."

func _build_settings() -> void:
	settings_column = VBoxContainer.new()
	settings_column.custom_minimum_size.x = 320
	settings_column.add_theme_constant_override("separation", 12)
	settings_column.visible = false
	menu_column.add_child(settings_column)
	var heading := Label.new()
	heading.text = "Settings"
	heading.add_theme_font_size_override("font_size", 26)
	settings_column.add_child(heading)
	var master := _add_slider(settings_column, "Master volume", "master_volume")
	var music := _add_slider(settings_column, "Music volume", "music_volume")
	var sfx := _add_slider(settings_column, "SFX volume", "sfx_volume")
	var graphics_label := Label.new()
	graphics_label.text = "Graphics profile"
	settings_column.add_child(graphics_label)
	var graphics := OptionButton.new()
	for profile in ["Low", "Medium", "High"]:
		graphics.add_item(profile)
	graphics.select(["Low", "Medium", "High"].find(SettingsManager.settings.graphics_profile))
	settings_column.add_child(graphics)
	var reduced := CheckBox.new()
	reduced.text = "Reduce motion"
	reduced.button_pressed = SettingsManager.settings.reduced_motion
	settings_column.add_child(reduced)
	_add_button(settings_column, "Save settings", func() -> void:
		SettingsManager.settings.master_volume = master.value
		SettingsManager.settings.music_volume = music.value
		SettingsManager.settings.sfx_volume = sfx.value
		SettingsManager.settings.graphics_profile = graphics.get_item_text(graphics.selected)
		SettingsManager.settings.reduced_motion = reduced.button_pressed
		if SettingsManager.save_settings():
			_show_main_menu()
	)
	_add_button(settings_column, "Back", _show_main_menu)

func _add_slider(parent: VBoxContainer, label_text: String, key: String) -> HSlider:
	var label := Label.new()
	label.text = label_text
	parent.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = float(SettingsManager.settings.get(key, 1.0))
	parent.add_child(slider)
	return slider

func _add_button(parent: VBoxContainer, label: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size.y = 54
	button.pressed.connect(callback)
	parent.add_child(button)

func _on_continue() -> void:
	if SaveManager.has_profile():
		SaveManager.load_game()
		status_label.text = "Saved profile loaded. Island gameplay is planned for later phases." if SaveManager.profile_loaded else "No valid save found. A fresh profile is ready."
	else:
		status_label.text = "No saved journey yet. Choose New Game to create one."

func _on_new_game() -> void:
	status_label.text = "New journey saved." if SaveManager.create_new_game() else "Save failed. Check device storage."

func _show_settings() -> void:
	for child in menu_column.get_children():
		child.visible = child == settings_column
	settings_column.visible = true

func _show_main_menu() -> void:
	settings_column.visible = false
	for child in menu_column.get_children():
		if child != settings_column:
			child.visible = true

func handle_android_back() -> bool:
	if settings_column != null and settings_column.visible:
		_show_main_menu()
		return true
	return false
