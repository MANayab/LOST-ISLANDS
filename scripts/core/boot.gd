extends Control

func _ready() -> void:
	SettingsManager.load_settings()
	SaveManager.load_game()
	GameManager.transition_to(GameManager.State.BOOT)
	call_deferred("_open_main_menu")

func _open_main_menu() -> void:
	await SceneManager.clear_to_root("main_menu")
