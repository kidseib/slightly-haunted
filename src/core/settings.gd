extends Node
## Player settings. Every one is optional and off-by-default where it could
## surprise a child. No settings ever gate play.

signal changed(key: String)

const DEFAULTS := {
	"sound": true,
	"music": true,
	"voice": false,
	"reduced_motion": false,
	"big_ui": false,
}

func get_value(key: String) -> Variant:
	var settings: Dictionary = Saves.data.get("settings", {})
	if settings.has(key):
		return settings[key]
	return DEFAULTS.get(key, false)

func set_value(key: String, value: Variant) -> void:
	var settings: Dictionary = Saves.data.get("settings", {})
	settings[key] = value
	Saves.data["settings"] = settings
	Saves.mark_dirty()
	changed.emit(key)

func toggle(key: String) -> bool:
	var value := not bool(get_value(key))
	set_value(key, value)
	return value

func sound_on() -> bool:
	return bool(get_value("sound"))

func music_on() -> bool:
	return bool(get_value("music"))

func voice_on() -> bool:
	return bool(get_value("voice"))

func reduced_motion() -> bool:
	return bool(get_value("reduced_motion"))

func big_ui() -> bool:
	return bool(get_value("big_ui"))

## UI scale for big fingers, capped so nothing clips off screen.
func ui_scale() -> float:
	return 1.15 if big_ui() else 1.0
