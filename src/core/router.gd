extends Node
## Owns the one host node and swaps screens inside it. Games never create or
## free other games; they ask the router to go home.

signal screen_changed(id: String)

const HUB := "res://src/hub/hub.gd"

var host: Control
var current: Control
var current_id := ""
var _pending_args: Dictionary = {}

func attach(node: Control) -> void:
	host = node

func home() -> void:
	_pending_args = {}
	go(HUB, "hub")

func open_game(manifest: Variant) -> void:
	if manifest == null:
		return
	_pending_args = {}
	go(String(manifest.get("scene_path")), String(manifest.get("id")))

## Opens a game with arguments, for example the drawing to keep colouring.
func open_game_with(manifest: Variant, args: Dictionary) -> void:
	_pending_args = args.duplicate(true)
	open_game(manifest)

## A game takes its arguments once, on opening.
func take_args() -> Dictionary:
	var args := _pending_args
	_pending_args = {}
	return args

func go(script_path: String, id: String) -> void:
	if host == null:
		push_error("router: no host")
		return
	if not ResourceLoader.exists(script_path):
		push_error("router: missing %s" % script_path)
		return
	var script: Variant = load(script_path)
	if script == null:
		push_error("router: cannot load %s" % script_path)
		return
	_clear()
	var screen := Control.new()
	screen.name = id
	screen.set_script(script)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.add_child(screen)
	current = screen
	current_id = id
	_apply_orientation(id)
	screen_changed.emit(id)

func _clear() -> void:
	Voice.stop()
	if is_instance_valid(current):
		if current.get_parent() == host:
			host.remove_child(current)
		current.queue_free()
	current = null

func _apply_orientation(id: String) -> void:
	if not OS.has_feature("android"):
		return
	if id == "hub":
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR)
		return
	var game: Variant = Games.get_game(id)
	if game == null:
		return
	match String(game.get("orientation")):
		"portrait":
			DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR_PORTRAIT)
		"landscape":
			DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR_LANDSCAPE)
		_:
			DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR)
