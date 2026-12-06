extends Control
## The home screen. Lists every game it finds, shows the coins, and opens the
## gallery, the cosmetics shelf and settings. It knows no game by name.

const GALLERY := "res://src/hub/gallery.gd"
const SHOP := "res://src/hub/shop.gd"
const SETTINGS := "res://src/hub/settings_screen.gd"

var _grid: GridContainer
var _coins: Label
var _mascot: Monster
var _twinkle := 0.0
var _stars: Array[Vector3] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_make_stars()
	_build()
	Wallet.coins_changed.connect(_on_coins_changed)
	_refresh_coins()
	if not Games.all().is_empty():
		Voice.line("hub")
	resized.connect(_resize_grid)
	_resize_grid()

func _process(delta: float) -> void:
	_twinkle += delta
	queue_redraw()

func _make_stars() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 90210
	for i in 22:
		_stars.append(Vector3(rng.randf(), rng.randf(), rng.randf_range(0.6, 1.6)))

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Palette.PAPER)
	_draw_room()
	var unit := minf(size.x, size.y)
	draw_circle(Vector2(size.x * 0.14, size.y * 0.16), unit * 0.36, Color(Palette.candy(3), 0.16))
	draw_circle(Vector2(size.x * 0.88, size.y * 0.1), unit * 0.3, Color(Palette.candy(0), 0.14))
	draw_circle(Vector2(size.x * 0.9, size.y * 0.94), unit * 0.34, Color(Palette.candy(2), 0.14))
	var twinkle := 0.0 if Settings.reduced_motion() else _twinkle
	for star: Vector3 in _stars:
		var pos := Vector2(star.x * size.x, star.y * size.y)
		var pulse := 0.6 + 0.4 * sin(twinkle * star.z + star.x * 10.0)
		var color := Color(Palette.VIOLET, 0.16 * pulse)
		Glyphs.star(self, pos, 6.0 * star.z, color, 4)

## The equipped room is the hub's own backdrop: every room a child buys is
## visible here immediately, in its shape and accent colour.
func _draw_room() -> void:
	var room := Catalog.worn("room")
	if room.is_empty():
		return
	var accent := Color.from_string(String(room.get("accent", "#ffd9c0")), Color("#ffd9c0"))
	var floor_y := size.y * 0.72
	draw_rect(Rect2(Vector2(0, floor_y), Vector2(size.x, size.y - floor_y)), accent)
	draw_rect(Rect2(Vector2(0, floor_y), Vector2(size.x, 4.0)), Color(accent.darkened(0.15), 0.5))
	var unit := minf(size.x, size.y)
	match String(room.get("shape", "cozy")):
		"garden":
			for i in 6:
				var x := size.x * (0.08 + 0.16 * i)
				draw_circle(Vector2(x, floor_y - 16.0), unit * 0.02, Color("#7ec98f"))
				draw_line(Vector2(x, floor_y + 8.0), Vector2(x, floor_y - 16.0), Color("#5aa86d"), 3.0)
		"spooky":
			for i in 5:
				Glyphs.star(self, Vector2(size.x * (0.1 + 0.2 * i), size.y * 0.24), unit * 0.018, Color(accent.lightened(0.4), 0.5), 4)
			draw_circle(Vector2(size.x * 0.78, size.y * 0.18), unit * 0.06, Color("#fff2b8"))
		"moon":
			draw_circle(Vector2(size.x * 0.8, size.y * 0.16), unit * 0.07, Color("#fff4c9"))
			for i in 4:
				draw_circle(Vector2(size.x * (0.14 + 0.2 * i), size.y * 0.82), unit * 0.03, Color(accent.darkened(0.2), 0.35))
		"kitchen":
			for i in 8:
				var x := size.x * (0.06 + 0.11 * i)
				draw_line(Vector2(x, floor_y + 6.0), Vector2(x, size.y - 6.0), Color(accent.darkened(0.12), 0.35), 2.0)
		_:
			draw_circle(Vector2(size.x * 0.18, size.y * 0.3), unit * 0.22, Color(accent.lightened(0.4), 0.35))

