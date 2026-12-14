extends Node

signal confirm_quit_requested

enum NavigationOperation {
	PUSH,
	POP,
	REPLACE,
	CLEAR_TO_ROOT
}

const NORMAL_FADE_SECONDS := 0.22
const REDUCED_FADE_SECONDS := 0.08

var navigation_stack: Array[Dictionary] = []
var modal_open := false
var _transition_active := false
var _fade_layer: CanvasLayer
var _fade_rect: ColorRect

func _ready() -> void:
	set_process_unhandled_key_input(true)
	navigation_stack.append(_entry("boot"))

func _entry(screen_id: String, data: Dictionary = {}) -> Dictionary:
	return {"screen_id": screen_id, "data": data.duplicate(true)}

static func transition_duration(reduced_motion: bool) -> float:
	return REDUCED_FADE_SECONDS if reduced_motion else NORMAL_FADE_SECONDS

func stack_depth() -> int:
	return navigation_stack.size()

func current_screen_id() -> String:
	if navigation_stack.is_empty():
		return ""
	return str(navigation_stack.back().screen_id)

func push(screen_id: String, data: Dictionary = {}) -> bool:
	return await navigate(screen_id, NavigationOperation.PUSH, data)

func replace(screen_id: String, data: Dictionary = {}) -> bool:
	return await navigate(screen_id, NavigationOperation.REPLACE, data)

func clear_to_root(screen_id: String, data: Dictionary = {}) -> bool:
	return await navigate(screen_id, NavigationOperation.CLEAR_TO_ROOT, data)

func pop() -> bool:
	if navigation_stack.size() <= 1:
		return false
	var target: Dictionary = navigation_stack[navigation_stack.size() - 2]
	return await navigate(str(target.screen_id), NavigationOperation.POP, target.data)

func navigate(screen_id: String, operation: NavigationOperation = NavigationOperation.PUSH, data: Dictionary = {}) -> bool:
	if _transition_active or not ScreenRegistry.has_screen(screen_id):
		return false
	var scene_path := ScreenRegistry.scene_path(screen_id)
	if not ResourceLoader.exists(scene_path):
		return false
	_transition_active = true
	SaveManager.request_autosave()
	SaveManager.flush_autosave(true)
	var request_error := ResourceLoader.load_threaded_request(scene_path, "PackedScene")
	if request_error != OK and request_error != ERR_BUSY:
		_transition_active = false
		return false
	if request_error == ERR_BUSY:
		var existing_status := ResourceLoader.load_threaded_get_status(scene_path)
		if existing_status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_transition_active = false
			return false
	var reduced_motion := bool(SettingsManager.settings.get("reduced_motion", false))
	await _fade_to(1.0, transition_duration(reduced_motion))
	var status := ResourceLoader.load_threaded_get_status(scene_path)
	while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
		status = ResourceLoader.load_threaded_get_status(scene_path)
	if status != ResourceLoader.THREAD_LOAD_LOADED:
		await _fade_to(0.0, transition_duration(reduced_motion))
		_transition_active = false
		return false
	var packed := ResourceLoader.load_threaded_get(scene_path) as PackedScene
	if packed == null:
		await _fade_to(0.0, transition_duration(reduced_motion))
		_transition_active = false
		return false
	var change_error := get_tree().change_scene_to_packed(packed)
	if change_error != OK:
		await _fade_to(0.0, transition_duration(reduced_motion))
		_transition_active = false
		return false
	await get_tree().scene_changed
	match operation:
		NavigationOperation.PUSH:
			navigation_stack.append(_entry(screen_id, data))
		NavigationOperation.POP:
			if navigation_stack.size() > 1:
				navigation_stack.pop_back()
		NavigationOperation.REPLACE:
			if navigation_stack.is_empty():
				navigation_stack.append(_entry(screen_id, data))
			else:
				navigation_stack[navigation_stack.size() - 1] = _entry(screen_id, data)
		NavigationOperation.CLEAR_TO_ROOT:
			navigation_stack.clear()
			navigation_stack.append(_entry(screen_id, data))
	GameEventBus.publish_screen_changed(screen_id)
	_update_game_state(screen_id)
	await _fade_to(0.0, transition_duration(reduced_motion))
	_transition_active = false
	return true

func _update_game_state(screen_id: String) -> void:
	if screen_id == "boot":
		GameManager.transition_to(GameManager.State.BOOT)
	elif screen_id == "main_menu":
		GameManager.transition_to(GameManager.State.MENU)
	elif screen_id == "world_map":
		GameManager.transition_to(GameManager.State.PLAYING)

func _ensure_fade_overlay() -> void:
	if is_instance_valid(_fade_layer):
		return
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 100
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0, 0, 0, 0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_layer.add_child(_fade_rect)
	add_child(_fade_layer)

func _fade_to(alpha: float, duration: float) -> void:
	if SettingsManager.settings.get("reduced_motion", false) and duration <= 0.0:
		return
	_ensure_fade_overlay()
	var tween := create_tween()
	tween.tween_property(_fade_rect, "color:a", alpha, duration)
	await tween.finished

func back_action(screen_id: String = "", has_modal: bool = false) -> String:
	var resolved_screen := screen_id if not screen_id.is_empty() else current_screen_id()
	return BackButtonPolicy.route(resolved_screen, stack_depth(), has_modal or modal_open)

func handle_back() -> String:
	var action := back_action()
	match action:
		BackButtonPolicy.CLOSE_MODAL:
			modal_open = false
			return action
		BackButtonPolicy.POP_SCREEN:
			await pop()
			return action
		BackButtonPolicy.CONFIRM_QUIT:
			confirm_quit_requested.emit()
			return action
	return action

func quit_after_confirmation() -> void:
	SaveManager.flush_autosave(true)
	get_tree().quit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		handle_back()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		if current_screen_id() == "main_menu":
			confirm_quit_requested.emit()
		else:
			SaveManager.flush_autosave(true)

func _unhandled_key_input(event: InputEvent) -> void:
	if OS.get_name() == "Android" and event.is_action_pressed("ui_cancel"):
		handle_back()
		get_viewport().set_input_as_handled()
