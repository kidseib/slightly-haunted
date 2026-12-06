extends Node
## Headless test suite. Run with:
##   godot --headless --path . res://tests/tests.tscn
## Exits non-zero on any failure so CI can gate on it.
##
## It runs as a scene (not --script) so the autoload services exist.
##
## This is automated verification. It is NOT evidence of behaviour on an Android
## device: touch feel, frame rate and audio latency must be measured on hardware.

var _passed := 0
var _failed := 0
var _failures: Array = []

func _ready() -> void:
	_run.call_deferred()

func _run() -> void:
	await get_tree().process_frame
	await get_tree().process_frame

	_test_saves_defaults()
	_test_saves_migration()
	_test_saves_normalise()
	_test_wallet()
	_test_catalog()
	_test_save_round_trip()
	_test_saves_backups()
	await _test_games()
	_test_coloring_pages()
	_test_coloring_render()
	_test_synth()
	_test_sort_structure()
	_test_sort_puzzles()
	await _test_grownups()
	await _test_hub_layout()

	# Leave the save in a clean default state for whoever runs next.
	Saves.data = Saves.default_data()
	Saves.save_now()

	print("")
	print("TESTS passed=%d failed=%d" % [_passed, _failed])
	for line: String in _failures:
		print("  FAILED %s" % line)
	get_tree().quit(1 if _failed > 0 else 0)

func _check(name: String, condition: bool, detail := "") -> void:
	if condition:
		_passed += 1
	else:
		_failed += 1
		_failures.append("%s %s" % [name, detail])
		push_warning("test failed: %s %s" % [name, detail])

# --- saves -----------------------------------------------------------------

func _test_saves_defaults() -> void:
	var fresh := Saves.default_data()
	_check("saves.version", int(fresh.get("version", 0)) == Saves.SCHEMA_VERSION)
	_check("saves.coins", int(fresh.get("coins", -1)) == 0)
	_check("saves.settings", fresh.get("settings") is Dictionary)
	_check("saves.gallery", fresh.get("gallery") is Array)
	_check("saves.games", fresh.get("games") is Dictionary)
	var settings: Dictionary = fresh.get("settings", {})
	for key: String in ["sound", "music", "voice", "reduced_motion", "big_ui"]:
		_check("saves.setting.%s" % key, settings.has(key))

func _test_saves_migration() -> void:
	var real := Saves.data
	Saves.data = {"version": 0, "coins_total": 42}
	Saves._migrate()
	_check("migration.coins", int(Saves.data.get("coins", -1)) == 42)
	_check("migration.version", int(Saves.data.get("version", 0)) == 1)
	_check("migration.settings", Saves.data.get("settings") is Dictionary)
	_check("migration.gallery", Saves.data.get("gallery") is Array)
	_check("migration.drops_old_key", not Saves.data.has("coins_total"))
	Saves.data = real

func _test_saves_normalise() -> void:
	var real := Saves.data
	Saves.data = {"version": Saves.SCHEMA_VERSION, "coins": "not a number", "gallery": []}
	for i in 70:
		(Saves.data["gallery"] as Array).append({"ref": str(i)})
	Saves._normalise()
	_check("normalise.repairs_coins", Saves.data.get("coins") is int)
	_check("normalise.trims_gallery", (Saves.data["gallery"] as Array).size() == Saves.GALLERY_LIMIT)
	_check("normalise.gallery_game", (Saves.data["gallery"] as Array)[0].has("game"))
	Saves.data = real

func _test_wallet() -> void:
	var real := Saves.data
	Saves.data = Saves.default_data()
	Wallet.add(10, "test")
	_check("wallet.add", Wallet.total() == 10, str(Wallet.total()))
	_check("wallet.spend", Wallet.spend(4, "test"))
	_check("wallet.after_spend", Wallet.total() == 6, str(Wallet.total()))
	_check("wallet.spend_too_much", not Wallet.spend(100, "test"))
	_check("wallet.unchanged", Wallet.total() == 6, str(Wallet.total()))
	_check("wallet.afford", Wallet.can_afford(6) and not Wallet.can_afford(7))
	Wallet.add(-5, "test")
	_check("wallet.ignores_negative", Wallet.total() == 6, str(Wallet.total()))
	Saves.data = real

func _test_catalog() -> void:
	var items: Array = Catalog.items()
	_check("catalog.items", items.size() >= 12, str(items.size()))
	var seen := {}
	for item: Dictionary in items:
		var id := String(item.get("id", ""))
		_check("catalog.id_%s" % id, not id.is_empty())
		_check("catalog.unique_%s" % id, not seen.has(id))
		seen[id] = true
		_check("catalog.cost_%s" % id, int(item.get("cost", -1)) >= 0)
		_check("catalog.kind_%s" % id, ["hat", "skin", "room"].has(String(item.get("kind", ""))))
		_check("catalog.color_%s" % id, Color.from_string(String(item.get("accent", "")), Color.BLACK) != Color.BLACK or String(item.get("accent")) == "#1d1b2a")
	_check("catalog.by_kind", Catalog.by_kind("hat").size() >= 4)
	_check("catalog.equipped", not Catalog.worn("hat").is_empty())

