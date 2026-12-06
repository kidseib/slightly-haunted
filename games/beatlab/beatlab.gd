extends Control
## Beat Lab: tap a monster, it joins the song. Seven pods, twelve monsters.
## Everything is synthesised in one key at one tempo, and a change is applied on
## the next bar line so adding a sound never lands off the beat.
##
## Softly spooky only: the switch shifts to a minor key and a deeper palette.
## There is no gore trigger, no jumpscare and no copied character.

const PODS := 7
const SAVE_REWARD := 2
const REWARD_LIMIT := 3

var _players: Array[AudioStreamPlayer] = []
var _pods: Array = []
var _chips: Array = []
var _pods_row: GridContainer
var _tray: GridContainer
var _save_button: RoundButton
var _spooky := false
var _spooky_button: RoundButton

var _chips_on_pods: Array = []
var _streams: Dictionary = {}
var _position := 0.0
var _running := false
var _pending := false
var _rewards := 0
var _ref := ""

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_chips_on_pods.resize(PODS)
	_chips_on_pods.fill("")
	_build_audio()
	_build()
	_load_args()
	Settings.changed.connect(_on_settings_changed)
	Voice.line("beatlab")

func _exit_tree() -> void:
	for player in _players:
		player.stop()

func _build_audio() -> void:
	for i in PODS:
		var player := AudioStreamPlayer.new()
		player.bus = "Master"
		player.volume_db = -14.0
		add_child(player)
		_players.append(player)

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
	back.pressed.connect(func() -> void:
		_save(false)
		Router.home()
	)
	top.add_child(back)
	top.add_child(Kit.spacer())
	var title := Kit.label("Beat Lab", int(28 * Settings.ui_scale()), Palette.INK)
	top.add_child(title)
	top.add_child(Kit.spacer())
	_save_button = RoundButton.new()
	_save_button.glyph = "save"
	_save_button.accent = Palette.candy(2)
	_save_button.glyph_color = Palette.INK
	_save_button.pressed.connect(func() -> void: _save(true))
	top.add_child(_save_button)
	column.add_child(top)

	_pods_row = GridContainer.new()
	_pods_row.columns = 4
	_pods_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_pods_row.add_theme_constant_override("h_separation", int(8 * Settings.ui_scale()))
	_pods_row.add_theme_constant_override("v_separation", int(8 * Settings.ui_scale()))
	for i in PODS:
		var pod := Pod.new()
		pod.index = i
		pod.pressed.connect(func() -> void: _tap_pod(i))
		_pods_row.add_child(pod)
		_pods.append(pod)
	column.add_child(_pods_row)

	var tools := HBoxContainer.new()
	tools.alignment = BoxContainer.ALIGNMENT_CENTER
	tools.add_theme_constant_override("separation", int(12 * Settings.ui_scale()))
	_spooky_button = RoundButton.new()
	_spooky_button.glyph = "sparkle"
	_spooky_button.accent = Palette.CREAM
	_spooky_button.glyph_color = Palette.VIOLET_DEEP
	_spooky_button.pressed.connect(_toggle_spooky)
	tools.add_child(_spooky_button)
	var clear := RoundButton.new()
	clear.glyph = "close"
	clear.accent = Palette.CREAM
	clear.glyph_color = Palette.INK_SOFT
	clear.pressed.connect(_clear)
	tools.add_child(clear)
	column.add_child(tools)

	column.add_child(Kit.spacer())
	_tray = GridContainer.new()
	_tray.columns = 5
	_tray.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tray.add_theme_constant_override("h_separation", int(8 * Settings.ui_scale()))
	_tray.add_theme_constant_override("v_separation", int(8 * Settings.ui_scale()))
	column.add_child(_tray)
	_build_tray()
	_apply_visuals()

func _build_tray() -> void:
	for child in _tray.get_children():
		child.queue_free()
	_chips.clear()
	for item: Dictionary in BeatCharacters.ALL:
		var chip := Chip.new()
		chip.character = item
		chip.pressed.connect(func() -> void: _tap_chip(String(item["id"])))
		_tray.add_child(chip)
		_chips.append(chip)

