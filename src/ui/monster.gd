class_name Monster
extends Control
## The one character the whole app shares. Drawn in code: no sprite assets, so
## the APK stays tiny and every monster is original and consistent.
##
## Softly spooky, never scary: blobby body, big eyes, a tiny mouth and a hat.

@export var skin := Color("#f7f1ff")
@export var hat := "hat_none"
@export var skin_id := "skin_ghost"
@export var mood := "happy"
@export var bobbing := true
@export var radius := 60.0

signal tapped

var _time := 0.0
var _blink := 0.0
var _squash := 1.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_rng.seed = int(skin_id.hash())
	_blink = _rng.randf_range(1.0, 4.0)
	if Settings.reduced_motion():
		bobbing = false

func _process(delta: float) -> void:
	_time += delta
	_blink -= delta
	if _blink <= 0.0:
		_blink = _rng.randf_range(2.2, 5.0)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_press()
	elif event is InputEventScreenTouch and event.pressed:
		_press()

func _press() -> void:
	Audio.play_sfx("boop", _rng.randf_range(0.9, 1.2))
	var tween := create_tween()
	tween.tween_property(self, "_squash", 0.82, 0.07)
	tween.tween_property(self, "_squash", 1.0, 0.18).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tapped.emit()

func _draw() -> void:
	var bob := 0.0
	if bobbing and not Settings.reduced_motion():
		bob = sin(_time * 1.8) * 4.0
	var center := size * 0.5 + Vector2(0.0, bob)
	var r := minf(size.x, size.y) * 0.34
	if r <= 0.0:
		return
	var blink := _blink < 0.12
	_draw_body(center, r * _squash, blink)
	_draw_hat(center, r)

func _draw_body(center: Vector2, r: float, blink: bool) -> void:
	var points := PackedVector2Array()
	for i in 15:
		var a := PI + PI * float(i) / 14.0
		points.append(center + Vector2(cos(a), sin(a)) * r)
	var base_y := center.y + r * 0.55
	var lobes := 4
	for i in range(lobes * 2):
		var t := float(i) / float(lobes * 2)
		var x := center.x + r - 2.0 * r * t
		var y := base_y + (r * 0.22 if i % 2 == 0 else r * 0.06)
		points.append(Vector2(x, y))
	draw_colored_polygon(points, skin)
	# A soft inner shine so the body reads as a plush toy rather than a flat shape.
	draw_circle(center + Vector2(-r * 0.32, -r * 0.28), r * 0.22, Color(1, 1, 1, 0.16))
	draw_circle(center + Vector2(-r * 0.52, r * 0.16), r * 0.13, Color(1.0, 0.56, 0.66, 0.35))
	draw_circle(center + Vector2(r * 0.52, r * 0.16), r * 0.13, Color(1.0, 0.56, 0.66, 0.35))
	var eye_r := r * 0.17
	var eye_y := center.y - r * 0.12
	for side in [-1.0, 1.0]:
		var eye := Vector2(center.x + r * 0.3 * float(side), eye_y)
		if blink:
			draw_line(eye + Vector2(-eye_r, 0), eye + Vector2(eye_r, 0), Palette.INK, maxf(2.0, r * 0.06))
		else:
			draw_circle(eye, eye_r, Color.WHITE)
			draw_circle(eye + Vector2(r * 0.03 * float(side), r * 0.02), eye_r * 0.55, Palette.INK)
			draw_circle(eye + Vector2(-eye_r * 0.2, -eye_r * 0.25), eye_r * 0.2, Color.WHITE)
	var mouth_y := center.y + r * 0.28
	match mood:
		"sleepy":
			draw_arc(Vector2(center.x, mouth_y + r * 0.04), r * 0.12, PI * 1.1, PI * 1.9, 12, Palette.INK, maxf(2.0, r * 0.05), true)
		"surprised":
			draw_circle(Vector2(center.x, mouth_y), r * 0.11, Palette.INK)
		_:
			draw_arc(Vector2(center.x, mouth_y - r * 0.06), r * 0.16, PI * 0.15, PI * 0.85, 14, Palette.INK, maxf(2.0, r * 0.055), true)

func _draw_hat(center: Vector2, r: float) -> void:
	var top := center.y - r * 0.92
	match hat:
		"hat_beanie":
			var band := PackedVector2Array()
			for i in 13:
				var a := PI + PI * float(i) / 12.0
				band.append(Vector2(center.x + cos(a) * r * 0.95, center.y + sin(a) * r * 0.95))
			draw_polyline(band, Palette.candy(1), maxf(3.0, r * 0.16), true)
			draw_circle(Vector2(center.x, top), r * 0.2, Palette.candy(1))
		"hat_shades":
			for side in [-1.0, 1.0]:
				var rect := Rect2(
					Vector2(center.x + r * 0.3 * float(side) - r * 0.22, center.y - r * 0.2),
					Vector2(r * 0.44, r * 0.24)
				)
				draw_rect(rect, Palette.INK)
			draw_line(Vector2(center.x - r * 0.28, center.y - r * 0.1), Vector2(center.x + r * 0.28, center.y - r * 0.1), Palette.INK, maxf(2.0, r * 0.06))
		"hat_crown":
			var y := center.y - r * 0.82
			var points := PackedVector2Array([
				Vector2(center.x - r * 0.7, y + r * 0.2),
				Vector2(center.x - r * 0.7, y),
				Vector2(center.x - r * 0.35, y + r * 0.16),
				Vector2(center.x, y - r * 0.08),
				Vector2(center.x + r * 0.35, y + r * 0.16),
				Vector2(center.x + r * 0.7, y),
				Vector2(center.x + r * 0.7, y + r * 0.2),
			])
			draw_colored_polygon(points, Palette.candy(1))
		"hat_antennae":
			for side in [-1.0, 1.0]:
				var end := Vector2(center.x + r * 0.5 * float(side), top - r * 0.2)
				draw_line(Vector2(center.x + r * 0.28 * float(side), center.y - r * 0.8), end, Palette.INK_SOFT, maxf(2.0, r * 0.06))
				draw_circle(end, r * 0.13, Palette.candy(0))
		"hat_cone":
			var apex := Vector2(center.x, top - r * 0.3)
			draw_colored_polygon(PackedVector2Array([
				Vector2(center.x - r * 0.45, center.y - r * 0.72),
				Vector2(center.x + r * 0.45, center.y - r * 0.72),
				apex,
			]), Palette.candy(3))
		_:
			pass
