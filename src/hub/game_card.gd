class_name GameCard
extends Button
## One card in the hub. Draws its own icon and title, and nothing on it is
## required reading: the icon and colour carry the meaning.

var title := ""
var subtitle := ""
var accent := Palette.candy(0)
var glyph_name := "ghost"
var _lift := 0.0

func _ready() -> void:
	flat = true
	focus_mode = Control.FOCUS_NONE
	clip_contents = false
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(0, 216.0 * Settings.ui_scale())
	mouse_entered.connect(func() -> void: _animate(1.0))
	mouse_exited.connect(func() -> void: _animate(0.0))
	button_down.connect(func() -> void: Audio.play_sfx("tap"))

func _animate(target: float) -> void:
	if Settings.reduced_motion():
		_lift = target
		queue_redraw()
		return
	var tween := create_tween()
	tween.tween_method(func(value: float) -> void:
		_lift = value
		queue_redraw()
	, _lift, target, 0.14)

func _draw() -> void:
	var rect := Rect2(Vector2(0.0, 4.0), size)
	Kit.shadow(self, rect, 30)
	var face := Rect2(Vector2.ZERO, size - Vector2(0.0, 6.0))
	var box := Kit.box(Palette.CARD, 30)
	box.bg_color = Palette.CARD.lerp(accent.lightened(0.72), 0.18 + 0.12 * _lift)
	draw_style_box(box, face)
	var radius := minf(face.size.x, face.size.y) * 0.26
	var bubble := Vector2(face.size.x * 0.5, face.size.y * 0.42)
	draw_circle(bubble, radius * 1.22, accent.lightened(0.62))
	draw_circle(bubble, radius, accent)
	Glyphs.draw(self, glyph_name, bubble, radius * 1.1, Color.WHITE)
	var font := get_theme_default_font()
	var font_size := int(24.0 * Settings.ui_scale())
	var text_pos := Vector2(0.0, face.size.y - 16.0)
	draw_string(font, text_pos, title, HORIZONTAL_ALIGNMENT_CENTER, face.size.x, font_size, Palette.INK)
	if not subtitle.is_empty():
		var small := int(16.0 * Settings.ui_scale())
		draw_string(font, text_pos + Vector2(0.0, -font_size - 2.0), subtitle, HORIZONTAL_ALIGNMENT_CENTER, face.size.x, small, Palette.INK_SOFT)
