extends Control
## Boo Crew: an endless three-lane runner. Swipe left or right to move, tap a
## lane to boo down it, and every grump you bop (or that reaches you) joins the
## parade behind you. The crew fires the extra boos. No timer, no lives, no game
## over, nothing lost: the parade only ever grows.

const START_SPEED := 90.0
const PLAYER_SCALE := 108.0

var _player: Monster
var _lane := 1
var _lane_visual := 1.0
var _army := 1
var _best := 1
var _coins := 0
var _time := 0.0
var _scroll := 0.0
var _spawn := 0.8
var _shoot := 0.0
var _hint := 0.0
var _milestone := 0
var _hurt := 0.0
var _jump := 0.0
var _jump_v := 0.0
var _press := Vector2.ZERO
var _dragged := false
var _handled := false
var _enemies: Array = []
var _shots: Array = []
var _effects: Array = []
var _coin_label: Label
var _crew_label: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	var ns := Saves.ns("boocrew")
	_best = maxi(int(ns.get("best", 1)), 1)
	var saved_run: Variant = ns.get("run", null)
	if saved_run is Dictionary:
		_army = clampi(int(saved_run.get("army", 1)), 1, CrewRules.MAX_ARMY)
		_time = maxf(float(saved_run.get("time", 0.0)), 0.0)
		_milestone = CrewRules.milestone(_army)
	_update_hud()
	if not _seen():
		_hint = 4.6
		_mark_seen()
	Voice.line("boocrew")

func _seen() -> bool:
	var seen: Variant = Saves.get_value("seen", [])
	return seen is Array and (seen as Array).has("boocrew")

func _mark_seen() -> void:
	var seen: Array = []
	var stored: Variant = Saves.get_value("seen", [])
	if stored is Array:
		seen = stored
	if not seen.has("boocrew"):
		seen.append("boocrew")
		Saves.set_value("seen", seen)

func _build() -> void:
	var top := HBoxContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	var pad := int(16 * Settings.ui_scale())
	top.offset_left = pad
	top.offset_right = -pad
	top.offset_top = pad
	top.add_theme_constant_override("separation", int(12 * Settings.ui_scale()))
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)

	var back := RoundButton.new()
	back.glyph = "back"
	back.accent = Palette.PAPER
	back.glyph_color = Palette.INK
	back.pressed.connect(Router.home)
	top.add_child(back)
	top.add_child(Kit.spacer())

	var crew := Kit.panel(Palette.SOFT, 26)
	var crew_row := HBoxContainer.new()
	crew_row.add_theme_constant_override("separation", 6)
	var crew_icon := GlyphIcon.new()
	crew_icon.glyph = "ghost"
	crew_icon.color = Palette.VIOLET_DEEP
	crew_icon.custom_minimum_size = Vector2(34, 34) * Settings.ui_scale()
	crew_row.add_child(crew_icon)
	_crew_label = Kit.label("1", int(24 * Settings.ui_scale()), Palette.INK)
	crew_row.add_child(_crew_label)
	crew.add_child(crew_row)
	top.add_child(crew)

	var coins := Kit.panel(Palette.PAPER, 26)
	var coins_row := HBoxContainer.new()
	coins_row.add_theme_constant_override("separation", 6)
	var coin_icon := GlyphIcon.new()
	coin_icon.glyph = "coin"
	coin_icon.color = Palette.VIOLET_DEEP
	coin_icon.custom_minimum_size = Vector2(32, 32) * Settings.ui_scale()
	coins_row.add_child(coin_icon)
	_coin_label = Kit.label("0", int(24 * Settings.ui_scale()), Palette.INK)
	coins_row.add_child(_coin_label)
	coins.add_child(coins_row)
	top.add_child(coins)

	_player = Monster.new()
	_player.skin = Catalog.skin_color()
	_player.hat = Catalog.worn_id("hat")
	var side := PLAYER_SCALE * Settings.ui_scale()
	_player.custom_minimum_size = Vector2(side, side)
	_player.size = Vector2(side, side)
	_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_player)

func _update_hud() -> void:
	if _crew_label != null:
		_crew_label.text = str(_army)
	if _coin_label != null:
		_coin_label.text = str(_coins)

func _lane_x(index: float) -> float:
	var column := size.x / float(CrewRules.LANES)
	return column * (index + 0.5)

