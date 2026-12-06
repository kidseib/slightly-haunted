class_name Toast
## A short, wordless reward blip: "+2" floats up and fades. It never blocks
## input and never interrupts play.

static func pop(parent: Control, text: String, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.z_index = 200
	label.add_theme_font_size_override("font_size", int(38 * Settings.ui_scale()))
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.WHITE)
	label.add_theme_constant_override("outline_size", 10)
	parent.add_child(label)
	label.reset_size()
	label.position = parent.size * 0.5 - label.size * 0.5
	var start := label.position
	var tween := label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position", start - Vector2(0.0, 70.0), 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.9).set_delay(0.25)
	tween.chain().tween_callback(label.queue_free)