func _test_save_round_trip() -> void:
	var real := Saves.data
	Saves.data = Saves.default_data()
	Saves.data["coins"] = 123
	Saves.data["gallery"] = [{"ref": "x", "game": "coloring", "kind": "doodle", "page": 2}]
	Saves.save_now()
	_check("save.file", FileAccess.file_exists(Saves.PATH))
	var probe := FileAccess.open(Saves.PATH, FileAccess.READ)
	var raw := probe.get_as_text() if probe != null else "<none>"
	if probe != null:
		probe.close()
	_check("save.raw_has_coins", raw.contains("123"), raw.substr(0, 160))
	Saves.data = {}
	Saves.load_game()
	_check("save.coins", int(Saves.data.get("coins", 0)) == 123, str(Saves.data.get("coins")))
	_check("save.gallery", (Saves.data.get("gallery", []) as Array).size() == 1)
	Saves.data = real
	Saves.save_now()

func _test_saves_backups() -> void:
	var real := Saves.data
	Saves.data = Saves.default_data()
	Saves.make_backup()
	var sentinel := "%s/before-restore.json" % Saves.BACKUP_DIR
	var file := FileAccess.open(sentinel, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(Saves.default_data()))
		file.close()
	var found := Saves.backups()
	_check("backups.not_empty", not found.is_empty(), str(found.size()))
	_check("backups.excludes_before_restore", not found.has("before-restore.json"), str(found))
	DirAccess.remove_absolute(sentinel)
	Saves.data = real
	Saves.save_now()

# --- games -----------------------------------------------------------------

func _test_games() -> void:
	var ids: Array = []
	for game: Variant in Games.all():
		ids.append(String(game.get("id")))
	for wanted: String in ["coloring", "beatlab", "watersort", "monsterrun"]:
		_check("games.has_%s" % wanted, ids.has(wanted), str(ids))
	for game: Variant in Games.all():
		var path := String(game.get("scene_path"))
		_check("games.path_%s" % game.get("id"), ResourceLoader.exists(path), path)
		_check("games.title_%s" % game.get("id"), not String(game.get("title")).is_empty())
		var script: Variant = load(path)
		_check("games.loads_%s" % game.get("id"), script != null)
		_check("games.is_control_%s" % game.get("id"), script != null and script.can_instantiate())
	await get_tree().process_frame

# --- coloring ---------------------------------------------------------------

func _test_coloring_pages() -> void:
	_check("coloring.count", ColoringPages.COUNT == 8)
	_check("voice.level_line", String(Voice.LINES.get("level", "")).length() > 0)
	_check("coloring.names", ColoringPages.names().size() == ColoringPages.COUNT)
	for index in ColoringPages.COUNT:
		var regions: Array = ColoringPages.regions(index)
		_check("coloring.page_%d_size" % index, regions.size() >= 6, str(regions.size()))
		var ids := {}
		for region: Dictionary in regions:
			var id := String(region.get("id", ""))
			_check("coloring.page_%d_id" % index, not id.is_empty())
			_check("coloring.page_%d_unique_%s" % [index, id], not ids.has(id))
			ids[id] = true
			var points: PackedVector2Array = region.get("points", PackedVector2Array())
			_check("coloring.page_%d_points_%s" % [index, id], points.size() >= 3, str(points.size()))

func _test_coloring_render() -> void:
	var paper := ColoringPaper.new()
	paper.set_page(0)
	_check("coloring.hit_body", paper.region_at(Vector2(50, 54)) == "0", paper.region_at(Vector2(50, 54)))
	_check("coloring.hit_empty", paper.region_at(Vector2(1, 1)).is_empty())
	paper.colors["0"] = "#ff8fb1"
	_check("coloring.color", ColoringPaper.color_of(paper.colors["0"], Color.BLACK) == Color("#ff8fb1"))
	_check("coloring.points", ColoringPaper.points_of([[1.0, 2.0], [3.0, 4.0]]).size() == 2)
	var rect := ColoringPaper.content_rect(Vector2(1000, 500))
	_check("coloring.square", is_equal_approx(rect.size.x, rect.size.y))
	_check("coloring.inside", rect.has_point(Vector2(500, 250)))
	paper.free()

# --- synth ------------------------------------------------------------------

