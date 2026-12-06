extends Control
## Doodle Studio: colour a page, draw on it, keep everything in the gallery.
## Nothing to fail, nothing to buy, nothing to lose.

const SAVE_REWARD := 2
const REWARD_LIMIT := 3

var _paper: ColoringPaper
var _undo: Array = []
var _swatches: Array = []
var _page_label: Label
var _mode_button: RoundButton
var _page := 0
var _ink := 0
var _ref := ""
## True while a saved gallery drawing is open. A draft belongs to the fresh
## pages, so a gallery drawing never overwrites a page's in-progress draft.
var _gallery := false
var _rewards := 0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	_load_args()
	Voice.line("coloring")

func _build() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad := int(14 * Settings.ui_scale())
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, pad)
	add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", int(10 * Settings.ui_scale()))
	margin.add_child(column)
	column.add_child(_build_top())
	column.add_child(_build_page_row())

	_paper = ColoringPaper.new()
	_paper.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_paper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_paper.set_ink(Palette.candy(_ink))
	_paper.region_filled.connect(_on_filled)
	_paper.stroke_completed.connect(_on_stroke)
	column.add_child(_paper)
	column.add_child(_build_tools())

func _build_top() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var back := RoundButton.new()
	back.glyph = "back"
	back.accent = Palette.SOFT
	back.glyph_color = Palette.VIOLET_DEEP
	back.pressed.connect(func() -> void:
		_store_draft()
		Router.home()
	)
	row.add_child(back)
	row.add_child(Kit.spacer())
	row.add_child(Kit.label("Doodle", int(30 * Settings.ui_scale()), Palette.INK))
	row.add_child(Kit.spacer())
	var save := RoundButton.new()
	save.glyph = "save"
	save.accent = Palette.candy(2)
	save.glyph_color = Palette.INK
	save.pressed.connect(_save)
	row.add_child(save)
	return row

func _build_page_row() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var previous := RoundButton.new()
	previous.glyph = "back"
	previous.accent = Palette.CREAM
	previous.glyph_color = Palette.INK_SOFT
	previous.pressed.connect(func() -> void: _turn(-1))
	row.add_child(previous)
	_page_label = Kit.label(ColoringPages.names()[0], int(20 * Settings.ui_scale()), Palette.INK_SOFT)
	_page_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(_page_label)
	var next := RoundButton.new()
	next.glyph = "forward"
	next.accent = Palette.CREAM
	next.glyph_color = Palette.INK_SOFT
	next.pressed.connect(func() -> void: _turn(1))
	row.add_child(next)
	return row

func _build_tools() -> Control:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", int(8 * Settings.ui_scale()))

	# Five big swatches per row: ten colours are all one comfortable
	# thumb-width, and nothing runs off the 640-wide phone canvas.
	var swatches := GridContainer.new()
	swatches.columns = 5
	swatches.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	swatches.add_theme_constant_override("h_separation", int(8 * Settings.ui_scale()))
	swatches.add_theme_constant_override("v_separation", int(8 * Settings.ui_scale()))
	for i in 10:
		var swatch := Swatch.new()
		swatch.fill = Palette.candy(i) if i < 8 else (Color.WHITE if i == 8 else Palette.INK)
		swatch.chosen = i == _ink
		var index := i
		swatch.pressed.connect(func() -> void: _pick(index, swatch))
		swatches.add_child(swatch)
		_swatches.append(swatch)
	column.add_child(swatches)

	var tools := HBoxContainer.new()
	tools.alignment = BoxContainer.ALIGNMENT_CENTER
	tools.add_theme_constant_override("separation", int(14 * Settings.ui_scale()))
	var undo := RoundButton.new()
	undo.glyph = "undo"
	undo.accent = Palette.CREAM
	undo.glyph_color = Palette.INK_SOFT
	undo.pressed.connect(_undo_last)
	tools.add_child(undo)

	_mode_button = RoundButton.new()
	_mode_button.glyph = "brush"
	_mode_button.accent = Palette.CREAM
	_mode_button.glyph_color = Palette.INK_SOFT
	_mode_button.pressed.connect(_toggle_mode)
	tools.add_child(_mode_button)
	column.add_child(tools)
	return column

func _load_args() -> void:
	var args: Dictionary = Router.take_args()
	if args.has("ref"):
		for item: Dictionary in Saves.gallery():
			if String(item.get("ref", "")) == String(args["ref"]):
				_ref = String(args["ref"])
				_gallery = true
				_page = int(item.get("page", 0))
				_paper.load_state(_page, item.get("colors", {}), item.get("strokes", []))
				_page_label.text = ColoringPages.names()[_page]
				break
	if _ref.is_empty():
		_restore_draft()

func _restore_draft() -> void:
	var state := Saves.ns("coloring")
	var drafts: Dictionary = state.get("drafts", {})
	var draft: Variant = drafts.get(str(_page), null)
	if draft is Dictionary:
		_paper.load_state(_page, draft.get("colors", {}), draft.get("strokes", []))

