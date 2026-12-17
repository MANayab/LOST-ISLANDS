extends Control
const LEVEL_PATH := "res://data/levels/level_001.json"
const BOARD_SCRIPT := preload("res://scripts/ui/puzzle/puzzle_board_view.gd")
var engine: PuzzleEngine
var board_view: PuzzleBoardView
var _safe_root: MarginContainer
var _board_host: VBoxContainer
var _safe_margins := Vector4i(16, 24, 16, 24)
var _layout_diagnostic_printed := false
var _hud_moves: Label
var _hud_score: Label
var _star_progress: ProgressBar
var _objective: Label
var _modal_layer: ColorRect
var _modal_panel: PanelContainer
var _result_visible := false

func _ready() -> void:
	_build_interface()
	_load_level()

func _build_interface() -> void:
	_safe_root = MarginContainer.new()
	_safe_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_safe_root)
	_apply_safe_area()
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	_board_host = layout
	_safe_root.add_child(layout)
	var hud := HBoxContainer.new()
	hud.custom_minimum_size.y = 56
	layout.add_child(hud)
	_hud_moves = _make_label("Moves: --")
	hud.add_child(_hud_moves)
	_hud_score = _make_label("Score: 0")
	hud.add_child(_hud_score)
	_star_progress = ProgressBar.new()
	_star_progress.min_value = 0
	_star_progress.max_value = 100
	_star_progress.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_star_progress.custom_minimum_size = Vector2(90, 24)
	hud.add_child(_star_progress)
	var pause := Button.new()
	pause.text = "Ⅱ"
	pause.tooltip_text = "Pause"
	pause.custom_minimum_size = Vector2(56, 56)
	pause.pressed.connect(_open_pause_modal)
	hud.add_child(pause)
	board_view = BOARD_SCRIPT.new()
	board_view.name = "PuzzleBoard"
	board_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(board_view)
	board_view.chain_submitted.connect(_on_chain_submitted)
	_objective = _make_label("Collect energy: --")
	_objective.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_objective.custom_minimum_size.y = 48
	layout.add_child(_objective)
	_modal_layer = ColorRect.new()
	_modal_layer.color = Color(0,0,0,0.72)
	_modal_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.visible = false
	_modal_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_modal_layer)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(center)
	_modal_panel = PanelContainer.new()
	_modal_panel.custom_minimum_size = Vector2(280, 220)
	center.add_child(_modal_panel)

func _make_label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", 18)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label

func _apply_safe_area() -> void:
	var screen_size := DisplayServer.screen_get_size()
	var safe := DisplayServer.get_display_safe_area()
	if screen_size.x <= 0 or screen_size.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		_safe_margins = Vector4i(16, 24, 16, 24)
		_safe_root.add_theme_constant_override("margin_left", _safe_margins.x)
		_safe_root.add_theme_constant_override("margin_top", _safe_margins.y)
		_safe_root.add_theme_constant_override("margin_right", _safe_margins.z)
		_safe_root.add_theme_constant_override("margin_bottom", _safe_margins.w)
		return
	var viewport_size := get_viewport_rect().size
	var sx := viewport_size.x / float(screen_size.x)
	var sy := viewport_size.y / float(screen_size.y)
	_safe_margins = Vector4i(
		maxi(16, int(safe.position.x * sx)),
		maxi(24, int(safe.position.y * sy)),
		maxi(16, int((screen_size.x - safe.end.x) * sx)),
		maxi(24, int((screen_size.y - safe.end.y) * sy))
	)
	_safe_root.add_theme_constant_override("margin_left", _safe_margins.x)
	_safe_root.add_theme_constant_override("margin_top", _safe_margins.y)
	_safe_root.add_theme_constant_override("margin_right", _safe_margins.z)
	_safe_root.add_theme_constant_override("margin_bottom", _safe_margins.w)

