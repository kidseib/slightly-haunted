class_name GalleryThumb
extends Control
## One thing the child made. Drawings are re-rendered live, not shown as flat
## pictures, so what is in the gallery is what is still editable.

signal opened(item: Dictionary)
signal removed(item: Dictionary)

var item: Dictionary = {}
var _held := false
var _hold_time := 0.0
var _moved := false
var _press_point := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(0, 200.0 * Settings.ui_scale())
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func _process(delta: float) -> void:
	if not _held:
		return
	_hold_time += delta
	if _hold_time > 0.75:
		_held = false
		Audio.play_sfx("boop")
		removed.emit(item)
		queue_redraw()
		return
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_begin(event.position)
		else:
			_finish()
	elif event is InputEventScreenDrag:
		if event.position.distance_to(_press_point) > 18.0:
			_moved = true
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_begin(event.position)
		else:
			_finish()

func _begin(at: Vector2) -> void:
	_press_point = at
	_held = true
	_hold_time = 0.0
	_moved = false
	queue_redraw()

func _finish() -> void:
	var was_held := _held
	_held = false
	queue_redraw()
	if was_held and not _moved:
		Audio.play_sfx("tap")
		opened.emit(item)

func _draw() -> void:
	var face := Rect2(Vector2(0.0, 4.0), size - Vector2(0.0, 6.0))
	Kit.shadow(self, face, 26)
	draw_style_box(Kit.box(Palette.CARD, 26), Rect2(Vector2.ZERO, size - Vector2(0.0, 6.0)))
	var inner := Rect2(Vector2(14, 14), size - Vector2(28, 34))
	match String(item.get("game", "")):
		"coloring":
			var page := int(item.get("page", 0))
			ColoringPaper.render(self, ColoringPages.regions(page), item.get("colors", {}), item.get("strokes", []), inner)
		"beatlab":
			Glyphs.draw(self, "music", inner.get_center(), minf(inner.size.x, inner.size.y) * 0.7, Palette.candy(4))
			var chips: Array = item.get("chips", [])
			for i in chips.size():
				var at := inner.get_center() + Vector2(float(i) - float(chips.size()) * 0.5 + 0.5, 0.0) * inner.size.x * 0.16
				at.y += inner.size.y * 0.28
				draw_circle(at, inner.size.x * 0.05, Palette.candy(i + 2))
		"watersort":
			Glyphs.draw(self, "tube", inner.get_center(), minf(inner.size.x, inner.size.y) * 0.7, Palette.candy(2))
		_:
			Glyphs.draw(self, String(item.get("glyph", "star")), inner.get_center(), minf(inner.size.x, inner.size.y) * 0.7, Palette.candy(1))
	if _held:
		var progress := clampf(_hold_time / 0.75, 0.0, 1.0)
		draw_arc(size * 0.5, minf(size.x, size.y) * 0.42, PI * 0.5, PI * 0.5 + TAU * progress, 48, Palette.VIOLET_DEEP, 4.0, true)
	var label := String(item.get("name", ""))
	if not label.is_empty():
		var font := get_theme_default_font()
		draw_string(font, Vector2(0.0, size.y - 8.0), label, HORIZONTAL_ALIGNMENT_CENTER, size.x, int(15 * Settings.ui_scale()), Palette.INK_SOFT)
