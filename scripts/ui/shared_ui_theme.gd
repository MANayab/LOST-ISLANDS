class_name SharedUITheme
extends RefCounted

const TEXT_SIZES := {"Small": 16, "Medium": 18, "Large": 22}

static func build_theme(text_scale: String = "Medium") -> Theme:
	var theme := Theme.new()
	theme.default_font_size = int(TEXT_SIZES.get(text_scale, TEXT_SIZES["Medium"]))
	theme.set_font_size("font_size", "Button", theme.default_font_size)
	theme.set_font_size("font_size", "CheckButton", theme.default_font_size)
	theme.set_font_size("font_size", "Label", theme.default_font_size)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#263b4a")
	normal.border_color = Color("#547487")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(10)
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#34566a")
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#172c39")
	theme.set_stylebox("normal", "Button", normal)
	theme.set_stylebox("hover", "Button", hover)
	theme.set_stylebox("pressed", "Button", pressed)
	theme.set_color("font_color", "Button", Color("#f4f8fa"))
	theme.set_color("font_hover_color", "Button", Color("#ffffff"))
	theme.set_color("font_color", "Label", Color("#e7f0f4"))
	return theme

static func apply_to_window(window: Window, text_scale: String) -> void:
	window.theme = build_theme(text_scale)
