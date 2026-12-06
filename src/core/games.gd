extends Node
## Discovers games by scanning res://games/ for folders with a manifest.tres.
## This is the whole reason a new game needs no hub change.

signal scanned

const ROOT := "res://games"

var _games: Array = []

func _ready() -> void:
	scan()

func scan() -> void:
	_games.clear()
	var dir := DirAccess.open(ROOT)
	if dir == null:
		push_warning("games: no games folder")
		return
	for folder in dir.get_directories():
		var path := "%s/%s/manifest.tres" % [ROOT, folder]
		if not ResourceLoader.exists(path):
			continue
		var manifest: Variant = load(path)
		if manifest == null or not (manifest is GameManifest):
			push_warning("games: bad manifest in %s" % folder)
			continue
		if String(manifest.get("id")).is_empty() or String(manifest.get("scene_path")).is_empty():
			push_warning("games: incomplete manifest in %s" % folder)
			continue
		_games.append(manifest)
	_games.sort_custom(func(a: Variant, b: Variant) -> bool:
		return int(a.get("order")) < int(b.get("order"))
	)
	scanned.emit()

func all() -> Array:
	return _games

func get_game(id: String) -> Variant:
	for game: Variant in _games:
		if String(game.get("id")) == id:
			return game
	return null

func count() -> int:
	return _games.size()
