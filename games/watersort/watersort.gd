extends Control
## Water Sort: pour colours until every tube is one colour. No timer, no game
## over, unlimited undo. The twenty levels were generated offline and each one
## was proved solvable by a search before it was written into this file.

const CAPACITY := 4
const LEVEL_COINS := 2
const FIRST_TIME_BONUS := 3

## Verified solvable layouts. Index 0 is level 1.
const LEVELS := [
	[[1, 3, 3, 1], [1, 3, 2, 2], [3, 2, 1, 2], [], []],
	[[2, 1, 1, 3], [1, 3, 3, 2], [1, 2, 2, 3], [], []],
	[[1, 2, 1, 2], [2, 3, 3, 2], [3, 1, 3, 1], [], []],
	[[3, 3, 1, 1], [4, 4, 2, 1], [2, 4, 2, 4], [2, 3, 1, 3], [], []],
	[[3, 4, 4, 1], [2, 2, 3, 1], [3, 4, 2, 2], [1, 1, 4, 3], [], []],
	[[3, 2, 4, 2], [3, 4, 3, 1], [1, 4, 3, 4], [1, 2, 1, 2], [], []],
	[[4, 3, 3, 4], [2, 3, 2, 3], [1, 2, 1, 4], [4, 1, 1, 2], [], []],
	[[1, 3, 4, 2], [3, 5, 5, 5], [4, 5, 2, 2], [3, 3, 4, 1], [2, 4, 1, 1], [], []],
	[[2, 1, 5, 1], [5, 3, 1, 4], [4, 3, 2, 5], [3, 2, 1, 3], [2, 4, 5, 4], [], []],
	[[5, 1, 3, 4], [4, 3, 1, 5], [4, 2, 5, 3], [3, 1, 2, 4], [2, 1, 5, 2], [], []],
	[[4, 4, 3, 5], [3, 5, 5, 1], [2, 4, 1, 5], [2, 3, 4, 1], [2, 3, 2, 1], [], []],
	[[2, 5, 1, 2], [3, 4, 3, 4], [5, 5, 4, 5], [2, 1, 3, 2], [3, 4, 1, 1], [], []],
	[[2, 2, 4, 2], [3, 2, 3, 6], [6, 4, 1, 3], [5, 5, 5, 4], [1, 5, 1, 6], [6, 3, 1, 4], [], []],
	[[1, 6, 3, 5], [1, 6, 4, 4], [6, 1, 6, 1], [2, 4, 2, 5], [3, 2, 3, 3], [4, 5, 5, 2], [], []],
	[[2, 4, 1, 5], [4, 2, 1, 4], [3, 3, 4, 1], [2, 6, 5, 3], [5, 3, 6, 6], [6, 2, 1, 5], [], []],
	[[6, 1, 2, 2], [4, 1, 3, 5], [4, 2, 6, 4], [6, 5, 4, 6], [3, 3, 5, 2], [1, 1, 5, 3], [], []],
	[[4, 3, 6, 5], [3, 2, 5, 1], [3, 1, 6, 2], [5, 2, 4, 1], [4, 6, 5, 1], [4, 3, 6, 2], [], []],
	[[4, 5, 5, 2], [1, 2, 3, 4], [3, 4, 2, 6], [1, 4, 6, 5], [3, 3, 1, 5], [6, 6, 2, 1], [], []],
	[[3, 1, 3, 4], [5, 1, 3, 6], [2, 6, 6, 2], [6, 4, 2, 4], [1, 4, 5, 2], [1, 5, 3, 5], [], []],
	[[2, 4, 6, 2], [2, 2, 6, 3], [4, 1, 1, 1], [5, 5, 5, 3], [4, 3, 6, 6], [4, 3, 5, 1], [], []],
]

var _tubes: Array = []
var _poured: Array = []
var _history: Array = []
var _selected := -1
var _grid: GridContainer
var _tube_views: Array = []
var _level := 0
var _level_label: Label
var _cleared: Array = []
var _busy := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_restore()
	_build()
	_start_level(_level, false)
	Voice.line("watersort")

func _build() -> void:
	var background := Background.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad := int(16 * Settings.ui_scale())
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, pad)
	add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", int(10 * Settings.ui_scale()))
	margin.add_child(column)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	var back := RoundButton.new()
	back.glyph = "back"
	back.accent = Palette.SOFT
	back.glyph_color = Palette.VIOLET_DEEP
	back.pressed.connect(Router.home)
	top.add_child(back)
	top.add_child(Kit.spacer())
	_level_label = Kit.label("Level 1", int(26 * Settings.ui_scale()), Palette.INK)
	top.add_child(_level_label)
	top.add_child(Kit.spacer())
	var reset := RoundButton.new()
	reset.glyph = "undo"
	reset.accent = Palette.CREAM
	reset.glyph_color = Palette.INK_SOFT
	reset.pressed.connect(_restart)
	top.add_child(reset)
	column.add_child(top)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_grid = GridContainer.new()
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", int(10 * Settings.ui_scale()))
	_grid.add_theme_constant_override("v_separation", int(18 * Settings.ui_scale()))
	scroll.add_child(_grid)

	var tools := HBoxContainer.new()
	tools.alignment = BoxContainer.ALIGNMENT_CENTER
	tools.add_theme_constant_override("separation", int(12 * Settings.ui_scale()))
	var undo := Kit.big_button("Undo", Palette.CREAM)
	undo.custom_minimum_size = Vector2(150, 70) * Settings.ui_scale()
	undo.pressed.connect(_undo)
	tools.add_child(undo)
	column.add_child(tools)

