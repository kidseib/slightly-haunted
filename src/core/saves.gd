extends Node
## Versioned local saves. One JSON file, atomic writes, a backup copy, and a
## per-game namespace so no game can touch another game's data.
##
## Every schema change must bump SCHEMA_VERSION and add a step to _migrate().
## Migration is tested before every release (see tests/run_tests.gd).

const SCHEMA_VERSION := 2
const DIR := "user://saves"
const PATH := "user://saves/save.json"
const TMP := "user://saves/save.tmp.json"
const BACKUP := "user://saves/save.backup.json"
const GALLERY_LIMIT := 60
const BACKUP_DIR := "user://saves/backups"

signal changed(section: String)

var data: Dictionary = {}
var _dirty := false
var _write_after := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(DIR)
	load_game()

func _process(delta: float) -> void:
	if not _dirty:
		return
	_write_after -= delta
	if _write_after <= 0.0:
		save_now()

func _notification(what: int) -> void:
	if what in [
		NOTIFICATION_WM_CLOSE_REQUEST,
		NOTIFICATION_WM_GO_BACK_REQUEST,
		NOTIFICATION_APPLICATION_PAUSED,
		NOTIFICATION_APPLICATION_FOCUS_OUT,
	]:
		save_now()

## The shape of a fresh save. Anything added here starts at version 1.
func default_data() -> Dictionary:
	return {
		"version": SCHEMA_VERSION,
		"coins": 0,
		"owned": ["hat_none", "skin_ghost", "room_cozy"],
		"worn": {"hat": "hat_none", "skin": "skin_ghost", "room": "room_cozy"},
		"gallery": [],
		"games": {},
		"settings": {
			"sound": true,
			"music": true,
			"voice": false,
			"reduced_motion": false,
			"big_ui": true,
			"quiet": true,
		},
		"seen": [],
	}

func load_game() -> void:
	data = default_data()
	var loaded := _read(PATH)
	if loaded.is_empty():
		loaded = _read(BACKUP)
	if not loaded.is_empty():
		for key in loaded.keys():
			data[key] = loaded[key]
		_migrate()
	_normalise()
	data["version"] = SCHEMA_VERSION
	changed.emit("all")

func save_now() -> void:
	_dirty = false
	_write_after = 0.0
	_normalise()
	var text := JSON.stringify(data)
	var file := FileAccess.open(TMP, FileAccess.WRITE)
	if file == null:
		push_warning("saves: cannot open %s" % TMP)
		return
	file.store_string(text)
	file.flush()
	file.close()
	if FileAccess.file_exists(PATH):
		DirAccess.copy_absolute(PATH, BACKUP)
	var err := DirAccess.rename_absolute(TMP, PATH)
	if err != OK:
		push_warning("saves: rename failed (%d), writing directly" % err)
		var direct := FileAccess.open(PATH, FileAccess.WRITE)
		if direct != null:
			direct.store_string(text)
			direct.flush()
			direct.close()

func mark_dirty() -> void:
	_dirty = true
	_write_after = 0.35
	changed.emit("dirty")

func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	if text.strip_edges().is_empty():
		return {}
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed as Dictionary

## Upgrade older saves in place. Each step is idempotent.
func _migrate() -> void:
	var version := int(data.get("version", 0))
	if version > SCHEMA_VERSION:
		# A newer save than this build understands. Keep it safe, don't downgrade.
		DirAccess.copy_absolute(PATH, "%s.newer.json" % DIR)
		return
	if version < 1:
		# v0 was a prototype: "coins_total" and a flat settings dictionary.
		if data.has("coins_total"):
			data["coins"] = int(data["coins_total"])
			data.erase("coins_total")
		if not data.has("settings") or typeof(data["settings"]) != TYPE_DICTIONARY:
			data["settings"] = default_data()["settings"]
		if not data.has("gallery") or typeof(data["gallery"]) != TYPE_ARRAY:
			data["gallery"] = []
		data["version"] = 2
	if version < 2:
		# v0.1.x shipped with big_ui off and no quiet setting. This release
		# makes touch targets and gentler audio the default for everyone.
		var settings_value: Variant = data.get("settings", {})
		var settings: Dictionary = settings_value if settings_value is Dictionary else {}
		settings["big_ui"] = true
		settings["quiet"] = true
		data["settings"] = settings
		data["version"] = 2

