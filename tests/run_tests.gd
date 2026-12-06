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
	_test_crew_rules()
	_test_comfort()
	await _test_boocrew_play()
	await _test_design_fit()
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
	_check("migration.version", int(Saves.data.get("version", 0)) == Saves.SCHEMA_VERSION, str(Saves.data.get("version")))
	var migrated: Dictionary = Saves.data.get("settings", {})
	_check("migration.big_ui", bool(migrated.get("big_ui", false)))
	_check("migration.quiet", bool(migrated.get("quiet", false)))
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
	for wanted: String in ["coloring", "beatlab", "watersort", "monsterrun", "boocrew"]:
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

# --- boo crew rules ---------------------------------------------------------

func _test_crew_rules() -> void:
	_check("crew.lanes", CrewRules.LANES == 3)
	_check("crew.clamp_low", CrewRules.clamp_lane(-4) == 0)
	_check("crew.clamp_high", CrewRules.clamp_lane(9) == 2)
	_check("crew.drag_none", CrewRules.lane_for_drag(1, 10.0) == 1)
	_check("crew.drag_right", CrewRules.lane_for_drag(1, 90.0) == 2)
	_check("crew.drag_left", CrewRules.lane_for_drag(1, -90.0) == 0)
	_check("crew.bullets_start", CrewRules.bullets(1) == 1)
	_check("crew.bullets_six", CrewRules.bullets(6) == 2)
	_check("crew.bullets_cap", CrewRules.bullets(60) == 3)
	_check("crew.faster", CrewRules.shot_interval(20) < CrewRules.shot_interval(1))
	_check("crew.hit", CrewRules.hit(Vector2(10, 10), Vector2(12, 12), 5.0))
	_check("crew.miss", not CrewRules.hit(Vector2(10, 10), Vector2(40, 40), 5.0))
	_check("crew.pop_gain", CrewRules.pop_gain("sock") == 2 and CrewRules.pop_gain("grump") == 1)
	_check("crew.big_gain", CrewRules.pop_gain("big") == 3)
	_check("crew.hit_points", CrewRules.hit_points("big") == 2 and CrewRules.hit_points("gate") == 2 and CrewRules.hit_points("grump") == 1)
	_check("crew.grows", CrewRules.army_after_pop(4, "grump") == 5)
	_check("crew.rescue_grows", CrewRules.army_after_rescue(4, "sock") == 6)
	_check("crew.max", CrewRules.army_after_pop(CrewRules.MAX_ARMY, "sock") == CrewRules.MAX_ARMY)
	_check("crew.milestone", CrewRules.milestone(13) == 10 and CrewRules.milestone(15) == 15)
	var lines := {}
	for army: int in [5, 10, 15, 20, 25, 30, 35, 40, 45]:
		var line := CrewRules.milestone_line(army)
		_check("crew.line_%d" % army, not line.is_empty(), line)
		lines[line] = true
	_check("crew.lines_distinct", lines.size() >= 8, str(lines.size()))
	_check("crew.no_line_before_five", CrewRules.milestone_line(4).is_empty())

# --- comfort ----------------------------------------------------------------

func _test_comfort() -> void:
	# Test the shipped defaults rather than the developer's current choice:
	# turning Soft sounds off must not fail the suite.
	var real := Saves.data
	Saves.data = Saves.default_data()
	Saves._normalise()
	_check("comfort.big_ui_default", bool(Settings.DEFAULTS.get("big_ui", false)))
	_check("comfort.quiet_default", bool(Settings.DEFAULTS.get("quiet", false)))
	_check("comfort.master_db", Settings.master_db() <= -7.0, str(Settings.master_db()))
	_check("comfort.sfx_quiet", Audio._players.size() > 0 and Audio._players[0].volume_db <= -9.0)
	var width := float(ProjectSettings.get_setting("display/window/size/viewport_width", 1280))
	_check("comfort.viewport", width <= 640.0, str(width))
	var unit := 1080.0 / width
	var target := 92.0 * Settings.ui_scale() * unit / 2.75
	_check("comfort.target_dp", target >= 64.0, "%.0f dp" % target)
	Saves.data = real
	Saves._normalise()

# --- boo crew play ----------------------------------------------------------