func _lane_at(x: float) -> int:
	var column := size.x / float(CrewRules.LANES)
	return CrewRules.clamp_lane(int(x / maxf(column, 1.0)))

func _ground() -> float:
	return size.y - 128.0 * Settings.ui_scale()

func _process(delta: float) -> void:
	_time += delta
	if _hint > 0.0:
		_hint = maxf(0.0, _hint - delta)
	if _hurt > 0.0:
		_hurt = maxf(0.0, _hurt - delta)
	if _jump > 0.0 or _jump_v > 0.0:
		_jump_v -= 2400.0 * delta
		_jump = maxf(0.0, _jump + _jump_v * delta)
		if _jump <= 0.0:
			_jump = 0.0
			_jump_v = 0.0
	var speed := CrewRules.march_speed(_time)
	_scroll += speed * delta
	_lane_visual = move_toward(_lane_visual, float(_lane), delta * 9.0)

	_spawn -= delta
	if _spawn <= 0.0:
		_spawn = CrewRules.spawn_interval(_time)
		_spawn_enemy()

	_shoot -= delta
	if _shoot <= 0.0:
		if _enemy_in(_lane) >= 0:
			_fire(_lane)
			_shoot = CrewRules.shot_interval(_army)
		else:
			_shoot = 0.12

	for i in range(_enemies.size() - 1, -1, -1):
		var enemy: Dictionary = _enemies[i]
		enemy["y"] = float(enemy["y"]) + speed * delta * float(enemy.get("pace", 1.0))
		enemy["wobble"] = float(enemy.get("wobble", 0.0)) + delta * 4.0
		var at_y := float(enemy["y"])
		if at_y > size.y + 120.0:
			_enemies.remove_at(i)
			continue
		if int(enemy["lane"]) != _lane or at_y < _ground() - 28.0:
			continue
		_rescue(i)

	for i in range(_shots.size() - 1, -1, -1):
		var shot: Dictionary = _shots[i]
		shot["y"] = float(shot["y"]) - 980.0 * Settings.ui_scale() * delta
		var shot_y := float(shot["y"])
		if shot_y < -80.0:
			_shots.remove_at(i)
			continue
		var shot_lane := int(shot["lane"])
		var hit_index := -1
		for j in range(_enemies.size() - 1, -1, -1):
			var enemy: Dictionary = _enemies[j]
			if int(enemy["lane"]) != shot_lane:
				continue
			var center := Vector2(_lane_x(shot_lane), float(enemy["y"]))
			if not CrewRules.hit(center, Vector2(_lane_x(shot_lane), shot_y), 46.0 * Settings.ui_scale()):
				continue
			hit_index = j
		if hit_index >= 0:
			_hit_enemy(hit_index)
			_shots.remove_at(i)

	for i in range(_effects.size() - 1, -1, -1):
		var effect: Dictionary = _effects[i]
		effect["age"] = float(effect["age"]) + delta
		if float(effect["age"]) > 0.45:
			_effects.remove_at(i)

	if _player != null:
		var side := _player.size
		var bob := 0.0
		if not Settings.reduced_motion():
			bob = sin(_time * 7.0) * 3.0
		_player.position = Vector2(_lane_x(_lane_visual) - side.x * 0.5, _ground() - side.y * 0.5 - _jump + bob)
		_player.rotation = _hurt * 0.5 if _hurt > 0.0 else 0.0
	queue_redraw()

func _enemy_in(lane: int) -> int:
	for i in range(_enemies.size() - 1, -1, -1):
		if int(_enemies[i]["lane"]) == lane and String(_enemies[i]["kind"]) != "coin":
			return i
	return -1

func _spawn_enemy() -> void:
	var lane := randi() % CrewRules.LANES
	var roll := randf()
	var kind := "grump"
	if roll > 0.93:
		kind = "coin"
	elif roll > 0.86 and _time > 16.0:
		kind = "gate"
	elif roll > 0.74:
		kind = "sock"
	elif roll > 0.58 and _time > 20.0:
		kind = "big"
	var pace := 1.0
	if kind == "big":
		pace = 0.72
	elif kind == "gate":
		pace = 0.8
	elif kind == "sock":
		pace = 0.82
	elif kind == "coin":
		pace = 1.16
	var hp := CrewRules.hit_points(kind)
	_enemies.append({
		"kind": kind,
		"lane": lane,
		"y": -100.0 * Settings.ui_scale(),
		"pace": pace,
		"hp": hp,
		"wobble": randf() * TAU,
	})
	if kind == "coin" and randf() < 0.55:
		for i in 3:
			_enemies.append({
				"kind": "coin",
				"lane": lane,
				"y": -100.0 * Settings.ui_scale() - float(i + 1) * 78.0 * Settings.ui_scale(),
				"pace": pace,
				"hp": 1,
				"wobble": randf() * TAU,
			})

