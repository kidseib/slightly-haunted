class_name ColoringPages
## Eight original line-art pages, each made of closed regions with stable ids.
## The ids are what a save remembers, so a saved drawing can be reopened and
## keep being coloured.

const COUNT := 8

static func names() -> Array:
	return [
		"Marshmallow",
		"Sir Sandwich",
		"Tall Hat",
		"Sleepy Cloud",
		"Rocket",
		"Cupcake",
		"Little House",
		"Snail",
	]

static func regions(index: int) -> Array:
	match posmod(index, COUNT):
		0:
			return _page_ghost()
		1:
			return _page_sandwich()
		2:
			return _page_hat()
		3:
			return _page_cloud()
		4:
			return _page_rocket()
		5:
			return _page_cupcake()
		6:
			return _page_house()
		_:
			return _page_snail()

static func _region(id: int, points: PackedVector2Array) -> Dictionary:
	return {"id": str(id), "points": points}

static func _page_ghost() -> Array:
	return [
		_region(0, Shapes.blob(50, 54, 33, 6, 0.035)),
		_region(1, Shapes.blob(15, 56, 9, 5, 0.12)),
		_region(2, Shapes.blob(85, 56, 9, 5, 0.12)),
		_region(3, Shapes.ellipse(28, 60, 6, 4)),
		_region(4, Shapes.ellipse(72, 60, 6, 4)),
		_region(5, Shapes.ellipse(38, 47, 6, 7)),
		_region(6, Shapes.ellipse(62, 47, 6, 7)),
		_region(7, Shapes.arc_band(50, 62, 5, 3, 0.35, 2.79)),
		_region(8, Shapes.star(82, 16, 8, 3.5)),
		_region(9, Shapes.star(16, 22, 6, 2.6)),
		_region(10, Shapes.star(66, 8, 5, 2.2)),
	]

static func _page_sandwich() -> Array:
	return [
		_region(0, Shapes.rounded_rect(26, 56, 48, 16, 7)),
		_region(1, Shapes.blob(50, 56, 22, 8, 0.14)),
		_region(2, Shapes.triangle(Vector2(34, 42), Vector2(66, 42), Vector2(50, 56))),
		_region(3, Shapes.ellipse(42, 50, 4, 4)),
		_region(4, Shapes.ellipse(58, 50, 4, 4)),
		_region(5, Shapes.rounded_rect(24, 24, 52, 18, 9)),
		_region(6, Shapes.ellipse(41, 34, 4, 5)),
		_region(7, Shapes.ellipse(59, 34, 4, 5)),
		_region(8, Shapes.arc_band(50, 36, 4, 2, 0.35, 2.79)),
		_region(9, Shapes.ellipse(50, 16, 7, 4)),
	]

static func _page_hat() -> Array:
	return [
		_region(0, Shapes.blob(50, 58, 30, 7, 0.06)),
		_region(1, Shapes.capsule(Vector2(32, 34), Vector2(68, 34), 9.0)),
		_region(2, Shapes.rounded_rect(38, 12, 24, 24, 8)),
		_region(3, Shapes.ellipse(42, 55, 5, 6)),
		_region(4, Shapes.ellipse(58, 55, 5, 6)),
		_region(5, Shapes.arc_band(50, 68, 6, 3, 0.35, 2.79)),
		_region(6, Shapes.ellipse(36, 90, 8, 5)),
		_region(7, Shapes.ellipse(64, 90, 8, 5)),
	]

static func _page_cloud() -> Array:
	return [
		_region(0, Shapes.rounded_rect(24, 54, 50, 24, 11)),
		_region(1, Shapes.ellipse(36, 58, 15, 12)),
		_region(2, Shapes.ellipse(58, 55, 18, 14)),
		_region(3, Shapes.ellipse(48, 44, 14, 12)),
		_region(4, Shapes.ellipse(76, 22, 12, 12)),
		_region(5, Shapes.ellipse(72, 20, 3, 3)),
		_region(6, Shapes.ellipse(80, 25, 2.6, 2.6)),
		_region(7, Shapes.ellipse(74, 28, 2, 2)),
		_region(8, Shapes.star(16, 18, 7, 3)),
		_region(9, Shapes.star(32, 8, 5, 2.2)),
		_region(10, Shapes.star(52, 14, 4, 1.8)),
		_region(11, Shapes.arc_band(37, 62, 4, 2, 0.3, 2.84)),
		_region(12, Shapes.arc_band(55, 62, 4, 2, 0.3, 2.84)),
	]

