class_name Glyphs
## Every icon is drawn, not imported. Icons-only UI means no child ever has to
## read to find a button.

static func draw(canvas: CanvasItem, kind: String, center: Vector2, size: float, color: Color) -> void:
	var h := size * 0.5
	var w := maxf(2.0, size * 0.12)
	match kind:
		"back":
			canvas.draw_polyline(PackedVector2Array([
				center + Vector2(h * 0.25, -h * 0.7),
				center + Vector2(-h * 0.35, 0),
				center + Vector2(h * 0.25, h * 0.7),
			]), color, w, true)
		"forward":
			canvas.draw_polyline(PackedVector2Array([
				center + Vector2(-h * 0.25, -h * 0.7),
				center + Vector2(h * 0.35, 0),
				center + Vector2(-h * 0.25, h * 0.7),
			]), color, w, true)
		"coin":
			canvas.draw_circle(center, h * 0.75, color)
			canvas.draw_circle(center, h * 0.5, Palette.INK)
			star(canvas, center, h * 0.45, color, 5)
		"star":
			star(canvas, center, h * 0.85, color, 5)
		"sparkle":
			star(canvas, center, h * 0.85, color, 4)
		"gallery":
			var rect := Rect2(center - Vector2(h * 0.85, h * 0.7), Vector2(size * 0.85, size * 0.7))
			canvas.draw_rect(rect, color, false, w)
			canvas.draw_circle(center + Vector2(h * 0.3, -h * 0.2), h * 0.22, color)
			canvas.draw_colored_polygon(PackedVector2Array([
				rect.position + Vector2(0, rect.size.y),
				rect.position + Vector2(rect.size.x * 0.45, rect.size.y * 0.4),
				rect.position + Vector2(rect.size.x, rect.size.y),
			]), color)
		"gear":
			canvas.draw_circle(center, h * 0.45, color)
			canvas.draw_circle(center, h * 0.2, Palette.CARD)
			for i in 8:
				var a := TAU * float(i) / 8.0
				var p := center + Vector2(cos(a), sin(a)) * h * 0.75
				canvas.draw_line(center + Vector2(cos(a), sin(a)) * h * 0.45, p, color, w * 1.4)
		"shop":
			canvas.draw_rect(Rect2(center - Vector2(h * 0.8, h * 0.5), Vector2(size * 0.8, size * 0.5)), color)
			canvas.draw_circle(center + Vector2(-h * 0.35, h * 0.5), h * 0.35, Palette.CARD)
			canvas.draw_circle(center + Vector2(h * 0.35, h * 0.5), h * 0.35, Palette.CARD)
			canvas.draw_line(center + Vector2(-h * 0.8, -h * 0.5), center + Vector2(0, -h * 0.75), color, w)
		"brush":
			canvas.draw_line(center + Vector2(-h * 0.7, h * 0.7), center + Vector2(h * 0.45, -h * 0.45), color, w * 1.6)
			canvas.draw_circle(center + Vector2(-h * 0.75, h * 0.75), h * 0.25, color)
		"bucket":
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(-h * 0.6, -h * 0.5),
				center + Vector2(h * 0.6, -h * 0.5),
				center + Vector2(h * 0.45, h * 0.7),
				center + Vector2(-h * 0.45, h * 0.7),
			]), color)
		"undo":
			canvas.draw_arc(center, h * 0.6, PI * 0.2, PI * 1.9, 24, color, w, true)
			canvas.draw_polyline(PackedVector2Array([
				center + Vector2(-h * 0.55, h * 0.15),
				center + Vector2(-h * 0.1, h * 0.55),
				center + Vector2(-h * 0.6, h * 0.75),
			]), color, w, true)
		"save":
			canvas.draw_rect(Rect2(center - Vector2(h * 0.65, h * 0.65), Vector2(size * 0.65, size * 0.65)), color, false, w)
			canvas.draw_rect(Rect2(center - Vector2(h * 0.3, h * 0.65), Vector2(h * 0.6, h * 0.45)), color)
		"music":
			canvas.draw_circle(center + Vector2(-h * 0.35, h * 0.45), h * 0.3, color)
			canvas.draw_line(center + Vector2(-h * 0.05, h * 0.45), center + Vector2(-h * 0.05, -h * 0.6), color, w * 1.6)
			canvas.draw_line(center + Vector2(-h * 0.05, -h * 0.6), center + Vector2(h * 0.5, -h * 0.4), color, w * 1.6)
		"tube":
			canvas.draw_rect(Rect2(center - Vector2(h * 0.35, h * 0.7), Vector2(size * 0.35, size * 0.7)), color, false, w)
			canvas.draw_rect(Rect2(center - Vector2(h * 0.35, h * 0.7), Vector2(size * 0.35, size * 0.45)), color)
		"runner":
			canvas.draw_circle(center + Vector2(-h * 0.2, -h * 0.4), h * 0.35, color)
			canvas.draw_line(center + Vector2(-h * 0.1, h * 0.1), center + Vector2(h * 0.2, h * 0.35), color, w * 1.6)
			canvas.draw_line(center + Vector2(-h * 0.1, h * 0.1), center + Vector2(-h * 0.45, h * 0.3), color, w * 1.6)
			canvas.draw_line(center + Vector2(h * 0.2, h * 0.35), center + Vector2(h * 0.55, h * 0.6), color, w * 1.6)
		"blocks":
			canvas.draw_rect(Rect2(center - Vector2(h * 0.7, h * 0.7), Vector2(h * 0.7, h * 0.7)), color)
			canvas.draw_rect(Rect2(center + Vector2(0, -h * 0.7), Vector2(h * 0.7, h * 0.7)), color)
			canvas.draw_rect(Rect2(center + Vector2(-h * 0.7, 0), Vector2(h * 0.7, h * 0.7)), color)
		"paw":
			canvas.draw_circle(center + Vector2(0, h * 0.35), h * 0.42, color)
			canvas.draw_circle(center + Vector2(-h * 0.55, -h * 0.2), h * 0.22, color)
			canvas.draw_circle(center + Vector2(0, -h * 0.45), h * 0.22, color)
			canvas.draw_circle(center + Vector2(h * 0.55, -h * 0.2), h * 0.22, color)
		"gate":
			canvas.draw_rect(Rect2(center - Vector2(h * 0.75, h * 0.65), Vector2(size * 0.75, size * 0.65)), color, false, w)
			canvas.draw_line(center + Vector2(0, -h * 0.65), center + Vector2(0, h * 0.65), color, w)
		"puzzle":
			var r := h * 0.75
			canvas.draw_rect(Rect2(center - Vector2(r, r), Vector2(r, r)), color)
			canvas.draw_circle(center + Vector2(r, 0), r * 0.4, Palette.CARD)
			canvas.draw_circle(center, r * 0.3, Palette.INK)
		"check":
			canvas.draw_polyline(PackedVector2Array([
				center + Vector2(-h * 0.6, 0),
				center + Vector2(-h * 0.1, h * 0.5),
				center + Vector2(h * 0.6, -h * 0.5),
			]), color, w * 1.6, true)
		"close":
			canvas.draw_line(center + Vector2(-h * 0.5, -h * 0.5), center + Vector2(h * 0.5, h * 0.5), color, w * 1.4)
			canvas.draw_line(center + Vector2(h * 0.5, -h * 0.5), center + Vector2(-h * 0.5, h * 0.5), color, w * 1.4)
		"trash":
			canvas.draw_rect(Rect2(center + Vector2(-h * 0.55, -h * 0.4), Vector2(size * 0.55, size * 0.55)), color)
			canvas.draw_line(center + Vector2(-h * 0.75, -h * 0.6), center + Vector2(h * 0.75, -h * 0.6), color, w * 1.4)
		"speaker":
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(-h * 0.7, -h * 0.25),
				center + Vector2(-h * 0.25, -h * 0.25),
				center + Vector2(h * 0.25, -h * 0.7),
				center + Vector2(h * 0.25, h * 0.7),
				center + Vector2(-h * 0.25, h * 0.25),
				center + Vector2(-h * 0.7, h * 0.25),
			]), color)
		"ghost", _:
			ghost(canvas, center, h, color)

static func ghost(canvas: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 13:
		var a := PI + PI * float(i) / 12.0
		points.append(center + Vector2(cos(a), sin(a)) * radius)
	points.append(center + Vector2(radius, radius * 0.5))
	for i in 4:
		var x := radius - 2.0 * radius * float(i) / 4.0 - radius * 0.125
		points.append(center + Vector2(x, radius * 0.5))
		points.append(center + Vector2(x, radius * 0.22))
	canvas.draw_colored_polygon(points, color)
	canvas.draw_circle(center + Vector2(-radius * 0.35, -radius * 0.1), radius * 0.14, Palette.INK)
	canvas.draw_circle(center + Vector2(radius * 0.35, -radius * 0.1), radius * 0.14, Palette.INK)

static func star(canvas: CanvasItem, center: Vector2, radius: float, color: Color, points: int) -> void:
	var poly := PackedVector2Array()
	for i in points * 2:
		var a := -PI * 0.5 + PI * float(i) / float(points)
		var r := radius if i % 2 == 0 else radius * 0.45
		poly.append(center + Vector2(cos(a), sin(a)) * r)
	canvas.draw_colored_polygon(poly, color)