func _fire(lane: int) -> void:
	var count := CrewRules.bullets(_army)
	var offsets: Array = [0]
	if count == 2:
		offsets = [0, 1] if lane < CrewRules.LANES - 1 else [-1, 0]
	elif count >= 3:
		offsets = [-1, 0, 1]
	var seen := {}
	for offset: int in offsets:
		var lane_int := CrewRules.clamp_lane(lane + offset)
		if seen.has(lane_int):
			continue
		seen[lane_int] = true
		_shots.append({
			"lane": lane_int,
			"y": _ground() - 66.0 * Settings.ui_scale(),
		})
	if _hint > 0.0:
		_hint = 0.0
	Audio.play_sfx("pop", 1.25)

func _hit_enemy(index: int) -> void:
	if index < 0 or index >= _enemies.size():
		return
	var enemy: Dictionary = _enemies[index]
	enemy["hp"] = int(enemy.get("hp", 1)) - 1
	var at := Vector2(_lane_x(float(enemy["lane"])), float(enemy["y"]))
	if int(enemy["hp"]) > 0:
		_effect(at, Palette.candy(2))
		Audio.play_sfx("boop", 0.8)
		return
	_pop_enemy(index)

func _pop_enemy(index: int) -> void:
	if index < 0 or index >= _enemies.size():
		return
	var enemy: Dictionary = _enemies[index]
	var kind := String(enemy["kind"])
	var at := Vector2(_lane_x(float(enemy["lane"])), float(enemy["y"]))
	_enemies.remove_at(index)
	if kind == "coin":
		_collect_coin(at)
		return
	if kind == "gate":
		_coins += 2
		Wallet.add(2, "boocrew:gate")
		Audio.play_sfx("coin", 0.9)
		_effect(at, Palette.candy(3))
		_update_hud()
		return
	_army = CrewRules.army_after_pop(_army, kind)
	_effect(at, Palette.candy(1))
	Audio.play_sfx("boop", 0.9 if kind == "sock" else 1.2)
	Audio.play_sfx("pop", 0.9)
	_update_hud()
	_maybe_milestone()
	_save_best()
	if kind == "sock":
		Toast.pop(self, "+2 sock boos", Palette.candy(2))

func _rescue(index: int) -> void:
	if index < 0 or index >= _enemies.size():
		return
	var enemy: Dictionary = _enemies[index]
	var kind := String(enemy["kind"])
	var at := Vector2(_lane_x(float(enemy["lane"])), float(enemy["y"]))
	var hopped := _jump > 24.0 * Settings.ui_scale()
	_enemies.remove_at(index)
	if kind == "coin":
		_collect_coin(at)
		return
	if kind == "gate":
		# A gate is not a monster: it breaks into coins, but a hop steps
		# right over it, which gives the swipe-up a real job.
		_effect(at, Palette.candy(3))
		if hopped:
			Audio.play_sfx("success", 1.2)
			Toast.pop(self, "nice hop!", Palette.candy(2))
		else:
			_coins += 2
			Wallet.add(2, "boocrew:gate")
			_hurt = 0.4
			Audio.play_sfx("pop", 0.8)
			Audio.play_sfx("coin", 1.1)
			Toast.pop(self, "sock avalanche! +2", Palette.candy(1))
			_update_hud()
		return
	_army = CrewRules.army_after_rescue(_army, kind)
	_hurt = 0.55
	_effect(at, Palette.candy(0))
	Audio.play_sfx("success", 1.1)
	Toast.pop(self, "tickled! +%d" % CrewRules.pop_gain(kind), Palette.candy(0))
	_update_hud()
	_maybe_milestone()
	_save_best()

func _collect_coin(at: Vector2) -> void:
	_coins += 1
	Wallet.add(1, "boocrew:coin")
	Audio.play_sfx("coin", randf_range(0.95, 1.3))
	_effect(at, Palette.candy(1))
	_update_hud()

func _effect(at: Vector2, color: Color) -> void:
	_effects.append({"at": at, "color": color, "age": 0.0})

