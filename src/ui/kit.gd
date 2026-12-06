class_name Kit
## Tiny helpers so every screen looks like the same app, and so every tappable
## thing is comfortably bigger than a fingertip.

const RADIUS := 26

static func box(color: Color, radius := RADIUS, border := 0, border_color := Color.TRANSPARENT) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.set_border_width_all(border)
	style.border_color = border_color
	style.anti_aliasing = true
	style.set_content_margin_all(16)
	return style

static func panel(color: Color, radius := RADIUS) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", box(color, radius))
	return panel

static func label(text: String, size := 22, color := Palette.INK) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label

static func spacer() -> Control:
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return spacer

static func tap_size() -> float:
	return 92.0 * Settings.ui_scale()

static func big_button(text: String, accent: Color) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 100.0 * Settings.ui_scale())
	button.add_theme_font_size_override("font_size", int(30 * Settings.ui_scale()))
	button.add_theme_color_override("font_color", Palette.INK)
	button.add_theme_stylebox_override("normal", box(accent, 22))
	button.add_theme_stylebox_override("hover", box(accent.lightened(0.1), 22))
	button.add_theme_stylebox_override("pressed", box(accent.darkened(0.08), 22))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return button

static func shadow(canvas: CanvasItem, rect: Rect2, radius: int, color := Color(0.13, 0.1, 0.18, 0.10)) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.anti_aliasing = true
	canvas.draw_style_box(style, rect)
