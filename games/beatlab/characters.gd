class_name BeatCharacters
## Twelve original monsters: three beats, three effects, three melodies and
## three voices. Every sound is synthesised, and every combination is in key and
## on the beat because all stems share one tempo and one key.

const ALL := [
	{"id": "thump", "name": "Thump", "kind": "beat", "color": "#ff8fb1", "face": "happy",
		"events": [{"sound": "kick", "t": 0.0}, {"sound": "kick", "t": 2.0}, {"sound": "kick", "t": 4.0}, {"sound": "kick", "t": 6.0}]},
	{"id": "snap", "name": "Snap", "kind": "beat", "color": "#ffd166", "face": "surprised",
		"events": [{"sound": "snare", "t": 1.0}, {"sound": "snare", "t": 5.0}, {"sound": "hat", "t": 3.0}, {"sound": "hat", "t": 7.0}]},
	{"id": "tick", "name": "Tick", "kind": "beat", "color": "#7ee0c2", "face": "sleepy",
		"events": [{"sound": "hat", "t": 0.0}, {"sound": "hat", "t": 1.0}, {"sound": "hat", "t": 2.0}, {"sound": "hat", "t": 3.0}, {"sound": "hat", "t": 4.0}, {"sound": "hat", "t": 5.0}, {"sound": "hat", "t": 6.0}, {"sound": "hat", "t": 7.0}]},
	{"id": "wobble", "name": "Wobble", "kind": "effect", "color": "#9fc7ff", "face": "happy",
		"effect": "chime"},
	{"id": "zap", "name": "Zap", "kind": "effect", "color": "#c49bff", "face": "surprised",
		"effect": "zap"},
	{"id": "whoosh", "name": "Whoosh", "kind": "effect", "color": "#c9f26b", "face": "sleepy",
		"effect": "riser"},
	{"id": "bloop", "name": "Bloop", "kind": "melody", "color": "#ffb057", "face": "happy",
		"wave": "triangle", "notes": [523.25, 659.25, 783.99, 659.25, 523.25, 587.33, 659.25, 523.25]},
	{"id": "twinkle", "name": "Twinkle", "kind": "melody", "color": "#ff6b6b", "face": "happy",
		"wave": "sine", "notes": [783.99, 1046.5, 783.99, 659.25, 783.99, 1046.5, 1174.66, 1046.5]},
	{"id": "bump", "name": "Bump", "kind": "melody", "color": "#8b6cf0", "face": "surprised",
		"wave": "triangle", "notes": [261.63, 329.63, 392.0, 329.63, 261.63, 293.66, 329.63, 261.63]},
	{"id": "doo", "name": "Doo", "kind": "voice", "color": "#ff8fb1", "face": "happy",
		"notes": [329.63, 392.0, 440.0, 392.0]},
	{"id": "laa", "name": "Laa", "kind": "voice", "color": "#7ee0c2", "face": "happy",
		"notes": [440.0, 523.25, 587.33, 523.25]},
	{"id": "hum", "name": "Hum", "kind": "voice", "color": "#9fc7ff", "face": "sleepy",
		"notes": [196.0, 246.94, 293.66, 246.94]},
]

static func find(id: String) -> Dictionary:
	for item: Dictionary in ALL:
		if String(item["id"]) == id:
			return item
	return {}

static func by_kind(kind: String) -> Array:
	var out: Array = []
	for item: Dictionary in ALL:
		if String(item["kind"]) == kind:
			out.append(item)
	return out

static func color_of(id: String, fallback := Color.WHITE) -> Color:
	var item := find(id)
	if item.is_empty():
		return fallback
	return Color.from_string(String(item["color"]), fallback)

static func kind_of(id: String) -> String:
	return String(find(id).get("kind", ""))
