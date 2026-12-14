extends Control

func _ready() -> void:
	SettingsManager.load_settings()
	SaveManager.load_game()
	call_deferred("_open_main_menu")

func _open_main_menu() -> void:
	SceneManager.change_scene("res://scenes/ui/main_menu.tscn")
