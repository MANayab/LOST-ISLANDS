extends Node

func _ready() -> void:
	set_process_unhandled_key_input(true)

func _prepare_scene_change(scene_path: String) -> bool:
	if not ResourceLoader.exists(scene_path):
		return false
	SaveManager.request_autosave()
	return true

func change_scene(scene_path: String) -> void:
	if _prepare_scene_change(scene_path):
		get_tree().change_scene_to_file(scene_path)

func _unhandled_key_input(event: InputEvent) -> void:
	if OS.get_name() != "Android" or not event.is_action_pressed("ui_cancel"):
		return
	var current := get_tree().current_scene
	if current != null and current.has_method("handle_android_back") and current.handle_android_back():
		get_viewport().set_input_as_handled()
		return
	if current != null and current.scene_file_path != "res://scenes/ui/main_menu.tscn":
		change_scene("res://scenes/ui/main_menu.tscn")
	else:
		SaveManager.flush_autosave(true)
		get_tree().quit()
	get_viewport().set_input_as_handled()