func _maybe_milestone() -> void:
	var step := CrewRules.milestone(_army)
	if step <= _milestone:
		return
	_milestone = step
	var line := CrewRules.milestone_line(step)
	if line.is_empty():
		return
	Toast.pop(self, line, Palette.candy(1))
	Audio.play_sfx("chime", 1.0)
	Voice.say(line)

func _save_best() -> void:
	_best = maxi(_best, _army)
	var ns := Saves.ns("boocrew")
	if _best > int(ns.get("best", 1)):
		ns["best"] = _best
	# Keep the current parade across a pause, a back and even a killed app.
	ns["run"] = {"army": _army, "time": _time}
	Saves.mark_dirty()

## A pause or a back keeps the current parade, so a child never loses the
## crew they just built. The run resumes where it was left.
func save_before_leave() -> void:
	_save_best()
	Saves.save_now()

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
	var threshold := CrewRules.DRAG * Settings.ui_scale()
	if absf(offset.x) < threshold and absf(offset.y) < threshold:
		return
	_dragged = true
	_handled = true
	if absf(offset.x) > absf(offset.y):
		_move_lane(1 if offset.x > 0.0 else -1)
	elif offset.y < 0.0:
		_jump_now()

func _release(at: Vector2) -> void:
	if _dragged:
		return
	var lane := _lane_at(at.x)
	_lane = lane
	_fire(lane)
	Audio.play_sfx("whoosh", 1.1)

func _jump_now() -> void:
	if _jump > 0.0 or _jump_v > 0.0:
		return
	_jump = 1.0
	_jump_v = 900.0
	Audio.play_sfx("whoosh", 0.8)
	if _hint > 0.0:
		_hint = 0.0

func _move_lane(direction: int) -> void:
	var next := CrewRules.clamp_lane(_lane + direction)
	if next == _lane:
		Audio.play_sfx("tap")
		return
	_lane = next
	Audio.play_sfx("whoosh", 1.15)

# --- drawing ----------------------------------------------------------------

func _draw() -> void:
	_draw_backdrop()
	_draw_corridor()
	_draw_title()
	for enemy: Dictionary in _enemies:
		_draw_enemy(enemy)
	for shot: Dictionary in _shots:
		_draw_shot(shot)
	_draw_parade()
	for effect: Dictionary in _effects:
		_draw_effect(effect)
	if _hint > 0.0:
		_draw_hint()

func _draw_backdrop() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#251b38"))
	var bands := 7
	for i in bands:
		var t := float(i) / float(bands)
		draw_rect(Rect2(0.0, size.y * t, size.x, size.y / float(bands) + 1.0), Color("#251b38").lerp(Color("#4e2f6d"), t * 0.85))
	for i in 18:
		var x := fmod(float(i) * 137.0 + _scroll * 0.06, size.x)
		var y := fmod(float(i) * 83.0, size.y * 0.55)
		Glyphs.star(self, Vector2(x, y), 5.0 * Settings.ui_scale(), Color(1.0, 0.93, 1.0, 0.35), 4)
	draw_circle(Vector2(size.x * 0.82, size.y * 0.08), size.x * 0.075, Color("#fff0bb"))

func _draw_corridor() -> void:
	var ground := _ground()
	for lane in CrewRules.LANES:
		var left := size.x * float(lane) / float(CrewRules.LANES)
		var right := size.x * float(lane + 1) / float(CrewRules.LANES)
		if lane == _lane:
			draw_rect(Rect2(left, 0.0, right - left, size.y), Color(0.78, 0.63, 1.0, 0.10))
		if lane > 0:
			var edge := size.x * float(lane) / float(CrewRules.LANES)
			for i in 9:
				var y := fmod(_scroll * 0.7 + float(i) * 90.0, size.y)
				draw_line(Vector2(edge, y), Vector2(edge, y + 34.0), Color(1, 1, 1, 0.18), 3.0)
	draw_rect(Rect2(0.0, ground + 22.0, size.x, size.y - ground), Color("#160f24"))
	draw_line(Vector2(0.0, ground + 22.0), Vector2(size.x, ground + 22.0), Color(1, 1, 1, 0.25), 3.0)

