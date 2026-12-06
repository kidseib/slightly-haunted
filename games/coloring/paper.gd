class_name ColoringPaper
extends Control
## The colouring canvas. Every region is a real closed path with a stable id, so
## a tap fills exactly the shape a child tapped, and a save can remember each
## shape's colour instead of flattening the page into a picture.

signal region_filled(id: String, previous: Variant)
signal stroke_completed

enum Mode { FILL, BRUSH }

var page_index := 0
var colors: Dictionary = {}
var strokes: Array = []
var ink := Palette.candy(0)
var mode := Mode.FILL

var regions: Array = []
var _drawing := false
var _current: Dictionary = {}
var _last := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_page(page_index)

func set_page(index: int) -> void:
	page_index = posmod(index, ColoringPages.COUNT)
	regions = ColoringPages.regions(page_index)
	queue_redraw()

func set_ink(color: Color) -> void:
	ink = color

func load_state(page: int, saved_colors: Dictionary, saved_strokes: Array) -> void:
	page_index = page
	colors = saved_colors.duplicate(true)
	strokes = saved_strokes.duplicate(true)
	set_page(page)

static func content_rect(for_size: Vector2) -> Rect2:
	var side := minf(for_size.x, for_size.y)
	return Rect2(Vector2((for_size.x - side) * 0.5, (for_size.y - side) * 0.5), Vector2(side, side))

static func to_screen(point: Vector2, rect: Rect2) -> Vector2:
	return rect.position + point / 100.0 * rect.size

static func to_page(point: Vector2, rect: Rect2) -> Vector2:
	if rect.size.x <= 0.0:
		return Vector2.ZERO
	return (point - rect.position) / rect.size * 100.0

static func color_of(value: Variant, fallback: Color) -> Color:
	var text := String(value)
	if text.is_empty():
		return fallback
	return Color.from_string(text, fallback)

static func points_of(raw: Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	for pair: Variant in raw:
		if pair is Array and pair.size() >= 2:
			points.append(Vector2(float(pair[0]), float(pair[1])))
	return points

## Draws a page anywhere, including a tiny gallery thumbnail.
static func render(canvas: CanvasItem, page_regions: Array, page_colors: Dictionary, page_strokes: Array, rect: Rect2) -> void:
	if rect.size.x <= 0.0:
		return
	for region: Dictionary in page_regions:
		var points := PackedVector2Array()
		for point: Vector2 in region["points"]:
			points.append(to_screen(point, rect))
		var fill := color_of(page_colors.get(String(region["id"]), ""), Palette.CARD)
		canvas.draw_colored_polygon(points, fill)
	var line_width := maxf(1.0, rect.size.x * 0.004)
	for region: Dictionary in page_regions:
		var outline := PackedVector2Array()
		for point: Vector2 in region["points"]:
			outline.append(to_screen(point, rect))
		if outline.size() > 1:
			outline.append(outline[0])
			canvas.draw_polyline(outline, Palette.INK_SOFT, line_width, true)
	for stroke: Dictionary in page_strokes:
		var points := points_of(stroke.get("points", []))
		if points.size() > 1:
			for i in points.size():
				points[i] = to_screen(points[i], rect)
			var color := color_of(stroke.get("color", ""), Palette.INK)
			canvas.draw_polyline(points, color, maxf(1.5, float(stroke.get("width", 0.012)) * rect.size.x), true)

func _draw() -> void:
	var rect := content_rect(size)
	render(self, regions, colors, strokes, rect)
	if _drawing and not _current.is_empty():
		render(self, [], {}, [_current], rect)

func _gui_input(event: InputEvent) -> void:
	var rect := content_rect(size)
	if event is InputEventScreenTouch:
		if event.pressed:
			_begin(event.position, rect)
		else:
			_end()
	elif event is InputEventScreenDrag:
		_extend(event.position, rect)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_begin(event.position, rect)
		else:
			_end()
	elif event is InputEventMouseMotion and _drawing:
		_extend(event.position, rect)

func _begin(at: Vector2, rect: Rect2) -> void:
	if not rect.has_point(at):
		return
	if mode == Mode.FILL:
		var id := region_at(to_page(at, rect))
		if id.is_empty():
			return
		var previous: Variant = colors.get(id, null)
		colors[id] = "#" + ink.to_html(false)
		region_filled.emit(id, previous)
		Audio.play_sfx("plop", randf_range(0.9, 1.15))
		queue_redraw()
		return
	var page_point := to_page(at, rect)
	_drawing = true
	_last = page_point
	_current = {
		"color": "#" + ink.to_html(false),
		"width": 0.012,
		"points": [[page_point.x, page_point.y]],
	}

func _extend(at: Vector2, rect: Rect2) -> void:
	if mode != Mode.BRUSH or not _drawing:
		return
	if not rect.has_point(at):
		return
	var page_point := to_page(at, rect)
	if page_point.distance_to(_last) * rect.size.x / 100.0 < 2.5:
		return
	_last = page_point
	var raw: Array = _current.get("points", [])
	raw.append([page_point.x, page_point.y])
	_current["points"] = raw
	queue_redraw()

func _end() -> void:
	if not _drawing:
		return
	_drawing = false
	var raw: Array = _current.get("points", [])
	if raw.is_empty():
		_current = {}
		return
	if raw.size() == 1:
		raw.append(raw[0])
		_current["points"] = raw
	strokes.append(_current)
	_current = {}
	stroke_completed.emit()
	queue_redraw()

func region_at(page_point: Vector2) -> String:
	for i in range(regions.size() - 1, -1, -1):
		var region: Dictionary = regions[i]
		var points: PackedVector2Array = region["points"]
		if Geometry2D.is_point_in_polygon(page_point, points):
			return String(region["id"])
	return ""