func _apply_visuals() -> void:
	var spooky_skin := Palette.candy(4) if _spooky else Color("#f7f1ff")
	for i in _pods.size():
		_pods[i].character = _chips_on_pods[i]
		_pods[i].spooky = _spooky
		_pods[i].queue_redraw()
	for chip in _chips:
		chip.spooky = _spooky
		chip.queue_redraw()
	_spooky_button.accent = Palette.candy(4) if _spooky else Palette.CREAM
	_spooky_button.queue_redraw()

func _tap_chip(id: String) -> void:
	Audio.play_sfx("boop", randf_range(0.95, 1.15))
	var slot := _chips_on_pods.find("")
	if slot < 0:
		# Every pod is full: replace the last one, which is what a child expects.
		slot = PODS - 1
		_pods[slot].flash()
	_chips_on_pods[slot] = id
	_pending = true
	_apply_visuals()
	if not _running:
		_apply_streams()

func _tap_pod(index: int) -> void:
	Audio.play_sfx("tap")
	if String(_chips_on_pods[index]).is_empty():
		return
	_chips_on_pods[index] = ""
	_pending = true
	_apply_visuals()
	if _chips_on_pods.all(func(value: Variant) -> bool: return String(value).is_empty()):
		_stop_all()
		_pending = false

func _toggle_spooky() -> void:
	_spooky = not _spooky
	Audio.play_sfx("pop" if _spooky else "tap")
	_streams.clear()
	_pending = true
	_apply_visuals()
	if not _running:
		_apply_streams()

func _clear() -> void:
	for i in PODS:
		_chips_on_pods[i] = ""
	_pending = true
	_stop_all()
	_apply_visuals()
	Audio.play_sfx("whoosh")

func _stream_for(id: String) -> AudioStreamWAV:
	var key := "%s|%s" % [id, "spooky" if _spooky else "plain"]
	if _streams.has(key):
		return _streams[key]
	var character := BeatCharacters.find(id)
	var stream := Synth.stem(character, _spooky)
	_streams[key] = stream
	return stream

func _apply_streams() -> void:
	_pending = false
	_running = false
	# A parent can switch music off; the lab then goes quiet, and back on
	# starts the saved pods again at the next bar.
	if not Settings.music_on():
		_stop_all()
		return
	for i in PODS:
		var player := _players[i]
		player.stop()
		var id := String(_chips_on_pods[i])
		if id.is_empty():
			continue
		player.stream = _stream_for(id)
		player.play()
		_running = true
	_position = 0.0

func _stop_all() -> void:
	_running = false
	for player in _players:
		player.stop()

func _process(delta: float) -> void:
	if not _running or not Settings.music_on():
		return
	var before := _position
	_position = fmod(_position + delta, Synth.loop_seconds())
	if _pending and _position < before:
		_apply_streams()

func _on_settings_changed(key: String) -> void:
	if key != "music":
		return
	_pending = true
	if Settings.music_on():
		_apply_streams()
	else:
		_stop_all()

## Router calls this on pause and on Android back, so leaving never loses a
## mix that is on the pods but not yet saved.
func save_before_leave() -> void:
	_save(false)

func _load_args() -> void:
	var args: Dictionary = Router.take_args()
	var item: Variant = args.get("item", null)
	if item is Dictionary:
		_ref = String(item.get("ref", ""))
		_spooky = bool(item.get("spooky", false))
		var chips: Array = item.get("chips", [])
		for i in mini(PODS, chips.size()):
			_chips_on_pods[i] = String(chips[i])
		_apply_visuals()