func _draw_title() -> void:
	var font := get_theme_default_font()
	if font == null:
		return
	var unit := Settings.ui_scale()
	draw_string(font, Vector2(0.0, 132.0 * unit), "BOO CREW", HORIZONTAL_ALIGNMENT_CENTER, size.x, int(34 * unit), Color("#fff4de"))
	draw_string(font, Vector2(0.0, 160.0 * unit), "tap a lane to boo • swipe to slide", HORIZONTAL_ALIGNMENT_CENTER, size.x, int(16 * unit), Color(1.0, 0.92, 0.98, 0.72))
	draw_string(font, Vector2(0.0, 184.0 * unit), "best %d boos" % _best, HORIZONTAL_ALIGNMENT_CENTER, size.x, int(15 * unit), Color("#ffd166"))

func _draw_enemy(enemy: Dictionary) -> void:
	var lane := float(enemy["lane"])
	var wobble := sin(float(enemy.get("wobble", 0.0))) * 7.0 * Settings.ui_scale()
	var center := Vector2(_lane_x(lane) + wobble, float(enemy["y"]))
	var kind := String(enemy["kind"])
	var unit := Settings.ui_scale()
	var radius := 42.0 * unit
	if kind == "gate":
		_draw_gate(center, radius, unit)
		return
	if kind == "big":
		_draw_big(center, radius * 1.25, unit)
		return
	draw_circle(center + Vector2(0, 8), radius * 0.9, Color(0, 0, 0, 0.16))
	match kind:
		"coin":
			Glyphs.draw(self, "coin", center, 54.0 * unit, Palette.candy(1))
		"sock":
			var rect := Rect2(center - Vector2(34, 44) * unit, Vector2(68, 88) * unit)
			draw_style_box(Kit.box(Palette.candy(2), 26), rect)
			for i in 3:
				draw_line(rect.position + Vector2(10, 20 + i * 20) * unit, rect.position + Vector2(58, 20 + i * 20) * unit, Color(1, 1, 1, 0.55), 5.0 * unit)
			Glyphs.draw(self, "ghost", center + Vector2(0, -2), 38.0 * unit, Color.WHITE)
		_:
			draw_circle(center, radius, Palette.candy(6))
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(-radius * 0.72, -radius * 0.66),
				center + Vector2(-radius * 0.95, -radius * 1.12),
				center + Vector2(-radius * 0.26, -radius * 0.84),
			]), Palette.candy(6))
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(radius * 0.72, -radius * 0.66),
				center + Vector2(radius * 0.95, -radius * 1.12),
				center + Vector2(radius * 0.26, -radius * 0.84),
			]), Palette.candy(6))
			for side in [-1.0, 1.0]:
				var eye := center + Vector2(radius * 0.3 * float(side), -radius * 0.12)
				draw_circle(eye, radius * 0.2, Color.WHITE)
				draw_circle(eye + Vector2(0, radius * 0.03), radius * 0.1, Palette.INK)
			draw_line(center + Vector2(-radius * 0.34, radius * 0.34), center + Vector2(radius * 0.34, radius * 0.24), Palette.INK, 5.0 * unit)

func _draw_gate(center: Vector2, radius: float, unit: float) -> void:
	var rect := Rect2(center - Vector2(radius * 1.1, radius * 1.5), Vector2(radius * 2.2, radius * 1.45))
	Kit.shadow(self, Rect2(rect.position + Vector2(0, 7), rect.size), 18)
	draw_style_box(Kit.box(Palette.candy(3), 18), rect)
	for i in 3:
		draw_line(rect.position + Vector2(10, 16 + i * 22) * unit, rect.position + Vector2(rect.size.x - 10, 16 + i * 22) * unit, Color(1, 1, 1, 0.4), 5.0 * unit)
	Glyphs.star(self, rect.get_center(), radius * 0.45, Color.WHITE, 5)