static func _page_rocket() -> Array:
	return [
		_region(0, Shapes.capsule(Vector2(50, 34), Vector2(50, 68), 24.0)),
		_region(1, Shapes.triangle(Vector2(50, 8), Vector2(39, 26), Vector2(61, 26))),
		_region(2, Shapes.ellipse(50, 42, 8, 8)),
		_region(3, Shapes.triangle(Vector2(39, 56), Vector2(22, 78), Vector2(39, 72))),
		_region(4, Shapes.triangle(Vector2(61, 56), Vector2(78, 78), Vector2(61, 72))),
		_region(5, Shapes.blob(50, 80, 9, 5, 0.2)),
		_region(6, Shapes.blob(50, 91, 6, 5, 0.2)),
		_region(7, Shapes.star(18, 20, 6, 2.6)),
		_region(8, Shapes.star(82, 34, 5, 2.2)),
		_region(9, Shapes.star(74, 12, 4, 1.8)),
	]

static func _page_cupcake() -> Array:
	return [
		_region(0, Shapes.rounded_rect(33, 56, 34, 28, 6)),
		_region(1, Shapes.blob(50, 48, 19, 6, 0.12)),
		_region(2, Shapes.ellipse(50, 30, 5, 5)),
		_region(3, Shapes.ellipse(44, 60, 3, 4)),
		_region(4, Shapes.ellipse(56, 60, 3, 4)),
		_region(5, Shapes.arc_band(50, 64, 3.5, 2, 0.35, 2.79)),
		_region(6, Shapes.capsule(Vector2(40, 46), Vector2(44, 42), 2.8)),
		_region(7, Shapes.capsule(Vector2(56, 44), Vector2(60, 40), 2.8)),
		_region(8, Shapes.capsule(Vector2(46, 38), Vector2(52, 36), 2.8)),
		_region(9, Shapes.star(18, 16, 6, 2.6)),
	]

static func _page_house() -> Array:
	return [
		_region(0, Shapes.rounded_rect(30, 46, 40, 36, 3)),
		_region(1, Shapes.triangle(Vector2(24, 48), Vector2(76, 48), Vector2(50, 20))),
		_region(2, Shapes.rounded_rect(45, 62, 12, 20, 3)),
		_region(3, Shapes.rounded_rect(34, 52, 11, 10, 2)),
		_region(4, Shapes.rounded_rect(62, 26, 8, 15, 2)),
		_region(5, Shapes.blob(66, 18, 5, 5, 0.2)),
		_region(6, Shapes.blob(73, 10, 4, 5, 0.2)),
		_region(7, Shapes.blob(22, 82, 8, 6, 0.12)),
		_region(8, Shapes.blob(79, 84, 7, 6, 0.12)),
		_region(9, Shapes.ellipse(14, 13, 7, 7)),
	]

static func _page_snail() -> Array:
	return [
		_region(0, Shapes.capsule(Vector2(20, 68), Vector2(64, 74), 14.0)),
		_region(1, Shapes.blob(22, 62, 10, 5, 0.06)),
		_region(2, Shapes.blob(58, 54, 18, 5, 0.05)),
		_region(3, Shapes.ellipse(58, 54, 9, 9)),
		_region(4, Shapes.ellipse(58, 54, 4, 4)),
		_region(5, Shapes.capsule(Vector2(18, 54), Vector2(12, 38), 2.6)),
		_region(6, Shapes.capsule(Vector2(26, 54), Vector2(32, 38), 2.6)),
		_region(7, Shapes.ellipse(11, 36, 3, 3)),
		_region(8, Shapes.ellipse(33, 36, 3, 3)),
		_region(9, Shapes.ellipse(20, 64, 3, 4)),
		_region(10, Shapes.triangle(Vector2(10, 92), Vector2(14, 78), Vector2(18, 92))),
		_region(11, Shapes.triangle(Vector2(24, 94), Vector2(29, 80), Vector2(34, 94))),
		_region(12, Shapes.triangle(Vector2(78, 92), Vector2(83, 78), Vector2(88, 92))),
	]
