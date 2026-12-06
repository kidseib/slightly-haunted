class_name Shapes
## Every shape in the app is generated here, in a 0–100 page space. No image
## files, no hand-traced vectors, and every page is original.

static func ellipse(cx: float, cy: float, rx: float, ry: float, segments := 30) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in segments:
		var a := TAU * float(i) / float(segments)
		points.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
	return points

static func blob(cx: float, cy: float, r: float, lobes := 6, wobble := 0.08, phase := 0.0) -> PackedVector2Array:
	var points := PackedVector2Array()
	var steps := 54
	for i in steps:
		var a := TAU * float(i) / float(steps)
		var radius := r * (1.0 + wobble * sin(a * float(lobes) + phase))
		points.append(Vector2(cx + cos(a) * radius, cy + sin(a) * radius))
	return points

static func star(cx: float, cy: float, outer: float, inner: float, points_count := 5) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in points_count * 2:
		var a := -PI * 0.5 + PI * float(i) / float(points_count)
		var radius := outer if i % 2 == 0 else inner
		points.append(Vector2(cx + cos(a) * radius, cy + sin(a) * radius))
	return points

static func rounded_rect(x: float, y: float, w: float, h: float, radius: float) -> PackedVector2Array:
	var r := minf(radius, minf(w, h) * 0.5)
	var points := PackedVector2Array()
	var corners := [
		[Vector2(x + w - r, y + r), -PI * 0.5],
		[Vector2(x + w - r, y + h - r), 0.0],
		[Vector2(x + r, y + h - r), PI * 0.5],
		[Vector2(x + r, y + r), PI],
	]
	for corner: Array in corners:
		var center: Vector2 = corner[0]
		var start: float = corner[1]
		for i in 8:
			var a := start + PI * 0.5 * float(i) / 7.0
			points.append(center + Vector2(cos(a), sin(a)) * r)
	return points

static func capsule(a: Vector2, b: Vector2, thickness: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var dir := (b - a).normalized()
	var base := dir.angle()
	var half := thickness * 0.5
	for i in 9:
		var angle := base + PI * 0.5 + PI * float(i) / 8.0
		points.append(a + Vector2(cos(angle), sin(angle)) * half)
	for i in 9:
		var angle := base - PI * 0.5 + PI * float(i) / 8.0
		points.append(b + Vector2(cos(angle), sin(angle)) * half)
	return points

static func arc_band(cx: float, cy: float, radius: float, thickness: float, from_angle: float, to_angle: float, segments := 20) -> PackedVector2Array:
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var r_out := radius + thickness * 0.5
	var r_in := maxf(0.5, radius - thickness * 0.5)
	for i in segments + 1:
		var t := from_angle + (to_angle - from_angle) * float(i) / float(segments)
		outer.append(Vector2(cx + cos(t) * r_out, cy + sin(t) * r_out))
	for i in range(segments + 1, -1, -1):
		var t := from_angle + (to_angle - from_angle) * float(i) / float(segments)
		inner.append(Vector2(cx + cos(t) * r_in, cy + sin(t) * r_in))
	outer.append_array(inner)
	return outer

static func triangle(a: Vector2, b: Vector2, c: Vector2) -> PackedVector2Array:
	return PackedVector2Array([a, b, c])