func _draw_big(center: Vector2, radius: float, unit: float) -> void:
	draw_circle(center + Vector2(0, 10), radius * 0.9, Color(0, 0, 0, 0.18))
	draw_circle(center, radius, Palette.candy(7))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-radius * 0.78, -radius * 0.62),
		center + Vector2(-radius * 1.0, -radius * 1.2),
		center + Vector2(-radius * 0.3, -radius * 0.88),
	]), Palette.candy(7))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(radius * 0.78, -radius * 0.62),
		center + Vector2(radius * 1.0, -radius * 1.2),
		center + Vector2(radius * 0.3, -radius * 0.88),
	]), Palette.candy(7))
	for side in [-1.0, 1.0]:
		var eye := center + Vector2(radius * 0.3 * float(side), -radius * 0.12)
		draw_circle(eye, radius * 0.22, Color.WHITE)
		draw_circle(eye + Vector2(0, radius * 0.04), radius * 0.11, Palette.INK)
	draw_line(center + Vector2(-radius * 0.34, radius * 0.34), center + Vector2(radius * 0.34, radius * 0.24), Palette.INK, 6.0 * unit)
	# A wonky crown, so the big grump is clearly the one that takes two boos.
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-radius * 0.5, -radius * 1.02),
		center + Vector2(-radius * 0.5, -radius * 1.25),
		center + Vector2(-radius * 0.28, -radius * 1.08),
		center + Vector2(0, -radius * 1.35),
		center + Vector2(radius * 0.28, -radius * 1.08),
		center + Vector2(radius * 0.5, -radius * 1.25),
		center + Vector2(radius * 0.5, -radius * 1.02),
	]), Palette.candy(1))

func _draw_shot(shot: Dictionary) -> void:
	var at := Vector2(_lane_x(float(shot["lane"])), float(shot["y"]))
	var unit := Settings.ui_scale()
	draw_line(at + Vector2(0, 22 * unit), at + Vector2(0, 46 * unit), Color(1.0, 0.95, 0.65, 0.45), 6.0 * unit)
	Glyphs.star(self, at, 20.0 * unit, Palette.candy(1), 5)
	Glyphs.star(self, at, 9.0 * unit, Color.WHITE, 4)

func _draw_parade() -> void:
	var unit := Settings.ui_scale()
	var visible_crew := mini(_army - 1, 8)
	for i in visible_crew:
		var offset := Vector2(sin(_time * 4.0 + float(i)) * 10.0 * unit, -float(i + 1) * 44.0 * unit)
		var at := Vector2(_lane_x(_lane_visual), _ground()) + offset
		var radius := maxf(10.0, 25.0 - float(i) * 1.4) * unit
		Glyphs.ghost(self, at, radius, Palette.candy(i + 1))
		if i == visible_crew - 1:
			Glyphs.ghost(self, at, radius * 0.55, Color(1, 1, 1, 0.35))

func _draw_effect(effect: Dictionary) -> void:
	var progress := clampf(float(effect["age"]) / 0.45, 0.0, 1.0)
	var at := Vector2(effect["at"])
	var color: Color = effect["color"]
	color.a = 1.0 - progress
	Glyphs.star(self, at, (26.0 + 26.0 * progress) * Settings.ui_scale(), color, 5)

func _draw_hint() -> void:
	var unit := Settings.ui_scale()
	var alpha := clampf(_hint, 0.0, 1.0)
	var center := Vector2(size.x * 0.5, size.y * 0.56)
	var radius := 84.0 * unit
	draw_circle(center, radius, Color(1, 1, 1, 0.10 * alpha))
	draw_arc(center, radius, 0.0, TAU, 40, Color(1, 1, 1, 0.7 * alpha), 4.0 * unit)
	Glyphs.ghost(self, center, radius * 0.5, Color(1.0, 1.0, 1.0, 0.9 * alpha))
	var font := get_theme_default_font()
	if font != null:
		draw_string(font, Vector2(0.0, center.y + radius + 42.0 * unit), "TAP A LANE TO BOO", HORIZONTAL_ALIGNMENT_CENTER, size.x, int(22 * unit), Color(1, 1, 1, 0.9 * alpha))
		draw_string(font, Vector2(0.0, center.y + radius + 70.0 * unit), "SWIPE TO SLIDE • UP TO HOP", HORIZONTAL_ALIGNMENT_CENTER, size.x, int(16 * unit), Color(1, 1, 1, 0.6 * alpha))
	for side in [-1.0, 1.0]:
		var start := center + Vector2(radius * 1.6 * float(side), 0)
		var direction := 1.0 if side < 0.0 else -1.0
		draw_line(start, start + Vector2(34.0 * unit * direction, 0), Color(1, 1, 1, 0.6 * alpha), 5.0 * unit)
		draw_polyline(PackedVector2Array([
			start + Vector2(34.0 * unit * direction, 0),
			start + Vector2(18.0 * unit * direction, -12.0 * unit),
			start + Vector2(18.0 * unit * direction, 12.0 * unit),
			start + Vector2(34.0 * unit * direction, 0),
		]), Color(1, 1, 1, 0.6 * alpha), 4.0 * unit)
