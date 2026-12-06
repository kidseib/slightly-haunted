extends Control
## Monster Rush: swipe left and right to change lanes, swipe up to jump and
## down to duck. Bonking is a joke — the monster flops, spins and carries on.
## Nothing is lost, there is no game over, and coins are banked as they are
## picked up.

const LANES := 3
const START_SPEED := 300.0
const MAX_SPEED := 760.0
const GRAVITY := 2600.0
const JUMP_SPEED := 900.0

var _player: Monster
var _lane := 1
var _lane_visual := 1.0
var _jump := 0.0
var _jump_v := 0.0
var _slide := 0.0
var _speed := START_SPEED
var _distance := 0.0
var _spawn := 1.0
var _items: Array = []
var _time := 0.0
var _hurt := 0.0
var _bonks := 0
var _press := Vector2.ZERO
var _dragged := false
var _handled := false
var _coins := 0
var _coin_label: Label
var _scroll := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	Voice.line("monsterrun")

func _build() -> void:
	var top := HBoxContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	var pad := int(16 * Settings.ui_scale())
	top.offset_left = pad
	top.offset_right = -pad
	top.offset_top = pad
	top.add_theme_constant_override("separation", 10)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)

	var back := RoundButton.new()
	back.glyph = "back"
	back.accent = Palette.PAPER
	back.glyph_color = Palette.INK
	back.pressed.connect(Router.home)
	top.add_child(back)
	top.add_child(Kit.spacer())

	var pill := Kit.panel(Palette.PAPER, 26)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var coin := GlyphIcon.new()
	coin.glyph = "coin"
	coin.color = Palette.VIOLET_DEEP
	coin.custom_minimum_size = Vector2(32, 32) * Settings.ui_scale()
	row.add_child(coin)
	_coin_label = Kit.label("0", int(24 * Settings.ui_scale()), Palette.INK)
	row.add_child(_coin_label)
	pill.add_child(row)
	top.add_child(pill)

	_player = Monster.new()
	_player.skin = Catalog.skin_color()
	_player.hat = Catalog.worn_id("hat")
	var side := 120.0 * Settings.ui_scale()
	_player.custom_minimum_size = Vector2(side, side)
	_player.size = Vector2(side, side)
	_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_player)

func _lane_x(index: float) -> float:
	var usable := size.x * 0.72
	var start := size.x * 0.14
	return start + usable * (index / float(LANES - 1))

func _process(delta: float) -> void:
	_time += delta
	_scroll += _speed * delta
	_speed = minf(MAX_SPEED, _speed + delta * 7.0)
	_distance += _speed * delta

	if _jump > 0.0 or _jump_v > 0.0:
		_jump_v -= GRAVITY * delta
		_jump = maxf(0.0, _jump + _jump_v * delta)
		if _jump <= 0.0:
			_jump = 0.0
			_jump_v = 0.0
	if _slide > 0.0:
		_slide = maxf(0.0, _slide - delta)
	if _hurt > 0.0:
		_hurt = maxf(0.0, _hurt - delta)

	_lane_visual = move_toward(_lane_visual, float(_lane), delta * 8.0)
	_spawn -= delta
	if _spawn <= 0.0:
		_spawn = clampf(0.95 - _speed / 1400.0, 0.38, 0.95)
		_spawn_item()

	var player_center := Vector2(_lane_x(_lane_visual), _player_y() + _player.size.y * 0.5)
	for i in range(_items.size() - 1, -1, -1):
		var item: Dictionary = _items[i]
		item["y"] = float(item["y"]) + _speed * delta
		var item_y := float(item["y"])
		if item_y > size.y + 160.0:
			_items.remove_at(i)
			continue
		var item_center := Vector2(_lane_x(float(item["lane"])), item_y)
		var reach := 62.0 * Settings.ui_scale()
		if item_center.distance_to(player_center) > reach:
			continue
		var kind := String(item["kind"])
		match kind:
			"coin":
				_items.remove_at(i)
				_collect(item_center)
			"block":
				if _jump < 46.0 * Settings.ui_scale():
					_bonk(i)
			"hover":
				if _slide <= 0.0:
					_bonk(i)
			"wall":
				_bonk(i)

	if _player != null:
		_player.position = Vector2(
			_lane_x(_lane_visual) - _player.size.x * 0.5,
			_player_y()
		)
		_player.rotation = _hurt * 2.2 if _hurt > 0.0 else 0.0
		_player.scale = Vector2(1.0 + _slide * 0.35, 1.0 - _slide * 0.22) if _slide > 0.0 else Vector2.ONE
	queue_redraw()

