extends Control
## Settings, all optional. Nothing here gates play. The grown-ups corner is
## behind a long press so a child never lands in it by accident.

var _rows: Array = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()

func _build() -> void:
	var background := Background.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad := int(18 * Settings.ui_scale())
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, pad)
	add_child(margin)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin.add_child(scroll)

	var column := VBoxContainer.new()
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", int(12 * Settings.ui_scale()))
	scroll.add_child(column)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	var back := RoundButton.new()
	back.glyph = "back"
	back.accent = Palette.SOFT
	back.glyph_color = Palette.VIOLET_DEEP
	back.pressed.connect(Router.home)
	top.add_child(back)
	top.add_child(Kit.spacer())
	top.add_child(Kit.label("Settings", int(28 * Settings.ui_scale()), Palette.INK))
	top.add_child(Kit.spacer())
	var filler := Control.new()
	filler.custom_minimum_size = Vector2(Kit.tap_size(), 0)
	top.add_child(filler)
	column.add_child(top)

	column.add_child(_row("quiet", "Soft sounds", "speaker", "quiet"))
	column.add_child(_row("sound", "Sounds", "speaker", "sound"))
	column.add_child(_row("music", "Music", "music", "music"))
	column.add_child(_row("voice", "Talking", "speaker", "voice"))
	column.add_child(_row("reduced_motion", "Calm motion", "sparkle", "reduced_motion"))
	column.add_child(_row("big_ui", "Bigger buttons", "blocks", "big_ui"))

	column.add_child(Kit.spacer())
	var grown := GrownRow.new()
	grown.held_long.connect(_open_grownups)
	column.add_child(grown)

func _row(title: String, label: String, icon: String, key: String) -> Control:
	var panel := Kit.panel(Palette.CARD, 24)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var glyph := GlyphIcon.new()
	glyph.glyph = icon
	glyph.color = Palette.VIOLET_DEEP
	glyph.custom_minimum_size = Vector2(38, 38) * Settings.ui_scale()
	row.add_child(glyph)
	row.add_child(Kit.label(label, int(24 * Settings.ui_scale()), Palette.INK))
	row.add_child(Kit.spacer())
	var toggle := Switch.new()
	toggle.on = bool(Settings.get_value(key))
	toggle.pressed.connect(func() -> void:
		var value := Settings.toggle(key)
		toggle.on = value
		toggle.queue_redraw()
		Audio.play_sfx("pop" if value else "tap")
	)
	row.add_child(toggle)
	panel.add_child(row)
	return panel

func _open_grownups() -> void:
	Audio.play_sfx("success")
	var panel := GrownUps.new()
	panel.closed.connect(Router.dismiss_overlay)
	Router.open_overlay(panel)


class Background:
	extends Control

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Palette.PAPER)
		var unit := minf(size.x, size.y)
		draw_circle(Vector2(size.x * 0.15, size.y * 0.1), unit * 0.28, Color(Palette.candy(3), 0.12))


class Switch:
	extends Button
	var on := false

	func _ready() -> void:
		flat = true
		focus_mode = Control.FOCUS_NONE
		custom_minimum_size = Vector2(124, 92) * Settings.ui_scale()
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _draw() -> void:
		var height := size.y * 0.72
		var width := size.x
		var rect := Rect2(Vector2(0, (size.y - height) * 0.5), Vector2(width, height))
		var radius := int(height * 0.5)
		draw_style_box(Kit.box(Palette.candy(2) if on else Color("#e6dcd2"), radius), rect)
		var knob := height * 0.84
		var x := rect.position.x + (width - knob - height * 0.08 if on else height * 0.08)
		draw_circle(Vector2(x + knob * 0.5, rect.position.y + height * 0.5), knob * 0.5, Color.WHITE)


class GrownRow:
	extends Button
	signal held_long
	signal released

	var _time := 0.0
	var _holding := false

	func _ready() -> void:
		flat = true
		focus_mode = Control.FOCUS_NONE
		custom_minimum_size = Vector2(0, 92.0 * Settings.ui_scale())
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	const HOLD := 1.2

	func _process(delta: float) -> void:
		if not _holding:
			return
		_time += delta
		if _time > HOLD:
			_holding = false
			held_long.emit()
			queue_redraw()
		else:
			queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			_holding = event.pressed
			_time = 0.0
			queue_redraw()
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			_holding = event.pressed
			_time = 0.0
			queue_redraw()

	func _draw() -> void:
		var font := get_theme_default_font()
		var color := Palette.INK_SOFT
		draw_string(font, Vector2(0, size.y * 0.62), "For grown-ups: press and hold", HORIZONTAL_ALIGNMENT_CENTER, size.x, int(17 * Settings.ui_scale()), color)
		if _holding:
			var progress := clampf(_time / HOLD, 0.0, 1.0)
			draw_line(Vector2(size.x * 0.2, size.y - 6.0), Vector2(size.x * 0.8, size.y - 6.0), Palette.candy(4), 4.0)
			draw_line(Vector2(size.x * 0.2, size.y - 6.0), Vector2(size.x * 0.2 + size.x * 0.6 * progress, size.y - 6.0), Palette.VIOLET_DEEP, 4.0)
