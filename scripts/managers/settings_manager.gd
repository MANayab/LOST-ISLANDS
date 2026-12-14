extends Node

const SETTINGS_PATH := "user://settings.cfg"
const DEFAULT_SETTINGS := {
	"master_volume": 1.0,
	"music_volume": 0.8,
	"sfx_volume": 1.0,
	"muted": false,
	"graphics_profile": "Medium",
	"reduced_motion": false,
	"screen_shake": true,
	"haptics": true,
	"text_scale": "Medium",
	"colour_blind_symbols": false,
	"language": "English"
}
const GRAPHICS_PROFILES := {
	"Low": {"scale": 0.67, "msaa": Viewport.MSAA_DISABLED},
	"Medium": {"scale": 0.85, "msaa": Viewport.MSAA_2X},
	"High": {"scale": 1.0, "msaa": Viewport.MSAA_4X}
}
const TEXT_SCALES := {"Small": 16, "Medium": 18, "Large": 22}

var settings: Dictionary = DEFAULT_SETTINGS.duplicate(true)

func _ready() -> void:
	load_settings()

func load_settings() -> void:
	settings = DEFAULT_SETTINGS.duplicate(true)
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	if config.load(SETTINGS_PATH) == OK:
		for key in DEFAULT_SETTINGS:
			var candidate = config.get_value("settings", key, DEFAULT_SETTINGS[key])
			settings[key] = _normalize_setting(key, candidate)
	apply_all()

func save_settings() -> bool:
	var config := ConfigFile.new()
	for key in DEFAULT_SETTINGS:
		config.set_value("settings", key, settings.get(key, DEFAULT_SETTINGS[key]))
	return config.save(SETTINGS_PATH) == OK

func set_setting(key: String, value: Variant) -> bool:
	if not DEFAULT_SETTINGS.has(key):
		return false
	var normalized = _normalize_setting(key, value)
	if normalized == null:
		return false
	settings[key] = normalized
	apply_setting(key)
	return save_settings()

func reset_to_defaults() -> bool:
	settings = DEFAULT_SETTINGS.duplicate(true)
	apply_all()
	return save_settings()

func _normalize_setting(key: String, value: Variant) -> Variant:
	match key:
		"master_volume", "music_volume", "sfx_volume":
			if typeof(value) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(float(value)):
				return DEFAULT_SETTINGS[key]
			return clampf(float(value), 0.0, 1.0)
		"graphics_profile":
			return value if typeof(value) == TYPE_STRING and GRAPHICS_PROFILES.has(value) else DEFAULT_SETTINGS[key]
		"text_scale":
			return value if typeof(value) == TYPE_STRING and TEXT_SCALES.has(value) else DEFAULT_SETTINGS[key]
		"language":
			return "English"
		"muted", "reduced_motion", "screen_shake", "haptics", "colour_blind_symbols":
			return value if typeof(value) == TYPE_BOOL else DEFAULT_SETTINGS[key]
	return DEFAULT_SETTINGS[key]

func apply_all() -> void:
	AudioManager.apply_settings(settings)
	_apply_graphics_profile()
	_apply_text_scale()

func apply_setting(key: String) -> void:
	match key:
		"master_volume", "music_volume", "sfx_volume", "muted":
			AudioManager.apply_settings(settings)
		"graphics_profile":
			_apply_graphics_profile()
		"text_scale":
			_apply_text_scale()
		_:
			pass

func _apply_graphics_profile() -> void:
	var profile: Dictionary = GRAPHICS_PROFILES.get(str(settings.graphics_profile), GRAPHICS_PROFILES["Medium"])
	var viewport := get_tree().root.get_viewport()
	viewport.scaling_3d_scale = float(profile.scale)
	viewport.msaa_3d = int(profile.msaa)

func _apply_text_scale() -> void:
	var root := get_tree().root
	var theme := root.theme
	if theme == null:
		theme = SharedUITheme.build_theme(str(settings.text_scale))
	else:
		theme.default_font_size = int(TEXT_SCALES.get(str(settings.text_scale), TEXT_SCALES["Medium"]))
	root.theme = theme

func is_screen_shake_enabled() -> bool:
	return bool(settings.get("screen_shake", true))

func request_haptic_feedback(duration_ms: int = 20) -> void:
	if not bool(settings.get("haptics", true)) or OS.get_name() != "Android":
		return
	Input.vibrate_handheld(clampi(duration_ms, 1, 100))