func _build() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad := int(20 * Settings.ui_scale())
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, pad)
	add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", int(16 * Settings.ui_scale()))
	margin.add_child(column)
	column.add_child(_build_header())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)

	_grid = GridContainer.new()
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 16)
	_grid.add_theme_constant_override("v_separation", 16)
	scroll.add_child(_grid)
	_fill_grid()

func _build_header() -> Control:
	# Two short rows instead of one crowded line: big fingers get the side
	# buttons at the bottom and the title never squeezes a touch target.
	var header := VBoxContainer.new()
	header.add_theme_constant_override("separation", int(10 * Settings.ui_scale()))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)

	_mascot = Monster.new()
	_mascot.skin = Catalog.skin_color()
	_mascot.hat = Catalog.worn_id("hat")
	_mascot.custom_minimum_size = Vector2(100, 100) * Settings.ui_scale()
	_mascot.tooltip_text = ""
	_mascot.tapped.connect(_on_mascot)
	row.add_child(_mascot)

	var titles := VBoxContainer.new()
	titles.add_theme_constant_override("separation", 0)
	titles.alignment = BoxContainer.ALIGNMENT_CENTER
	var title := Kit.label("Slightly Haunted", int(32 * Settings.ui_scale()), Palette.INK)
	title.add_theme_constant_override("outline_size", 0)
	titles.add_child(title)
	titles.add_child(Kit.label("certified spooky fun", int(16 * Settings.ui_scale()), Palette.INK_SOFT))
	row.add_child(titles)

	row.add_child(Kit.spacer())

	var coins := Kit.panel(Palette.CREAM, 28)
	var coins_row := HBoxContainer.new()
	coins_row.add_theme_constant_override("separation", 8)
	var coin_icon := GlyphIcon.new()
	coin_icon.glyph = "coin"
	coin_icon.color = Palette.CARD
	coin_icon.custom_minimum_size = Vector2(34, 34) * Settings.ui_scale()
	coins_row.add_child(coin_icon)
	_coins = Kit.label("0", int(26 * Settings.ui_scale()), Palette.INK)
	coins_row.add_child(_coins)
	coins.add_child(coins_row)
	row.add_child(coins)
	header.add_child(row)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", int(16 * Settings.ui_scale()))
	actions.add_child(Kit.spacer())

	var gallery := RoundButton.new()
	gallery.glyph = "gallery"
	gallery.accent = Palette.candy(3)
	gallery.glyph_color = Palette.INK
	gallery.pressed.connect(func() -> void: Router.go(GALLERY, "gallery"))
	actions.add_child(gallery)

	var shop := RoundButton.new()
	shop.glyph = "shop"
	shop.accent = Palette.candy(0)
	shop.glyph_color = Palette.INK
	shop.pressed.connect(func() -> void: Router.go(SHOP, "shop"))
	actions.add_child(shop)

	var gear := RoundButton.new()
	gear.glyph = "gear"
	gear.accent = Palette.SOFT
	gear.glyph_color = Palette.VIOLET_DEEP
	gear.pressed.connect(func() -> void: Router.go(SETTINGS, "settings"))
	actions.add_child(gear)
	header.add_child(actions)
	return header

func _fill_grid() -> void:
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	for game: Variant in Games.all():
		var card := GameCard.new()
		card.title = String(game.get("title"))
		card.subtitle = String(game.get("subtitle"))
		card.accent = game.get("accent")
		card.glyph_name = String(game.get("icon"))
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.pressed.connect(func() -> void: _open(game))
		_grid.add_child(card)

func _resize_grid() -> void:
	if _grid == null:
		return
	_grid.columns = clampi(int(size.x / (300.0 * Settings.ui_scale())), 2, 4)

func _open(game: Variant) -> void:
	Audio.play_sfx("whoosh")
	Router.open_game(game)

func _on_mascot() -> void:
	Voice.say("Boo! Pick a game!")
	_mascot.mood = "surprised"
	await get_tree().create_timer(0.6).timeout
	if is_instance_valid(_mascot):
		_mascot.mood = "happy"

func _refresh_coins() -> void:
	if _coins != null:
		_coins.text = str(Wallet.total())

func _on_coins_changed(total: int, _delta: int, _reason: String) -> void:
	if _coins != null:
		_coins.text = str(total)
