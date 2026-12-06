extends Control
## Everything the child made in one place: drawings, music mixes and worlds.
## A long press offers to remove something, always behind a big yes/no.

var _grid: GridContainer
var _empty: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	Voice.line("gallery")

func _build() -> void:
	add_child(_background())
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad := int(18 * Settings.ui_scale())
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, pad)
	add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", int(14 * Settings.ui_scale()))
	margin.add_child(column)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var back := RoundButton.new()
	back.glyph = "back"
	back.accent = Palette.SOFT
	back.glyph_color = Palette.VIOLET_DEEP
	back.pressed.connect(Router.home)
	row.add_child(back)
	row.add_child(Kit.spacer())
	row.add_child(Kit.label("Your stuff", int(30 * Settings.ui_scale()), Palette.INK))
	row.add_child(Kit.spacer())
	var filler := Control.new()
	filler.custom_minimum_size = Vector2(Kit.tap_size(), 0)
	row.add_child(filler)
	column.add_child(row)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)

	_grid = GridContainer.new()
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 14)
	_grid.add_theme_constant_override("v_separation", 14)
	scroll.add_child(_grid)

	_empty = Kit.label("Nothing here yet. Go make something!", int(24 * Settings.ui_scale()), Palette.INK_SOFT)
	_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_empty)

	_fill()
	resized.connect(_resize)
	_resize()

func _background() -> Control:
	var canvas := Background.new()
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return canvas

func _fill() -> void:
	for child in _grid.get_children():
		child.queue_free()
	var items: Array = Saves.gallery()
	_empty.visible = items.is_empty()
	for item: Dictionary in items:
		var thumb := GalleryThumb.new()
		thumb.item = item
		thumb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		thumb.opened.connect(_open)
		thumb.removed.connect(_remove)
		_grid.add_child(thumb)

func _resize() -> void:
	if _grid == null:
		return
	_grid.columns = clampi(int(size.x / (220.0 * Settings.ui_scale())), 2, 5)

func _open(item: Dictionary) -> void:
	var game_id := String(item.get("game", ""))
	var game: Variant = Games.get_game(game_id)
	if game == null:
		return
	Audio.play_sfx("whoosh")
	Router.open_game_with(game, {"ref": item.get("ref", ""), "item": item})

func _remove(item: Dictionary) -> void:
	var ref := String(item.get("ref", ""))
	Confirm.ask(self, "Remove this one?", func() -> void:
		Saves.remove_gallery(ref)
		_fill()
	)


class Background:
	extends Control

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Palette.PAPER)
		var unit := minf(size.x, size.y)
		draw_circle(Vector2(size.x * 0.1, size.y * 0.9), unit * 0.3, Color(Palette.candy(4), 0.12))
		draw_circle(Vector2(size.x * 0.92, size.y * 0.12), unit * 0.28, Color(Palette.candy(2), 0.12))
