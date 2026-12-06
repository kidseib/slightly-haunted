class_name RoundButton
extends Button
## A big circular icon button. No text, so nothing here needs reading.

@export var glyph := "back"
@export var accent := Palette.CARD
@export var glyph_color := Palette.INK
@export var glyph_scale := 0.46

func _ready() -> void:
	flat = true
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var side := 76.0 * Settings.ui_scale()
	custom_minimum_size = Vector2(side, side)
	pivot_offset = custom_minimum_size * 0.5
	button_down.connect(_on_down)
	button_up.connect(_on_up)
	pressed.connect(func() -> void: Audio.play_sfx("pop"))

func _on_down() -> void:
	if Settings.reduced_motion():
		return
	create_tween().tween_property(self, "scale", Vector2(0.9, 0.9), 0.06)

func _on_up() -> void:
	if Settings.reduced_motion():
		return
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _draw() -> void:
	var r := minf(size.x, size.y) * 0.5
	if r <= 0.0:
		return
	var center := size * 0.5
	draw_circle(center + Vector2(0.0, 4.0), r * 0.98, Color(0.13, 0.1, 0.18, 0.10))
	draw_circle(center, r * 0.98, accent)
	Glyphs.draw(self, glyph, center, r * glyph_scale * 2.0, glyph_color)