func _restore() -> void:
	var state: Dictionary = Saves.ns("watersort")
	_level = clampi(int(state.get("level", 0)), 0, LEVELS.size() - 1)
	_cleared = state.get("cleared", [])

func _start_level(index: int, announce := true) -> void:
	_level = clampi(index, 0, LEVELS.size() - 1)
	_tubes.clear()
	_poured.clear()
	_history.clear()
	_selected = -1
	_busy = false
	for tube: Array in LEVELS[_level]:
		_tubes.append(tube.duplicate())
		_poured.append(0)
	_level_label.text = "Level %d" % (_level + 1)
	_rebuild_tubes()
	if announce:
		Audio.play_sfx("whoosh")

func _rebuild_tubes() -> void:
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	_tube_views.clear()
	var count := _tubes.size()
	_grid.columns = 2 if count <= 4 else (4 if count <= 8 else 5)
	for i in count:
		var view := Tube.new()
		view.index = i
		view.colors = _tubes[i]
		view.selected = i == _selected
		view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		view.pressed.connect(func() -> void: _tap_tube(i))
		_grid.add_child(view)
		_tube_views.append(view)

func _tap_tube(index: int) -> void:
	if _busy:
		return
	if _selected < 0:
		if _tubes[index].is_empty():
			Audio.play_sfx("tap")
			return
		_selected = index
		Audio.play_sfx("tap")
		_refresh_views()
		return
	if _selected == index:
		_selected = -1
		Audio.play_sfx("tap")
		_refresh_views()
		return
	if can_pour(_selected, index):
		_pour(_selected, index, true)
		_selected = -1
	else:
		_selected = index if not _tubes[index].is_empty() else -1
		Audio.play_sfx("tap")
	_refresh_views()

func _refresh_views() -> void:
	for i in _tube_views.size():
		_tube_views[i].colors = _tubes[i]
		_tube_views[i].selected = i == _selected
		_tube_views[i].queue_redraw()

func can_pour(from_index: int, to_index: int) -> bool:
	return SortRules.can_pour(_tubes, from_index, to_index)

func _pour(from_index: int, to_index: int, record: bool) -> void:
	var amount := SortRules.pour(_tubes, from_index, to_index)
	if amount <= 0:
		return
	if record:
		_history.append([from_index, to_index, amount])
	_poured[from_index] = amount
	Audio.play_sfx("plop", randf_range(0.85, 1.2))
	_refresh_views()
	if SortRules.solved(_tubes):
		_complete()

func _undo() -> void:
	if _history.is_empty():
		Audio.play_sfx("tap")
		return
	var move: Array = _history.pop_back()
	var from_index := int(move[0])
	var to_index := int(move[1])
	var amount := int(move[2])
	var from: Array = _tubes[from_index]
	var to: Array = _tubes[to_index]
	for i in amount:
		if to.is_empty():
			break
		from.append(to.pop_back())
	_selected = -1
	Audio.play_sfx("boop")
	_refresh_views()

func _restart() -> void:
	_start_level(_level)


func _complete() -> void:
	if _busy:
		return
	_busy = true
	Audio.play_sfx("success")
	Voice.line("saved")
	var first := not _cleared.has(_level)
	Wallet.add(LEVEL_COINS, "watersort:level")
	Toast.pop(self, "+%d" % LEVEL_COINS, Palette.VIOLET_DEEP)
	if first:
		_cleared.append(_level)
		Wallet.add(FIRST_TIME_BONUS, "watersort:first")
		Saves.ns("watersort")["cleared"] = _cleared
		Saves.ns("watersort")["level"] = mini(_level + 1, LEVELS.size() - 1)
	Saves.mark_dirty()
	await get_tree().create_timer(0.9).timeout
	if not is_inside_tree():
		return
	_start_level(_level + 1 if _level + 1 < LEVELS.size() else _level)


class Background:
	extends Control

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Palette.PAPER)
		var unit := minf(size.x, size.y)
		draw_circle(Vector2(size.x * 0.85, size.y * 0.12), unit * 0.3, Color(Palette.candy(2), 0.14))
		draw_circle(Vector2(size.x * 0.12, size.y * 0.88), unit * 0.28, Color(Palette.candy(0), 0.12))


class Tube:
	extends Button
	var index := 0
	var colors: Array = []
	var selected := false

	func _ready() -> void:
		flat = true
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		custom_minimum_size = Vector2(0, 190.0 * Settings.ui_scale())

	func _draw() -> void:
		var lift := 14.0 if selected else 0.0
		var body := Rect2(Vector2(size.x * 0.22, 16.0 - lift), Vector2(size.x * 0.56, size.y - 34.0))
		if selected:
			Kit.shadow(self, body, 18)
		draw_style_box(Kit.box(Color("#efe6ee"), 20), body)
		var inner := body.grow(-7.0)
		var layer_height := inner.size.y / float(CAPACITY)
		for i in colors.size():
			var y := inner.position.y + inner.size.y - layer_height * float(i + 1)
			var color := Palette.candy(int(colors[i]) - 1)
			var rect := Rect2(Vector2(inner.position.x, y), Vector2(inner.size.x, layer_height))
			draw_rect(rect, color)
			draw_line(Vector2(rect.position.x, y), Vector2(rect.position.x + rect.size.x, y), Color(color.darkened(0.12), 0.6), 1.5)
		draw_rect(body, Palette.INK_SOFT, false, 3.0)
		if selected:
			draw_rect(body.grow(5.0), Palette.candy(1), false, 4.0)