func _load_level() -> void:
	var file := FileAccess.open(LEVEL_PATH, FileAccess.READ)
	if file == null:
		_show_result(false, "Level data could not be loaded.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		_show_result(false, "Level data is invalid.")
		return
	engine = PuzzleEngine.new(parsed)
	if not engine.is_ready():
		_show_result(false, "Level data is not playable.")
		return
	board_view.configure(engine.grid, bool(SettingsManager.settings.get("reduced_motion", false)))
	_refresh_hud()
	if not _layout_diagnostic_printed:
		_layout_diagnostic_printed = true
		call_deferred("_print_layout_diagnostic")

func _print_layout_diagnostic() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	print("[PuzzleLayout] viewport=%s safe_margins=(L:%d,T:%d,R:%d,B:%d) board_host_vbox=%s board_view=%s" % [
		get_viewport_rect().size,
		_safe_margins.x, _safe_margins.y, _safe_margins.z, _safe_margins.w,
		_board_host.size, board_view.size
	])

func _refresh_hud() -> void:
	if engine == null or not engine.is_ready(): return
	_hud_moves.text = "Moves: %d" % engine.moves_remaining()
	_hud_score.text = "Score: %d" % engine.score
	var thresholds: Array = engine.level_data.get("star_thresholds", [1,2,3])
	_star_progress.max_value = maxf(1.0, float(thresholds[2]))
	_star_progress.value = engine.score
	_star_progress.tooltip_text = "%d / 3 stars" % engine.stars_for_score()
	var target := 0
	for objective in engine.level_data.get("objectives", []):
		if str(objective.type) == "collect_energy": target = int(objective.target)
	_objective.text = "Energy: %d / %d" % [int(engine.objective_progress.get("collect_energy", 0)), target]

func _on_chain_submitted(chain: Array) -> void:
	if engine == null or board_view == null or board_view.is_playback_active() or _result_visible: return
	var result := engine.submit_chain(chain)
	if not bool(result.get("accepted", false)): return
	board_view.configure(engine.grid, bool(SettingsManager.settings.get("reduced_motion", false)))
	_refresh_hud()
	var events: Array[Dictionary] = result.get("events", [])
	await board_view.play_events(events)
	_refresh_hud()
	if engine.objectives_complete():
		_show_result(true, "Level complete!")
	elif engine.moves_remaining() <= 0:
		_show_result(false, "No moves remaining.")

func _open_pause_modal() -> void:
	_show_modal("Paused", "Resume", true)

func _show_modal(title_text: String, primary_text: String, pause_mode: bool) -> void:
	_clear_modal_panel()
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	_modal_panel.add_child(column)
	var title := _make_label(title_text)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var primary := Button.new()
	primary.text = primary_text
	primary.custom_minimum_size.y = 52
	primary.pressed.connect(_close_modal)
	column.add_child(primary)
	if pause_mode:
		var world := Button.new()
		world.text = "Return to World Map"
		world.custom_minimum_size.y = 52
		world.pressed.connect(_return_to_world_map)
		column.add_child(world)
	_modal_layer.visible = true
	SceneManager.modal_open = true

func _clear_modal_panel() -> void:
	for child in _modal_panel.get_children():
		child.queue_free()

func _close_modal() -> void:
	_modal_layer.visible = false
	SceneManager.modal_open = false

func close_back_modal() -> void:
	if _modal_layer != null and _modal_layer.visible:
		_close_modal()

func _return_to_world_map() -> void:
	close_back_modal()
	await SceneManager.pop()

func _show_result(won: bool, message: String) -> void:
	_result_visible = true
	_clear_modal_panel()
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	_modal_panel.add_child(column)
	var title := _make_label("Victory" if won else "Level Failed")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var detail := _make_label("%s\nScore: %d   Stars: %d" % [message, engine.score if engine != null else 0, engine.stars_for_score() if engine != null else 0])
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(detail)
	var retry := Button.new()
	retry.text = "Retry"
	retry.custom_minimum_size.y = 52
	retry.pressed.connect(func(): get_tree().reload_current_scene())
	column.add_child(retry)
	var back := Button.new()
	back.text = "World Map"
	back.custom_minimum_size.y = 52
	back.pressed.connect(_return_to_world_map)
	column.add_child(back)
	_modal_layer.visible = true
	SceneManager.modal_open = true
