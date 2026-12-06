extends Node
## Optional spoken instructions. Off by default. Uses the device's own text to
## speech, so it works offline when a voice is installed, and simply stays quiet
## when it is not. Nothing ever depends on it: every instruction is also drawn.

var _last_text := ""

func available() -> bool:
	if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		return false
	return DisplayServer.tts_get_voices().size() > 0

func enabled() -> bool:
	return Settings.voice_on() and available()

func say(text: String, force := false) -> void:
	if not enabled():
		return
	if text == _last_text and not force:
		return
	_last_text = text
	DisplayServer.tts_speak(text, "", 55, 1.0, 0.92, 1, true)

func stop() -> void:
	if available() and enabled():
		DisplayServer.tts_stop()

func line(key: String) -> void:
	say(String(LINES.get(key, "")))

## Short, warm lines for a five-year-old. Never instructions a child must
## follow to play: everything here is also visible on screen.
const LINES := {
	"hub": "Pick a game!",
	"coloring": "Tap a colour, then tap the picture.",
	"beatlab": "Tap a monster to hear its sound.",
	"watersort": "Tap a tube, then tap another tube.",
	"monsterrun": "Swipe to move.",
	"boocrew": "Tap a lane to boo. Every bopped grump joins you.",
	"saved": "Saved! You can find it in your gallery.",
	"level": "You finished it! Here comes another one.",
	"coins": "You earned coins.",
	"shop": "Coins buy new hats and colours.",
	"gallery": "Everything you made is here.",
	"empty": "Nothing here yet. Go make something!",
}