## Router calls this on pause and on Android back, so leaving never loses
## the page a child is colouring.
func save_before_leave() -> void:
	_store_draft()

func _store_draft() -> void:
	if _paper == null or _gallery:
		return
	var state := Saves.ns("coloring")
	var drafts: Dictionary = state.get("drafts", {})
	drafts[str(_page)] = {"colors": _paper.colors, "strokes": _paper.strokes}
	state["drafts"] = drafts
	Saves.mark_dirty()

func _turn(direction: int) -> void:
	if not _gallery:
		_store_draft()
	_gallery = false
	_page = posmod(_page + direction, ColoringPages.COUNT)
	_page_label.text = ColoringPages.names()[_page]
	_rewards = 0
	_ref = ""
	_paper.load_state(_page, {}, [])
	_undo.clear()
	_restore_draft()
	Audio.play_sfx("whoosh")

func _ink_colors() -> Array:
	return [
		Palette.candy(0), Palette.candy(1), Palette.candy(2), Palette.candy(3),
		Palette.candy(4), Palette.candy(5), Palette.candy(6), Palette.candy(7),
		Color.WHITE, Palette.INK,
	]

func _pick(index: int, _swatch: Swatch) -> void:
	_ink = index
	_paper.set_ink(_ink_colors()[index])
	_paper.mode = ColoringPaper.Mode.FILL
	_mode_button.glyph = "brush"
	for i in _swatches.size():
		_swatches[i].set_chosen(i == index)
	Audio.play_sfx("tap")

func _toggle_mode() -> void:
	if _paper.mode == ColoringPaper.Mode.FILL:
		_paper.mode = ColoringPaper.Mode.BRUSH
		_mode_button.glyph = "bucket"
		_mode_button.accent = Palette.candy(4)
	else:
		_paper.mode = ColoringPaper.Mode.FILL
		_mode_button.glyph = "brush"
		_mode_button.accent = Palette.CREAM
	_mode_button.queue_redraw()
	Audio.play_sfx("pop")

func _on_filled(id: String, previous: Variant) -> void:
	_undo.append({"type": "fill", "id": id, "previous": previous})

func _on_stroke() -> void:
	_undo.append({"type": "stroke"})

func _undo_last() -> void:
	if _undo.is_empty():
		return
	var action: Dictionary = _undo.pop_back()
	match String(action.get("type")):
		"fill":
			var id := String(action.get("id", ""))
			var previous: Variant = action.get("previous")
			if previous == null:
				_paper.colors.erase(id)
			else:
				_paper.colors[id] = String(previous)
		"stroke":
			if not _paper.strokes.is_empty():
				_paper.strokes.pop_back()
	Audio.play_sfx("boop")
	_paper.queue_redraw()

func _save() -> void:
	_store_draft()
	var stamp := str(Time.get_ticks_msec()) + "-" + str(randi() % 100000)
	if _ref.is_empty():
		_ref = stamp
	var item := {
		"ref": _ref,
		"game": "coloring",
		"kind": "doodle",
		"page": _page,
		"name": ColoringPages.names()[_page],
		"colors": _paper.colors,
		"strokes": _paper.strokes,
	}
	var existing := false
	var items: Array = Saves.gallery()
	for i in items.size():
		if String(items[i].get("ref", "")) == _ref:
			items[i] = item
			existing = true
			break
	if not existing:
		Saves.add_gallery(item)
	else:
		Saves.mark_dirty()
		Saves.save_now()
	Audio.play_sfx("success")
	Voice.line("saved")
	if not existing and _rewards < REWARD_LIMIT:
		_rewards += 1
		Wallet.add(SAVE_REWARD, "coloring:save")
		Toast.pop(self, "+%d" % SAVE_REWARD, Palette.VIOLET_DEEP)


class Swatch:
	extends Button
	var fill := Color.WHITE
	var chosen := false

	func _ready() -> void:
		flat = true
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var side := 92.0 * Settings.ui_scale()
		custom_minimum_size = Vector2(side, side)
		pivot_offset = Vector2(side, side) * 0.5
		button_down.connect(_down)
		button_up.connect(_up)

	func _down() -> void:
		if not Settings.reduced_motion():
			scale = Vector2(0.9, 0.9)

	func _up() -> void:
		if not Settings.reduced_motion():
			scale = Vector2.ONE

	func set_chosen(value: bool) -> void:
		chosen = value
		queue_redraw()

	func _draw() -> void:
		var r := minf(size.x, size.y) * 0.40
		var c := size * 0.5
		draw_circle(c + Vector2(0, 2), r, Color(0.13, 0.1, 0.18, 0.10))
		draw_circle(c, r, fill)
		if chosen:
			draw_arc(c, r + 4.0, 0.0, TAU, 32, Palette.INK, 3.0, true)
