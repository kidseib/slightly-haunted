class_name Synth
## Every sound in this app is synthesised here at runtime. There are no audio
## files: nothing to license, nothing to bloat the APK, and the music stays
## consistent between games.
##
## All music loops are exactly two bars at a shared tempo and are pre-mixed in
## key, so any combination of stems sounds intentional.

const RATE := 22050
const BPM := 116.0
const BARS := 2
const BEATS_PER_BAR := 4

static func beat_seconds() -> float:
	return 60.0 / BPM

static func loop_seconds() -> float:
	return BARS * BEATS_PER_BAR * beat_seconds()

static func make_wav(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		var value := int(clampf(samples[i], -1.0, 1.0) * 32000.0)
		bytes.encode_s16(i * 2, value)
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD if loop else AudioStreamWAV.LOOP_DISABLED
	stream.loop_begin = 0
	stream.loop_end = samples.size()
	return stream

static func _buffer(seconds: float) -> PackedFloat32Array:
	var buffer := PackedFloat32Array()
	buffer.resize(int(seconds * RATE))
	return buffer

static func _add(buf: PackedFloat32Array, at: float, src: PackedFloat32Array, gain := 1.0) -> void:
	var offset := int(at * RATE)
	if offset < 0 or offset >= buf.size():
		return
	var count := mini(src.size(), buf.size() - offset)
	for i in count:
		buf[offset + i] += src[i] * gain

# --- short voices -----------------------------------------------------------

static func _tone(freq: float, dur: float, wave: String, decay := 6.0) -> PackedFloat32Array:
	var buf := _buffer(dur)
	var phase := 0.0
	var step := TAU * freq / RATE
	for i in buf.size():
		var t := float(i) / RATE
		var env := exp(-decay * t)
		var value := 0.0
		match wave:
			"triangle":
				value = 2.0 * absf(2.0 * (phase / TAU - floorf(phase / TAU + 0.5))) - 1.0
			"saw":
				value = 2.0 * (phase / TAU - floorf(phase / TAU + 0.5))
			"square":
				value = 1.0 if sin(phase) > 0.0 else -1.0
			_:
				value = sin(phase)
		buf[i] = value * env
		phase += step
	return buf

static func _noise(dur: float, decay := 20.0, low := false) -> PackedFloat32Array:
	var buf := _buffer(dur)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234567
	var last := 0.0
	for i in buf.size():
		var t := float(i) / RATE
		var white := rng.randf_range(-1.0, 1.0)
		var value := white
		if low:
			last = last * 0.86 + white * 0.14
			value = last * 4.0
		buf[i] = value * exp(-decay * t)
	return buf

static func sfx(kind: String) -> AudioStreamWAV:
	var buffer: PackedFloat32Array
	match kind:
		"coin":
			buffer = _buffer(0.22)
			_add(buffer, 0.0, _tone(988.0, 0.12, "triangle", 9.0), 0.5)
			_add(buffer, 0.07, _tone(1319.0, 0.15, "triangle", 8.0), 0.45)
		"success":
			buffer = _buffer(0.5)
			_add(buffer, 0.0, _tone(523.0, 0.4, "triangle", 4.0), 0.4)
			_add(buffer, 0.09, _tone(659.0, 0.4, "triangle", 4.0), 0.35)
			_add(buffer, 0.18, _tone(784.0, 0.32, "triangle", 4.0), 0.35)
		"boop":
			buffer = _tone(320.0, 0.14, "sine", 12.0)
		"pop":
			buffer = _buffer(0.12)
			_add(buffer, 0.0, _tone(760.0, 0.1, "sine", 16.0), 0.55)
			_add(buffer, 0.0, _noise(0.04, 60.0), 0.15)
		"plop":
			buffer = _buffer(0.2)
			_add(buffer, 0.0, _tone(180.0, 0.18, "sine", 10.0), 0.6)
			_add(buffer, 0.0, _noise(0.06, 40.0, true), 0.25)
		"whoosh":
			buffer = _noise(0.36, 6.0, true)
		"tap":
			buffer = _buffer(0.09)
			_add(buffer, 0.0, _tone(520.0, 0.07, "triangle", 30.0), 0.4)
			_add(buffer, 0.0, _noise(0.02, 90.0), 0.1)
		"chime":
			buffer = _buffer(0.6)
			_add(buffer, 0.0, _tone(880.0, 0.5, "sine", 5.0), 0.3)
			_add(buffer, 0.0, _tone(1760.0, 0.4, "sine", 7.0), 0.12)
		_:
			buffer = _buffer(0.08)
			_add(buffer, 0.0, _tone(620.0, 0.06, "sine", 20.0), 0.35)
	return make_wav(buffer, false)

# --- music stems ------------------------------------------------------------

static func _kick(gain := 1.0) -> PackedFloat32Array:
	var buf := _buffer(0.34)
	var phase := 0.0
	for i in buf.size():
		var t := float(i) / RATE
		var freq := 46.0 + 92.0 * exp(-26.0 * t)
		phase += TAU * freq / RATE
		buf[i] = sin(phase) * exp(-7.0 * t) * gain
	return buf

static func _snare(gain := 1.0) -> PackedFloat32Array:
	var buf := _buffer(0.26)
	var noise := _noise(0.22, 18.0)
	var body := _tone(190.0, 0.14, "triangle", 16.0)
	for i in buf.size():
		buf[i] = (noise[i] * 0.7 + body[i] * 0.4) * gain
	return buf

static func _hat(gain := 1.0) -> PackedFloat32Array:
	var buf := _noise(0.06, 90.0)
	for i in buf.size():
		buf[i] *= gain
	return buf

static func _clap(gain := 1.0) -> PackedFloat32Array:
	var buf := _buffer(0.2)
	var a := _noise(0.05, 70.0)
	var b := _noise(0.05, 70.0)
	var c := _noise(0.08, 30.0)
	_add(buf, 0.0, a, gain)
	_add(buf, 0.035, b, gain * 0.85)
	_add(buf, 0.07, c, gain * 0.7)
	return buf

static func _perc_loop(events: Array, gain := 1.0) -> PackedFloat32Array:
	var buffer := _buffer(loop_seconds())
	var beat := beat_seconds()
	for event: Dictionary in events:
		var at := float(event.get("t", 0.0)) * beat
		var src: PackedFloat32Array
		match String(event.get("sound", "kick")):
			"snare":
				src = _snare(gain)
			"hat":
				src = _hat(gain * 0.5)
			"clap":
				src = _clap(gain)
			_:
				src = _kick(gain)
		_add(buffer, at, src)
	return buffer

static func _bell(freq: float, dur := 0.5) -> PackedFloat32Array:
	var buf := _buffer(dur)
	_add(buf, 0.0, _tone(freq, dur, "sine", 6.0), 0.55)
	_add(buf, 0.0, _tone(freq * 2.02, dur * 0.7, "sine", 9.0), 0.22)
	_add(buf, 0.0, _tone(freq * 3.01, dur * 0.4, "sine", 14.0), 0.1)
	return buf

static func _riser(dur := 0.9) -> PackedFloat32Array:
	var buf := _buffer(dur)
	var noise := _noise(dur, 0.0, false)
	for i in buf.size():
		var t := float(i) / buf.size()
		buf[i] = noise[i] * t * t * 0.5
	return buf

static func _zap(dur := 0.24) -> PackedFloat32Array:
	var buf := _buffer(dur)
	var phase := 0.0
	for i in buf.size():
		var t := float(i) / RATE
		var freq := 900.0 * exp(-4.0 * t) + 120.0
		phase += TAU * freq / RATE
		buf[i] = sin(phase) * exp(-9.0 * t) * 0.6
	return buf

static func _note(freq: float, dur: float, wave: String, gain := 1.0) -> PackedFloat32Array:
	var buf := _tone(freq, dur, wave, 5.0)
	for i in buf.size():
		var t := float(i) / RATE
		var attack := minf(1.0, t / 0.008)
		buf[i] *= gain * attack
	return buf

static func _sequence(notes: Array, step_beats: float, wave: String, gain := 1.0) -> PackedFloat32Array:
	var buffer := _buffer(loop_seconds())
	var beat := beat_seconds()
	for i in notes.size():
		var freq := float(notes[i])
		var at := float(i) * step_beats * beat
		var note := _note(freq, step_beats * beat * 1.4, wave, gain)
		_add(buffer, at, note)
		_add(buffer, at + loop_seconds() * 0.5, note)
	return buffer

static func _pad(freqs: Array, gain := 1.0) -> PackedFloat32Array:
	var buffer := _buffer(loop_seconds())
	var beat := beat_seconds()
	for freq: float in freqs:
		var src := _buffer(loop_seconds())
		var phase := 0.0
		var step := TAU * freq / RATE
		for i in src.size():
			var t := float(i) / RATE
			var attack := minf(1.0, t / 0.25)
			var release := minf(1.0, (loop_seconds() - t) / 0.3)
			src[i] = sin(phase) * 0.18 * attack * release
			phase += step
		_add(buffer, 0.0, src, gain)
	return buffer

static func _doo(freq: float, gain := 1.0) -> PackedFloat32Array:
	var buffer := _buffer(0.7)
	var beat := beat_seconds()
	var phases := [0.0, 0.0, 0.0, 0.0]
	var mults := [1.0, 2.0, 3.0, 4.0]
	var gains := [1.0, 0.45, 0.22, 0.1]
	for i in buffer.size():
		var t := float(i) / RATE
		var env := minf(1.0, t / 0.03) * exp(-2.6 * t)
		var value := 0.0
		for k in 4:
			phases[k] += TAU * freq * float(mults[k]) / RATE
			value += sin(phases[k]) * float(gains[k])
		var vibrato := 1.0 + 0.008 * sin(TAU * 5.2 * t)
		buffer[i] = value * env * vibrato * 0.36 * gain
	return buffer

static func _voice_phrase(freqs: Array, gain := 1.0) -> PackedFloat32Array:
	var buffer := _buffer(loop_seconds())
	var beat := beat_seconds()
	for i in freqs.size():
		var freq := float(freqs[i])
		var at := float(i) * 2.0 * beat
		_add(buffer, at, _doo(freq, gain))
		_add(buffer, at + 0.5 * beat, _doo(freq * 1.122, gain * 0.6))
	return buffer

## Builds one complete two-bar stem from a character definition.
static func stem(cfg: Dictionary, spooky: bool) -> AudioStreamWAV:
	var shift := -3.0 if spooky else 0.0
	var ratio := pow(2.0, shift / 12.0)
	var kind := String(cfg.get("kind", "beat"))
	var buffer: PackedFloat32Array
	match kind:
		"beat":
			buffer = _perc_loop(cfg.get("events", []), 0.9 if not spooky else 0.75)
		"effect":
			buffer = _effect_stem(String(cfg.get("effect", "bell")), ratio, spooky)
		"melody":
			var notes: Array = cfg.get("notes", [])
			var shifted: Array = []
			for note: float in notes:
				shifted.append(float(note) * ratio)
			buffer = _sequence(shifted, 0.5, String(cfg.get("wave", "triangle")), 0.5)
		"voice":
			var freqs: Array = cfg.get("notes", [])
			var shifted: Array = []
			for note: float in freqs:
				shifted.append(float(note) * ratio)
			buffer = _voice_phrase(shifted, 0.7)
		_:
			buffer = _perc_loop([], 0.0)
	if spooky:
		# Softly spooky: a little darker, never harsher.
		for i in buffer.size():
			buffer[i] *= 0.85
	return make_wav(buffer, true)

static func _effect_stem(effect: String, ratio: float, spooky: bool) -> PackedFloat32Array:
	var buffer := _buffer(loop_seconds())
	var beat := beat_seconds()
	match effect:
		"riser":
			_add(buffer, 0.0, _riser(loop_seconds() * 0.8), 0.5)
		"zap":
			for i in 4:
				_add(buffer, float(i) * 2.0 * beat, _zap(0.22), 0.5)
		"chime":
			for i in 4:
				_add(buffer, float(i) * 2.0 * beat + 0.5 * beat, _bell(880.0 * ratio), 0.5)
		_:
			for i in 4:
				_add(buffer, float(i) * 2.0 * beat, _bell(660.0 * ratio, 0.4), 0.45)
	if spooky:
		for i in buffer.size():
			buffer[i] *= 0.85
	return buffer

static func pad_chord(notes: Array, spooky: bool) -> AudioStreamWAV:
	var ratio := pow(2.0, (-3.0 if spooky else 0.0) / 12.0)
	var freqs: Array = []
	for note: float in notes:
		freqs.append(float(note) * ratio)
	return make_wav(_pad(freqs, 0.8), true)