func _test_synth() -> void:
	_check("synth.tempo", is_equal_approx(Synth.beat_seconds(), 60.0 / 116.0))
	var loop := Synth.loop_seconds()
	_check("synth.loop", loop > 3.5 and loop < 4.5, str(loop))
	for kind: String in ["tap", "pop", "coin", "success", "boop", "plop", "whoosh", "chime"]:
		var stream := Synth.sfx(kind)
		_check("synth.sfx_%s" % kind, stream != null and stream.data.size() > 0, kind)
	var beat := BeatCharacters.find("thump")
	var stem := Synth.stem(beat, false)
	_check("synth.stem", stem != null and stem.data.size() > 0)
	_check("synth.stem_loop", stem.loop_mode == AudioStreamWAV.LOOP_FORWARD)
	var spooky := Synth.stem(beat, true)
	_check("synth.spooky", spooky != null and spooky.data.size() == stem.data.size())
	_check("synth.characters", BeatCharacters.ALL.size() == 12, str(BeatCharacters.ALL.size()))
	for kind: String in ["beat", "effect", "melody", "voice"]:
		_check("synth.kind_%s" % kind, BeatCharacters.by_kind(kind).size() == 3)

# --- water sort -------------------------------------------------------------

func _test_sort_structure() -> void:
	var levels: Array = _levels()
	_check("sort.levels", levels.size() == 20, str(levels.size()))
	for index in levels.size():
		var tubes: Array = levels[index]
		var colors := _expected_colors(index + 1)
		_check("sort.level_%d_tubes" % index, tubes.size() == colors + 2, str(tubes.size()))
		var counts := SortRules.units(tubes)
		for color in range(1, colors + 1):
			_check("sort.level_%d_color_%d" % [index, color], int(counts.get(color, 0)) == 4, str(counts.get(color, 0)))
		for tube: Array in tubes:
			_check("sort.level_%d_capacity" % index, tube.size() <= SortRules.CAPACITY, str(tube.size()))
		_check("sort.level_%d_not_solved" % index, not SortRules.solved(tubes))

func _test_sort_puzzles() -> void:
	var levels: Array = _levels()
	for index in levels.size():
		_check("sort.solvable_%d" % index, SortRules.solvable(levels[index], 20000))
	var state: Array = [[1, 1], [2], [], []]
	_check("sort.pour_matching", SortRules.can_pour(state, 0, 1) == false)
	_check("sort.pour_empty", SortRules.can_pour(state, 1, 2))
	_check("sort.pour_amount", SortRules.pour(state, 0, 2) == 2)
	_check("sort.pour_result", SortRules.key_of(state) == "|2|11|", SortRules.key_of(state))
	state = [[1, 2], [], []]
	_check("sort.pour_matched_top", SortRules.can_pour(state, 0, 1))
	_check("sort.run", SortRules.run_length(state[0]) == 1)

func _levels() -> Array:
	return (load("res://games/watersort/watersort.gd") as GDScript).get_script_constant_map().get("LEVELS", [])

func _expected_colors(level: int) -> int:
	if level <= 3:
		return 3
	if level <= 7:
		return 4
	if level <= 12:
		return 5
	return 6

# --- grown-ups --------------------------------------------------------------

func _test_grownups() -> void:
	var panel := GrownUps.new()
	panel.size = Vector2(1080, 1920)
	add_child(panel)
	await get_tree().process_frame
	var labels: Array = []
	_collect_labels(panel, labels)
	var found := false
	for label: Label in labels:
		if not label.text.contains("Slightly Haunted"):
			continue
		found = true
		_check("grownups.body_no_placeholder", not label.text.contains("%s"), label.text.substr(0, 120))
	_check("grownups.body", found, str(labels.size()))
	panel.queue_free()
	await get_tree().process_frame

func _collect_labels(node: Node, out: Array) -> void:
	for child in node.get_children():
		if child is Label:
			out.append(child)
	_collect_labels(child, out)

# --- layout -----------------------------------------------------------------

func _test_hub_layout() -> void:
	for pair: Array in [[Vector2(1080, 1920), "phone"], [Vector2(1920, 1080), "tablet"]]:
		var hub_script: Variant = load("res://src/hub/hub.gd")
		var hub := Control.new()
		hub.set_script(hub_script)
		hub.size = pair[0]
		get_tree().root.add_child(hub)
		hub.size = pair[0]
		await get_tree().process_frame
		await get_tree().process_frame
		var buttons: Array = []
		_collect_buttons(hub, buttons)
		_check("layout.%s_has_buttons" % pair[1], buttons.size() >= 6, str(buttons.size()))
		for button: Control in buttons:
			var rect := Rect2(button.global_position, button.size)
			var minimum := 56.0 * Settings.ui_scale()
			_check("layout.%s_target" % pair[1], rect.size.x >= minimum and rect.size.y >= minimum, "%s %.0fx%.0f" % [button.name, rect.size.x, rect.size.y])
			_check("layout.%s_onscreen" % pair[1], rect.position.x >= -1.0 and rect.position.y >= -1.0, "%s %s" % [button.name, str(rect.position)])
		hub.queue_free()
		await get_tree().process_frame

func _collect_buttons(node: Node, out: Array) -> void:
	for child in node.get_children():
		if child is Button:
			out.append(child)
		_collect_buttons(child, out)
