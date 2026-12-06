extends Node
## Short UI sounds. Polyphonic so rapid taps do not cut each other off.
## Music is owned by each game; this only plays interface feedback.
##
## Every generated sound is mixed quietly by default: quiet starts at roughly a
## quarter of the old level, and a grown-up can turn it up in settings.

const VOICES := 8

var _players: Array[AudioStreamPlayer] = []
var _cache: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOICES:
		var player := AudioStreamPlayer.new()
		player.bus = "Master"
		player.volume_db = -10.0
		add_child(player)
		_players.append(player)
	Settings.changed.connect(_on_settings_changed)
	_apply_master()

func _on_settings_changed(key: String) -> void:
	if key == "quiet":
		_apply_master()

func _apply_master() -> void:
	var master := AudioServer.get_bus_index("Master")
	if master >= 0:
		AudioServer.set_bus_volume_db(master, Settings.master_db())

func play_sfx(kind: String, pitch := 1.0) -> void:
	if not Settings.sound_on():
		return
	var stream: AudioStreamWAV = _cache.get(kind)
	if stream == null:
		stream = Synth.sfx(kind)
		_cache[kind] = stream
	var player := _free_player()
	if player == null:
		return
	player.stream = stream
	player.pitch_scale = clampf(pitch, 0.6, 1.8)
	player.play()

func tap() -> void:
	play_sfx("tap")

func pop() -> void:
	play_sfx("pop")

func coin() -> void:
	play_sfx("coin")

func success() -> void:
	play_sfx("success")

func boop() -> void:
	play_sfx("boop")

func _free_player() -> AudioStreamPlayer:
	for player in _players:
		if not player.playing:
			return player
	return null
