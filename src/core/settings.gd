extends Node
## Player settings. Every one is optional and off-by-default where it could
## surprise a child. No settings ever gate play.

signal changed(key: String)

const DEFAULTS := {
	"sound": true,
	"music": true,
	"voice": false,
	"reduced_motion": false,
	"big_ui": true,
	"quiet": true,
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

## Bigger touch targets and the bigger labels are the default, because the first
## thing a five-year-old meets should fit a five-year-old's finger.
func big_ui() -> bool:
	return bool(get_value("big_ui"))

## Quiet is the default: a grown-up can turn it up, but a child is never
## surprised by a loud tap in a quiet room.
func quiet() -> bool:
	return bool(get_value("quiet"))

## Master bus level. The interface sounds and every game's music both run
## through it, so one setting keeps the whole app gentle.
func master_db() -> float:
	return -8.0 if quiet() else -2.0

## UI scale for big fingers. Big UI is on by default and stays capped so a
## header still fits a portrait phone.
func ui_scale() -> float:
	return 1.15 if big_ui() else 1.0