func _test_boocrew_play() -> void:
	Saves.ns("boocrew").erase("run")
	var game := Control.new()
	game.set_script(load("res://games/boocrew/boocrew.gd"))
	var size := Vector2(640, 1138)
	game.size = size
	get_tree().root.add_child(game)
	game.size = size
	await get_tree().process_frame
	await get_tree().process_frame

	var touch := InputEventScreenTouch.new()
	touch.position = Vector2(320, 800)
	touch.pressed = true
	game._gui_input(touch)
	touch.pressed = false
	game._gui_input(touch)
	var shots: Array = game.get("_shots")
	_check("crewplay.tap_fires", shots.size() >= 1, str(shots.size()))

	var enemies: Array = game.get("_enemies")
	enemies.append({"kind": "grump", "lane": 1, "y": 400.0, "pace": 1.0, "wobble": 0.0})
	var before := int(game.get("_army"))
	game.call("_pop_enemy", enemies.size() - 1)
	var after := int(game.get("_army"))
	_check("crewplay.pop_grows", after == before + 1, "%d %d" % [before, after])

	# At an edge lane a three-bullet fan must never duplicate a lane.
	game.set("_army", 12)
	(game.get("_shots") as Array).clear()
	game.call("_fire", 0)
	var edge_shots: Array = game.get("_shots")
	var lanes := {}
	for shot: Dictionary in edge_shots:
		lanes[int(shot["lane"])] = true
	_check("crewplay.edge_not_empty", edge_shots.size() >= 2, str(edge_shots.size()))
	_check("crewplay.edge_unique", lanes.size() == edge_shots.size(), "%d vs %d" % [lanes.size(), edge_shots.size()])

	var ground := size.y - 128.0 * Settings.ui_scale()
	enemies.append({"kind": "sock", "lane": 1, "y": ground + 4.0, "pace": 1.0, "wobble": 0.0})
	var rescue_from := int(game.get("_army"))
	game.call("_rescue", enemies.size() - 1)
	var rescue_to := int(game.get("_army"))
	_check("crewplay.rescue_grows", rescue_to == rescue_from + 2, "%d %d" % [rescue_from, rescue_to])

	var coins_before := int(game.get("_coins"))
	enemies.append({"kind": "gate", "lane": 1, "y": ground + 4.0, "pace": 1.0, "hp": 2, "wobble": 0.0})
	game.set("_jump", 0.0)
	game.call("_rescue", enemies.size() - 1)
	_check("crewplay.gate_coins", int(game.get("_coins")) == coins_before + 2, str(game.get("_coins")))
	var after_gate := int(game.get("_army"))
	enemies.append({"kind": "gate", "lane": 1, "y": ground + 4.0, "pace": 1.0, "hp": 2, "wobble": 0.0})
	game.set("_jump", 30.0 * Settings.ui_scale())
	game.call("_rescue", enemies.size() - 1)
	_check("crewplay.gate_hop_no_crew", int(game.get("_army")) == after_gate)

	enemies.append({"kind": "big", "lane": 1, "y": 400.0, "pace": 1.0, "hp": 2, "wobble": 0.0})
	var big_before := int(game.get("_army"))
	var big_index := enemies.size() - 1
	game.call("_hit_enemy", big_index)
	_check("crewplay.big_first_hit", int(game.get("_army")) == big_before and enemies.size() > big_index)
	game.call("_hit_enemy", big_index)
	_check("crewplay.big_grows", int(game.get("_army")) == big_before + 3, str(game.get("_army")))

	game.set("_jump", 0.0)
	game.set("_jump_v", 0.0)
	game.call("_jump_now")
	_check("crewplay.hop_input", float(game.get("_jump")) > 0.0)

	game.set("_army", 7)
	game.set("_time", 12.5)
	game.call("save_before_leave")
	game.queue_free()
	await get_tree().process_frame

	var resumed := Control.new()
	resumed.set_script(load("res://games/boocrew/boocrew.gd"))
	resumed.size = size
	get_tree().root.add_child(resumed)
	resumed.size = size
	await get_tree().process_frame
	await get_tree().process_frame
	_check("crewplay.resume_army", int(resumed.get("_army")) == 7, str(resumed.get("_army")))
	_check("crewplay.resume_time", absf(float(resumed.get("_time")) - 12.5) < 0.2, str(resumed.get("_time")))
	resumed.queue_free()
	await get_tree().process_frame
	Saves.ns("boocrew").erase("run")

# --- design fit -------------------------------------------------------------

func _test_design_fit() -> void:
	var size := Vector2(640, 1138)
	var hub := Control.new()
	hub.set_script(load("res://src/hub/hub.gd"))
	hub.size = size
	get_tree().root.add_child(hub)
	hub.size = size
	await get_tree().process_frame
	await get_tree().process_frame
	var buttons: Array = []
	_collect_buttons(hub, buttons)
	_check("fit.hub_buttons", buttons.size() >= 6, str(buttons.size()))
	for button: Control in buttons:
		var right := button.global_position.x + button.size.x
		_check("fit.hub_right", right <= size.x + 1.0, "%s %.0f" % [button.name, right])
	hub.queue_free()
	await get_tree().process_frame

	var settings := Control.new()
	settings.set_script(load("res://src/hub/settings_screen.gd"))
	settings.size = Vector2(640, 360)
	get_tree().root.add_child(settings)
	settings.size = Vector2(640, 360)
	await get_tree().process_frame
	await get_tree().process_frame
	var rows: Array = []
	_collect_buttons(settings, rows)
	_check("fit.settings_buttons", rows.size() >= 6, str(rows.size()))
	for button: Control in rows:
		var right := button.global_position.x + button.size.x
		_check("fit.settings_right", right <= 641.0, "%s %.0f" % [button.name, right])
	settings.queue_free()
	await get_tree().process_frame

	for pair: Array in [
		["res://games/coloring/coloring.gd", "coloring", Vector2(640, 1138), 4],
		["res://games/beatlab/beatlab.gd", "beatlab", Vector2(640, 1138), 4],
		["res://src/hub/grownups.gd", "grownups", Vector2(640, 360), 3],
		["res://src/hub/shop.gd", "shop", Vector2(640, 360), 4],
	]:
		var screen := Control.new()
		screen.set_script(load(String(pair[0])))
		var fit_size: Vector2 = pair[2]
		screen.size = fit_size
		get_tree().root.add_child(screen)
		screen.size = fit_size
		await get_tree().process_frame
		await get_tree().process_frame
		var screen_buttons: Array = []
		_collect_buttons(screen, screen_buttons)
		_check("fit.%s_buttons" % pair[1], screen_buttons.size() >= int(pair[3]), str(screen_buttons.size()))
		for button: Control in screen_buttons:
			var right := button.global_position.x + button.size.x
			_check("fit.%s_right" % pair[1], right <= 641.0, "%s %.0f" % [button.name, right])
		screen.queue_free()
		await get_tree().process_frame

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
