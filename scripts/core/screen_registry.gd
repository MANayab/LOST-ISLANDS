class_name ScreenRegistry
extends RefCounted

const SCREENS := {
	"boot": "res://scenes/boot/Boot.tscn",
	"main_menu": "res://scenes/ui/main_menu.tscn",
	"settings": "res://scenes/ui/settings.tscn",
	"world_map": "res://scenes/world/world_map.tscn",
	"puzzle": "res://scenes/puzzle/puzzle_screen.tscn"
}

static func has_screen(screen_id: String) -> bool:
	return SCREENS.has(screen_id)

static func scene_path(screen_id: String) -> String:
	return str(SCREENS.get(screen_id, ""))

static func all_screen_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for screen_id in SCREENS:
		ids.append(screen_id)
	return ids