func _save(announce: bool) -> void:
	if _chips_on_pods.all(func(value: Variant) -> bool: return String(value).is_empty()):
		return
	var stamp := str(Time.get_ticks_msec()) + "-" + str(randi() % 100000)
	if _ref.is_empty():
		_ref = stamp
	var item := {
		"ref": _ref,
		"game": "beatlab",
		"kind": "mix",
		"name": "Mix",
		"chips": _chips_on_pods.duplicate(),
		"spooky": _spooky,
		"glyph": "music",
	}
	var existing := false
	var items: Array = Saves.gallery()
	for i in items.size():
		if String(items[i].get("ref", "")) == _ref:
			items[i] = item
			existing = true
			break
	if existing:
		Saves.mark_dirty()
		Saves.save_now()
	else:
		Saves.add_gallery(item)
	if announce:
		Audio.play_sfx("success")
		Voice.line("saved")
		if not existing and _rewards < REWARD_LIMIT:
			_rewards += 1
			Wallet.add(SAVE_REWARD, "beatlab:save")
			Toast.pop(self, "+%d" % SAVE_REWARD, Palette.VIOLET_DEEP)


class Background:
	extends Control
	var spooky := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var base := Color("#2a2140") if spooky else Palette.PAPER
		draw_rect(Rect2(Vector2.ZERO, size), base)
		var unit := minf(size.x, size.y)
		for i in 4:
			var color := Color(Palette.candy(i + 2), 0.10)
			draw_circle(Vector2(size.x * (0.18 + 0.24 * i), size.y * (0.2 + 0.18 * (i % 2))), unit * 0.3, color)


class Pod:
	extends Button
	var index := 0
	var character := ""
	var spooky := false
	var _flash := 0.0

	func _ready() -> void:
		flat = true
		focus_mode = Control.FOCUS_NONE
		var side := 92.0 * Settings.ui_scale()
		custom_minimum_size = Vector2(side, side)
		pivot_offset = Vector2(side, side) * 0.5

	func flash() -> void:
		_flash = 0.35
		if not Settings.reduced_motion():
			var tween := create_tween()
			tween.tween_property(self, "scale", Vector2(1.12, 1.12), 0.08)
			tween.tween_property(self, "scale", Vector2.ONE, 0.16)

	func _process(delta: float) -> void:
		if _flash <= 0.0:
			return
		_flash -= delta
		queue_redraw()

	func _draw() -> void:
		var r := minf(size.x, size.y) * 0.42
		var center := size * 0.5
		var empty_color := Palette.CARD if not spooky else Color("#3a3152")
		draw_circle(center, r * 1.06, empty_color)
		draw_arc(center, r * 1.06, 0.0, TAU, 48, Palette.INK_SOFT if not spooky else Palette.candy(4), 2.0, true)
		if character.is_empty():
			Glyphs.draw(self, "ghost", center, r * 1.2, Color(Palette.INK, 0.18))
			return
		var color := BeatCharacters.color_of(character)
		draw_circle(center, r, color)
		Glyphs.draw(self, "ghost", center, r * 1.2, Color.WHITE)
		if _flash > 0.0:
			draw_arc(center, r * 1.2, 0.0, TAU, 48, Palette.candy(1), 4.0, true)


class Chip:
	extends Button
	var character: Dictionary = {}
	var spooky := false

	func _ready() -> void:
		flat = true
		focus_mode = Control.FOCUS_NONE
		var side := 92.0 * Settings.ui_scale()
		custom_minimum_size = Vector2(side, side)
		pivot_offset = Vector2(side, side) * 0.5
		button_down.connect(func() -> void:
			if not Settings.reduced_motion():
				scale = Vector2(0.88, 0.88)
		)
		button_up.connect(func() -> void:
			if not Settings.reduced_motion():
				scale = Vector2.ONE
		)

	func _draw() -> void:
		var r := minf(size.x, size.y) * 0.44
		var center := size * 0.5
		var color := Color.from_string(String(character.get("color", "#ffffff")), Color.WHITE)
		if spooky:
			color = color.darkened(0.12).lerp(Palette.candy(4), 0.35)
		draw_circle(center + Vector2(0, 2), r, Color(0.13, 0.1, 0.18, 0.12))
		draw_circle(center, r, color)
		Glyphs.draw(self, "ghost", center, r * 1.2, Color.WHITE)