func _player_y() -> float:
	var ground := size.y - 150.0 * Settings.ui_scale()
	return ground - _jump - _player.size.y * 0.5

func _spawn_item() -> void:
	var lane := randi() % LANES
	var roll := randf()
	var kind := "coin"
	if roll > 0.82:
		kind = "wall"
	elif roll > 0.62:
		kind = "block"
	elif roll > 0.5:
		kind = "hover"
	if kind == "coin" and randf() < 0.5:
		# a little trail of coins, which is satisfying to sweep up
		for i in 3:
			_items.append({"kind": "coin", "lane": lane, "y": -120.0 - float(i) * 74.0})
		return
	_items.append({"kind": kind, "lane": lane, "y": -120.0})

func _collect(at: Vector2) -> void:
	_coins += 1
	Wallet.add(1, "monsterrun:coin")
	Audio.play_sfx("coin", randf_range(0.95, 1.3))
	var sparkle := Sparkle.new()
	add_child(sparkle)
	# Sparkle sizes itself in _ready, so place it after adding it.
	sparkle.position = at - sparkle.size * 0.5
	sparkle.modulate = Palette.candy(1)
	if _coin_label != null:
		_coin_label.text = str(_coins)

func _bonk(index: int) -> void:
	if _hurt > 0.6:
		return
	_bonks += 1
	_hurt = 1.0
	_speed = maxf(START_SPEED, _speed - 90.0)
	items_clear_near(index)
	Audio.play_sfx("plop", randf_range(0.8, 1.0))
	Audio.play_sfx("boop", 0.8)
	Toast.pop(self, "bonk!", Palette.candy(7))

func items_clear_near(index: int) -> void:
	if index >= 0 and index < _items.size():
		_items.remove_at(index)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_press = event.position
			_dragged = false
			_handled = false
		else:
			_release(event.position)
	elif event is InputEventScreenDrag:
		_drag(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press = event.position
			_dragged = false
			_handled = false
		else:
			_release(event.position)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_drag(event.position)

func _drag(at: Vector2) -> void:
	if _handled:
		return
	var offset := at - _press
	var threshold := 44.0 * Settings.ui_scale()
	if absf(offset.x) < threshold and absf(offset.y) < threshold:
		return
	_dragged = true
	_handled = true
	if absf(offset.x) > absf(offset.y):
		_move_lane(1 if offset.x > 0.0 else -1)
	elif offset.y < 0.0:
		_do_jump()
	else:
		_do_slide()

func _release(at: Vector2) -> void:
	if _dragged:
		return
	var threshold := 44.0 * Settings.ui_scale()
	if at.y - _press.y < -threshold:
		_do_jump()
		return
	if absf(at.x - _press.x) > threshold:
		_move_lane(1 if at.x > _press.x else -1)
		return
	# A plain tap on a side moves that way, which is easier for small fingers.
	if at.x < size.x * 0.35:
		_move_lane(-1)
	elif at.x > size.x * 0.65:
		_move_lane(1)

func _move_lane(direction: int) -> void:
	var next := clampi(_lane + direction, 0, LANES - 1)
	if next == _lane:
		Audio.play_sfx("tap")
		return
	_lane = next
	Audio.play_sfx("whoosh", 1.2)

func _do_jump() -> void:
	if _jump > 0.0 or _jump_v > 0.0:
		return
	_jump_v = JUMP_SPEED
	_jump = 1.0
	Audio.play_sfx("pop", 1.3)

func _do_slide() -> void:
	_slide = 0.62
	Audio.play_sfx("whoosh", 0.9)

func _draw() -> void:
	_draw_sky()
	_draw_hills()
	_draw_lanes()
	for item: Dictionary in _items:
		_draw_item(item)

func _draw_sky() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#ffe9d6"))
	var bands := 6
	for i in bands:
		var t := float(i) / float(bands)
		var rect := Rect2(0.0, size.y * 0.5 * (1.0 - t) - size.y * 0.04, size.x, size.y * 0.08)
		draw_rect(rect, Color("#ffe9d6").lerp(Color("#ffd0e2"), t * 0.8))
	for i in 16:
		var x := fmod(float(i) * 97.0 + _scroll * 0.04, size.x + 80.0) - 40.0
		var y := fmod(float(i) * 53.0, size.y * 0.45) + 6.0
		Glyphs.star(self, Vector2(x, y), 5.0, Color(Palette.VIOLET, 0.22), 4)
	draw_circle(Vector2(size.x * 0.82, size.y * 0.1), size.x * 0.07, Color("#fff2b8"))

func _draw_hills() -> void:
	var ground := size.y - 130.0 * Settings.ui_scale()
	draw_rect(Rect2(0.0, ground, size.x, size.y - ground), Color("#b9ebd0"))
	var offset := fmod(_scroll * 0.35, size.x * 0.5)
	for i in 6:
		var x := float(i) * size.x * 0.5 - offset
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - size.x * 0.05, ground + 10.0),
			Vector2(x + size.x * 0.25, ground - size.y * 0.12),
			Vector2(x + size.x * 0.55, ground + 10.0),
		]), Palette.candy(i % 5).lerp(Color("#b9ebd0"), 0.55))

