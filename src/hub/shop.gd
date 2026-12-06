extends Control
## The cosmetics shelf. Coins only, earned by playing. Nothing costs money and
## nothing is ever locked behind waiting.

var _grid: GridContainer
var _preview: Monster
var _coins: Label
var _buy: Button
var _selected := ""
var _kind := "hat"

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	Wallet.coins_changed.connect(_on_coins)
	Catalog.changed.connect(_refresh_states)
	Voice.line("shop")

func _build() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad := int(18 * Settings.ui_scale())
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, pad)
	add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", int(12 * Settings.ui_scale()))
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

	_preview = Monster.new()
	_preview.skin = Catalog.skin_color()
	_preview.hat = Catalog.worn_id("hat")
	_preview.custom_minimum_size = Vector2(112, 112) * Settings.ui_scale()
	top.add_child(_preview)
	top.add_child(Kit.spacer())

	var coins := Kit.panel(Palette.CREAM, 28)
	var coin_row := HBoxContainer.new()
	coin_row.add_theme_constant_override("separation", 8)
	var icon := GlyphIcon.new()
	icon.glyph = "coin"
	icon.color = Palette.CARD
	icon.custom_minimum_size = Vector2(34, 34) * Settings.ui_scale()
	coin_row.add_child(icon)
	_coins = Kit.label(str(Wallet.total()), int(24 * Settings.ui_scale()), Palette.INK)
	coin_row.add_child(_coins)
	coins.add_child(coin_row)
	top.add_child(coins)
	column.add_child(top)

	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", int(16 * Settings.ui_scale()))
	for pair: Array in [["hat", "hat"], ["skin", "sparkle"], ["room", "gallery"]]:
		var tab := RoundButton.new()
		tab.glyph = String(pair[1])
		tab.accent = Palette.candy(2) if String(pair[0]) == _kind else Palette.CREAM
		tab.glyph_color = Palette.INK
		var kind := String(pair[0])
		tab.pressed.connect(func() -> void: _show_kind(kind))
		tabs.add_child(tab)
	column.add_child(tabs)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", int(12 * Settings.ui_scale()))
	scroll.add_child(content)
	_grid = GridContainer.new()
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	content.add_child(_grid)

	# The buy button scrolls with the shelf. On a 640x360 phone the fixed
	# header and tabs leave too little height for a pinned footer.
	_buy = Kit.big_button("Get it", Palette.candy(1))
	_buy.visible = false
	_buy.pressed.connect(_confirm_buy)
	content.add_child(_buy)
	_show_kind(_kind)
	resized.connect(_resize)
	_resize()

func _show_kind(kind: String) -> void:
	_kind = kind
	_selected = ""
	_buy.visible = false
	Audio.play_sfx("tap")
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	for item: Dictionary in Catalog.by_kind(kind):
		var tile := ShopTile.new()
		tile.item = item
		tile.selected = String(item["id"]) == _selected
		tile.pressed.connect(func() -> void: _pick(item))
		_grid.add_child(tile)
	_resize()

func _pick(item: Dictionary) -> void:
	var id := String(item["id"])
	if Catalog.is_owned(id):
		Catalog.equip(id)
		_refresh_preview()
		return
	_selected = id
	Audio.play_sfx("tap")
	var cost := int(item["cost"])
	_buy.text = "Get it · %d" % cost
	_buy.visible = true
	_buy.disabled = not Wallet.can_afford(cost)
	for tile in _grid.get_children():
		if tile is ShopTile:
			tile.selected = String(tile.item["id"]) == id
			tile.queue_redraw()

func _confirm_buy() -> void:
	if _selected.is_empty():
		return
	var item := Catalog.find(_selected)
	if item.is_empty():
		return
	var cost := int(item["cost"])
	Confirm.ask(self, "Spend %d coins?" % cost, func() -> void:
		if Catalog.buy(_selected):
			Catalog.equip(_selected)
			_refresh_preview()
			_selected = ""
			_buy.visible = false
	)


func _refresh_preview() -> void:
	if _preview != null:
		_preview.skin = Catalog.skin_color()
		_preview.hat = Catalog.worn_id("hat")
		_preview.queue_redraw()

func _refresh_states() -> void:
	for tile in _grid.get_children():
		if tile is ShopTile:
			tile.queue_redraw()
	_refresh_preview()

func _on_coins(total: int, _delta: int, _reason: String) -> void:
	if _coins != null:
		_coins.text = str(total)
	if _buy != null and _buy.visible and not _selected.is_empty():
		_buy.disabled = not Wallet.can_afford(int(Catalog.find(_selected).get("cost", 0)))

func _resize() -> void:
	if _grid != null:
		_grid.columns = clampi(int(size.x / (180.0 * Settings.ui_scale())), 3, 6)


class ShopTile:
	extends Button
	var item: Dictionary = {}
	var selected := false

	func _ready() -> void:
		flat = true
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		custom_minimum_size = Vector2(0, 132.0 * Settings.ui_scale())

	func _draw() -> void:
		var accent := Color.from_string(String(item.get("accent", "#ffffff")), Color.WHITE)
		var id := String(item.get("id", ""))
		var owned := Catalog.is_owned(id)
		var worn := Catalog.worn_id(String(item.get("kind", "hat"))) == id
		var stroke := 4.0 if (selected or worn) else 0.0
		var stroke_color := Palette.VIOLET_DEEP if worn else Palette.candy(1)
		Kit.shadow(self, Rect2(Vector2(0, 3), size), 24)
		draw_style_box(Kit.box(Palette.CARD, 24, int(stroke), stroke_color), Rect2(Vector2.ZERO, size - Vector2(0, 4)))
		var radius := minf(size.x, size.y) * 0.2
		var center := size * 0.5 - Vector2(0.0, 10.0)
		draw_circle(center, radius, accent)
		Glyphs.draw(self, "check" if owned else "coin", center, radius * 0.9, Palette.INK if owned else Palette.CARD)
		var font := get_theme_default_font()
		var label := "Got it" if owned else str(int(item.get("cost", 0)))
		draw_string(font, Vector2(0.0, size.y - 14.0), label, HORIZONTAL_ALIGNMENT_CENTER, size.x, int(20 * Settings.ui_scale()), Palette.INK_SOFT)
