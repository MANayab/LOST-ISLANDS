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

var navigation_stack := NavigationStack.new()
var modal_open := false
var _transition_active := false
var _fade_layer: CanvasLayer
var _fade_rect: ColorRect

func _ready() -> void:
	set_process_unhandled_key_input(true)
	navigation_stack.clear_to_root("boot")

static func transition_duration(reduced_motion: bool) -> float:
	return REDUCED_FADE_SECONDS if reduced_motion else NORMAL_FADE_SECONDS

func _prepare_scene_change(scene_path: String) -> bool:
	if not ResourceLoader.exists(scene_path):
		return false
	SaveManager.request_autosave()
	return true

func stack_depth() -> int:
	return navigation_stack.depth()

func current_screen_id() -> String:
	return str(navigation_stack.current().get("screen_id", ""))

func push(screen_id: String, data: Dictionary = {}) -> bool:
	return await navigate(screen_id, NavigationOperation.PUSH, data)

func replace(screen_id: String, data: Dictionary = {}) -> bool:
	return await navigate(screen_id, NavigationOperation.REPLACE, data)

func clear_to_root(screen_id: String, data: Dictionary = {}) -> bool:
	return await navigate(screen_id, NavigationOperation.CLEAR_TO_ROOT, data)

func pop() -> bool:
	var target := pop_target(navigation_stack)
	if target.is_empty():
		return false
	return await navigate(str(target.get("screen_id", "")), NavigationOperation.POP, target.get("data", {}))

static func pop_target(stack: NavigationStack) -> Dictionary:
	return stack.previous()

func navigate(screen_id: String, operation: NavigationOperation = NavigationOperation.PUSH, data: Dictionary = {}) -> bool:
	if _transition_active or not ScreenRegistry.has_screen(screen_id):
		return false
	var scene_path := ScreenRegistry.scene_path(screen_id)
	if not _prepare_scene_change(scene_path):
		return false
	_transition_active = true
	if not SaveManager.flush_autosave(true):
		_transition_active = false
		return false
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
			navigation_stack.push(screen_id, data)
		NavigationOperation.POP:
			navigation_stack.pop()
		NavigationOperation.REPLACE:
			navigation_stack.replace(screen_id, data)
		NavigationOperation.CLEAR_TO_ROOT:
			navigation_stack.clear_to_root(screen_id, data)
	GameEventBus.publish_screen_changed(screen_id)
	_update_game_state(screen_id)
	await _fade_to(0.0, transition_duration(reduced_motion))
	_transition_active = false
	return true

func flush_for_scene_change() -> bool:
	SaveManager.request_autosave()
	return SaveManager.flush_autosave(true)

func flush_for_exit() -> bool:
	return SaveManager.flush_autosave(true)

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
			close_modal_before_pop()
			return action
		BackButtonPolicy.POP_SCREEN:
			await pop()
			return action
		BackButtonPolicy.CONFIRM_QUIT:
			confirm_quit_requested.emit()
			return action
	return action

func close_modal_before_pop() -> void:
	var current := get_tree().current_scene
	if current != null and current.has_method("close_back_modal"):
		current.close_back_modal()
	modal_open = false

func quit_after_confirmation() -> void:
	flush_for_exit()
	get_tree().quit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		handle_back()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		handle_back()

func _unhandled_key_input(event: InputEvent) -> void:
	if OS.get_name() == "Android" and event.is_action_pressed("ui_cancel"):
		handle_back()
		get_viewport().set_input_as_handled()
