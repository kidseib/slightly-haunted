class_name GlyphIcon
extends Control

@export var glyph := "star"
@export var color := Palette.INK

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func set_glyph(value: String, tint := Palette.INK) -> void:
	glyph = value
	color = tint
	queue_redraw()

func _draw() -> void:
	var r := minf(size.x, size.y)
	if r <= 0.0:
		return
	Glyphs.draw(self, glyph, size * 0.5, r, color)