func _draw_lanes() -> void:
	var ground := size.y - 130.0 * Settings.ui_scale()
	for i in range(-1, LANES + 1):
		var x := _lane_x(float(i))
		for j in 8:
			var y := size.y * 0.3 + float(j) * 70.0 + fmod(_scroll * 0.6, 70.0)
			draw_line(Vector2(x, y), Vector2(x, y + 26.0), Color(1, 1, 1, 0.28), 3.0)
	draw_line(Vector2(0.0, ground), Vector2(size.x, ground), Color(1, 1, 1, 0.4), 4.0)

func _draw_item(item: Dictionary) -> void:
	var center := Vector2(_lane_x(float(item["lane"])), float(item["y"]))
	match String(item["kind"]):
		"coin":
			draw_circle(center, 18.0 * Settings.ui_scale(), Palette.candy(1))
			Glyphs.star(self, center, 11.0 * Settings.ui_scale(), Color.WHITE, 5)
		"block":
			var rect := Rect2(center - Vector2(34, 22) * Settings.ui_scale(), Vector2(68, 44) * Settings.ui_scale())
			Kit.shadow(self, Rect2(rect.position + Vector2(0, 4), rect.size), 14)
			draw_style_box(Kit.box(Palette.candy(4), 14), rect)
			Glyphs.draw(self, "ghost", rect.get_center(), rect.size.y * 0.8, Color.WHITE)
		"hover":
			var rect := Rect2(center - Vector2(38, 20) * Settings.ui_scale(), Vector2(76, 40) * Settings.ui_scale())
			draw_style_box(Kit.box(Palette.candy(3), 18), rect)
			draw_line(rect.position + Vector2(0, 6), rect.position + Vector2(rect.size.x, 6), Color.WHITE, 3.0)
		"wall":
			var rect := Rect2(center - Vector2(46, 60) * Settings.ui_scale(), Vector2(92, 120) * Settings.ui_scale())
			Kit.shadow(self, Rect2(rect.position + Vector2(0, 5), rect.size), 18)
			draw_style_box(Kit.box(Palette.candy(7), 18), rect)
			Glyphs.draw(self, "puzzle", rect.get_center(), rect.size.x * 0.6, Color.WHITE)


class Sparkle:
	extends Control
	var _time := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = Vector2(70, 70)

	func _process(delta: float) -> void:
		_time += delta
		if _time > 0.5:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var progress := _time / 0.5
		Glyphs.star(self, size * 0.5, 18.0 * (1.0 - progress * 0.6), Color(modulate.r, modulate.g, modulate.b, 1.0 - progress), 4)
