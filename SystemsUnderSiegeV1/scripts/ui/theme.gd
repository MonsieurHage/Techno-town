class_name UITheme
extends RefCounted
## Shared visual language for menus, HUD and learning panels.
## High-contrast mode uses stronger borders and brighter text.

const NAVY := Color("#07111f")
const NAVY_2 := Color("#0d1f33")
const PANEL := Color("#102a43")
const CYAN := Color("#39e6ff")
const MAGENTA := Color("#ff4fd8")
const AMBER := Color("#ffc857")
const GREEN := Color("#5cffb1")
const RED := Color("#ff6b6b")
const TEXT := Color("#eaf6ff")
const MUTED := Color("#9fb7cc")


static func palette(high_contrast: bool = false) -> Dictionary:
	if high_contrast:
		return {
			"bg": Color("#000000"),
			"panel": Color("#06131f"),
			"panel_2": Color("#0b2236"),
			"border": Color("#ffffff"),
			"text": Color("#ffffff"),
			"muted": Color("#d6e9ff"),
			"accent": Color("#61f5ff"),
			"accent_2": Color("#ff8ae5"),
			"success": Color("#7dffb5"),
			"warning": Color("#ffe27a"),
			"danger": Color("#ff9a9a")
		}
	return {
		"bg": NAVY,
		"panel": PANEL,
		"panel_2": NAVY_2,
		"border": Color("#2c5d7c"),
		"text": TEXT,
		"muted": MUTED,
		"accent": CYAN,
		"accent_2": MAGENTA,
		"success": GREEN,
		"warning": AMBER,
		"danger": RED
	}


static func make_style(fill: Color, border: Color, radius: int = 10, border_width: int = 2) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_border_width_all(border_width)
	box.border_color = border
	box.set_corner_radius_all(radius)
	box.content_margin_left = 14
	box.content_margin_right = 14
	box.content_margin_top = 10
	box.content_margin_bottom = 10
	return box


static func apply_button(button: Button, kind: String = "primary", high_contrast: bool = false) -> void:
	var p := palette(high_contrast)
	var fill: Color = p["panel_2"]
	var border: Color = p["border"]
	var text_colour: Color = p["text"]
	match kind:
		"primary":
			fill = Color("#0d3d59") if not high_contrast else Color("#003b4d")
			border = p["accent"]
			text_colour = p["text"]
		"accent":
			fill = Color("#4a1d58") if not high_contrast else Color("#4a0047")
			border = p["accent_2"]
		"danger":
			fill = Color("#4a1f2d") if not high_contrast else Color("#4d0000")
			border = p["danger"]
		"success":
			fill = Color("#154a3a") if not high_contrast else Color("#00462b")
			border = p["success"]
		"ghost":
			fill = Color(0, 0, 0, 0)
			border = p["border"]
	button.add_theme_stylebox_override("normal", make_style(fill, border, 8, 2 if high_contrast else 1))
	button.add_theme_stylebox_override("hover", make_style(fill.lightened(0.16), p["accent"], 8, 2))
	button.add_theme_stylebox_override("pressed", make_style(fill.darkened(0.12), p["accent_2"], 8, 2))
	button.add_theme_stylebox_override("disabled", make_style(Color("#182634"), Color("#24384a"), 8, 1))
	button.add_theme_color_override("font_color", text_colour)
	button.add_theme_color_override("font_hover_color", p["accent"])
	button.add_theme_color_override("font_pressed_color", p["accent_2"])
	button.add_theme_color_override("font_disabled_color", Color("#6f8496"))
	button.add_theme_font_size_override("font_size", scaled_size(17))


static func label(text: String, size: int = 18, colour: Variant = null, bold: bool = false) -> Label:
	var result := Label.new()
	result.text = text
	result.add_theme_font_size_override("font_size", size)
	var p := palette()
	result.add_theme_color_override("font_color", colour if colour != null else p["text"])
	if bold:
		result.add_theme_font_size_override("font_size", size + 1)
	return result


static func multiline(text: String, size: int = 17, colour: Variant = null) -> Label:
	var result := label(text, size, colour)
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result.custom_minimum_size.y = 28
	return result


static func panel(fill: Color, border: Color, radius: int = 12) -> PanelContainer:
	var result := PanelContainer.new()
	result.add_theme_stylebox_override("panel", make_style(fill, border, radius))
	return result


static func big_button(text: String, kind: String = "primary", high_contrast: bool = false) -> Button:
	var result := Button.new()
	result.text = text
	result.custom_minimum_size = Vector2(230, 52)
	UITheme.apply_button(result, kind, high_contrast)
	result.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return result


static func section_title(text: String, colour: Color) -> Label:
	var result := label(text, scaled_size(34), colour, true)
	result.add_theme_constant_override("outline_size", 0)
	return result


## Reduces the original design sizes by about 15% while keeping a clear scale.
## Essential gameplay text never drops below 14 px on desktop. The Large text
## accessibility setting raises every size afterwards, including button labels.
static func scaled_size(size: int, minimum: int = 14) -> int:
	var result := int(round(float(size) * 0.85))
	if bool(Progress.settings.get("large_text", false)):
		result = int(round(float(result) * 1.25))
		return maxi(minimum + 2, result)
	return maxi(minimum, result)
