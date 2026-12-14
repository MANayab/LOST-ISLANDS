extends Control

var reset_dialog: ConfirmationDialog

func _ready() -> void:
	SharedUITheme.apply_to_window(get_tree().root, str(SettingsManager.settings.text_scale))
	_build_layout()

func _build_layout() -> void:
	var safe := MarginContainer.new()
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margins := Vector4i(24, 28, 24, 28)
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

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 12)
	scroll.add_child(column)

	var header := HBoxContainer.new()
	column.add_child(header)
	var back := Button.new()
	back.text = "Back"
	back.custom_minimum_size = Vector2(88, 52)
	back.pressed.connect(_on_back_pressed)
	header.add_child(back)
	var title := Label.new()
	title.text = "Settings"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(title)
	var reset := Button.new()
	reset.text = "Reset"
	reset.custom_minimum_size = Vector2(88, 52)
	reset.pressed.connect(_show_reset_confirmation)
	header.add_child(reset)

	_add_section(column, "Audio")
	_add_slider(column, "Master volume", "master_volume")
	_add_slider(column, "Music volume", "music_volume")
	_add_slider(column, "Sound effects volume", "sfx_volume")
	_add_toggle(column, "Mute all audio", "muted")

	_add_section(column, "Display and accessibility")
	_add_option(column, "Graphics quality", "graphics_profile", ["Low", "Medium", "High"])
	_add_toggle(column, "Reduced motion", "reduced_motion")
	_add_toggle(column, "Screen shake", "screen_shake")
	_add_toggle(column, "Haptic feedback", "haptics")
	_add_option(column, "Text size", "text_scale", ["Small", "Medium", "Large"])
	_add_toggle(column, "Colour-blind symbols", "colour_blind_symbols")

	_add_section(column, "Language and privacy")
	_add_option(column, "Language", "language", ["English"])
	var consent := CheckButton.new()
	consent.text = "Privacy and data choices — available in Phase 10"
	consent.disabled = true
	consent.custom_minimum_size.y = 48
	column.add_child(consent)

	reset_dialog = ConfirmationDialog.new()
	reset_dialog.title = "Reset settings?"
	reset_dialog.dialog_text = "Restore all settings to their defaults?"
	reset_dialog.ok_button_text = "Reset"
	reset_dialog.confirmed.connect(_on_reset_confirmed)
	add_child(reset_dialog)

func _add_section(parent: VBoxContainer, section_title: String) -> void:
	var label := Label.new()
	label.text = section_title
	label.add_theme_font_size_override("font_size", 20)
	parent.add_child(label)

func _add_slider(parent: VBoxContainer, label_text: String, setting_key: String) -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	parent.add_child(row)
	var heading := HBoxContainer.new()
	row.add_child(heading)
	var label := Label.new()
	label.text = label_text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(label)
	var value_label := Label.new()
	value_label.text = "%d%%" % roundi(float(SettingsManager.settings[setting_key]) * 100.0)
	heading.add_child(value_label)
	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.value = float(SettingsManager.settings[setting_key]) * 100.0
	slider.custom_minimum_size.y = 48
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(value: float) -> void:
		value_label.text = "%d%%" % roundi(value)
		SettingsManager.set_setting(setting_key, value / 100.0)
	)
	row.add_child(slider)

func _add_toggle(parent: VBoxContainer, label_text: String, setting_key: String) -> void:
	var toggle := CheckButton.new()
	toggle.text = label_text
	toggle.button_pressed = bool(SettingsManager.settings[setting_key])
	toggle.custom_minimum_size.y = 48
	toggle.toggled.connect(func(value: bool) -> void:
		SettingsManager.set_setting(setting_key, value)
	)
	parent.add_child(toggle)

func _add_option(parent: VBoxContainer, label_text: String, setting_key: String, options: Array[String]) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 48
	parent.add_child(row)
	var label := Label.new()
	label.text = label_text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	var picker := OptionButton.new()
	picker.custom_minimum_size = Vector2(144, 48)
	for option in options:
		picker.add_item(option)
	picker.select(options.find(str(SettingsManager.settings[setting_key])))
	picker.item_selected.connect(func(index: int) -> void:
		SettingsManager.set_setting(setting_key, options[index])
	)
	row.add_child(picker)

func _show_reset_confirmation() -> void:
	reset_dialog.popup_centered()

func _on_reset_confirmed() -> void:
	SettingsManager.reset_to_defaults()
	SharedUITheme.apply_to_window(get_tree().root, str(SettingsManager.settings.text_scale))
	get_tree().reload_current_scene()

func _on_back_pressed() -> void:
	await SceneManager.pop()