## Repair anything missing or the wrong type, without ever dropping known data.
func _normalise() -> void:
	var base := default_data()
	# JSON reads whole numbers back as floats; coerce the few numeric fields so
	# a save written by an older build keeps its coin count.
	if typeof(data.get("coins")) == TYPE_FLOAT:
		data["coins"] = int(data["coins"])
	for key in base.keys():
		if not data.has(key) or typeof(data[key]) != typeof(base[key]):
			data[key] = base[key]
	# Add new settings keys without dropping a choice a grown-up already made,
	# except the one-time migration above.
	var settings: Dictionary = data["settings"]
	var default_settings: Dictionary = base["settings"]
	for key in default_settings.keys():
		if not settings.has(key):
			settings[key] = default_settings[key]
	if data["gallery"] is Array and data["gallery"].size() > GALLERY_LIMIT:
		data["gallery"].resize(GALLERY_LIMIT)
	for item in data["gallery"]:
		if item is Dictionary and not item.has("game"):
			item["game"] = "unknown"

# --- per-game namespaces ---------------------------------------------------

## Returns a game's private dictionary, creating it if needed. Dictionaries are
## reference types, so writing into the returned value writes into the save.
func ns(game_id: String) -> Dictionary:
	var games: Dictionary = data["games"]
	if not games.has(game_id) or typeof(games[game_id]) != TYPE_DICTIONARY:
		games[game_id] = {}
		mark_dirty()
	return games[game_id]

func ns_ready(game_id: String) -> bool:
	return data["games"].has(game_id)

# --- values ---------------------------------------------------------------

func get_value(key: String, fallback: Variant = null) -> Variant:
	return data.get(key, fallback)

func set_value(key: String, value: Variant) -> void:
	data[key] = value
	mark_dirty()

# --- gallery ---------------------------------------------------------------

func gallery() -> Array:
	return data["gallery"]

func add_gallery(item: Dictionary) -> void:
	var items: Array = data["gallery"]
	items.push_front(item)
	if items.size() > GALLERY_LIMIT:
		items.resize(GALLERY_LIMIT)
	mark_dirty()
	save_now()

## A local restore point. Cheap, offline, and independent of any account.
func make_backup() -> String:
	DirAccess.make_dir_recursive_absolute(BACKUP_DIR)
	save_now()
	var stamp := Time.get_datetime_string_from_system().replace(":", "-")
	var path := "%s/backup-%s.json" % [BACKUP_DIR, stamp]
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return ""
	file.store_string(JSON.stringify(data))
	file.flush()
	file.close()
	return path

func backups() -> Array:
	var found: Array = []
	var dir := DirAccess.open(BACKUP_DIR)
	if dir == null:
		return found
	for name in dir.get_files():
		if not String(name).ends_with(".json"):
			continue
		# before-restore.json is the state that a restore replaced, not a
		# restore point. Offering it back would just flip the same restore.
		if String(name) == "before-restore.json":
			continue
		found.append(String(name))
	found.sort()
	return found

func restore_latest() -> bool:
	var found := backups()
	if found.is_empty():
		return false
	var loaded := _read("%s/%s" % [BACKUP_DIR, found[found.size() - 1]])
	if loaded.is_empty():
		return false
	var keep_backup := _read(PATH)
	data = default_data()
	for key in loaded.keys():
		data[key] = loaded[key]
	_migrate()
	_normalise()
	data["version"] = SCHEMA_VERSION
	if not keep_backup.is_empty():
		var file := FileAccess.open("%s/before-restore.json" % BACKUP_DIR, FileAccess.WRITE)
		if file != null:
			file.store_string(JSON.stringify(keep_backup))
			file.flush()
			file.close()
	save_now()
	changed.emit("restore")
	return true

func remove_gallery(ref: String) -> void:
	var items: Array = data["gallery"]
	for i in range(items.size()):
		var item: Variant = items[i]
		if item is Dictionary and String(item.get("ref", "")) == ref:
			items.remove_at(i)
			mark_dirty()
			save_now()
			return
