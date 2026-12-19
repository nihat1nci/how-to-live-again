extends Node

# Scene changes should never restart the score or duplicate the rain.
enum Place { TITLE, ROOM, STREET }
const DEFAULTS := {"Master": 85, "Music": 70, "Ambience": 65, "Effects": 80}
const CLIPS := {
	"knock": 0.52, "chain": 0.21, "ring": 0.24,
	"buzz": 0.29, "latch": 0.53, "handle": 0.43, "door": 0.56,
	"static": 0.28, "echo": 0.28, "wood_0": 0.205, "wood_1": 0.205,
	"wet_0": 0.20, "wet_1": 0.20,
	"school_bell": 0.17, "pass": 0.33, "wheel": 0.31, "page": 0.18,
	"left_hand": 0.18, "distant_siren": 0.085,
}

var settings_path := "user://htla_audio.cfg"
var levels := DEFAULTS.duplicate()
var place := Place.TITLE
var score: AudioStreamPlayer
var window_rain: AudioStreamPlayer
var street_rain: AudioStreamPlayer
var effects: Dictionary[String, AudioStreamPlayer] = {}
var fade: Tween
var memory_active := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_levels()
	score = _voice("three_seventeen", "Music")
	window_rain = _voice("window", "Ambience")
	street_rain = _voice("street", "Ambience")
	for clip in CLIPS:
		effects[clip] = _voice(clip, "Effects")

func _voice(clip: String, bus: String) -> AudioStreamPlayer:
	var voice := AudioStreamPlayer.new()
	voice.name = clip
	voice.stream = load("res://assets/audio/%s.wav" % clip)
	voice.bus = bus
	voice.volume_linear = 0
	add_child(voice)
	return voice

func enter(next: Place) -> void:
	place = next
	memory_active = false
	if place == Place.TITLE:
		for voice in effects.values():
			voice.stop()
	update_mix()

func update_mix() -> void:
	if fade:
		fade.kill()
	fade = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	var quiet := 0.48 if GameManager.paused else 1.0
	var outside := place == Place.STREET
	var reflected := outside and GameManager.reflection_active
	_blend(score, quiet * (0.5 if place == Place.TITLE else (0.44 if reflected else 0.33)))
	_blend(window_rain, 0.0 if outside else quiet * 0.19)
	_blend(street_rain, quiet * (0.13 if reflected else 0.32) if outside and not memory_active else 0.0)

func _blend(voice: AudioStreamPlayer, gain: float) -> void:
	if not voice.playing:
		if gain <= 0:
			return
		voice.play()
	fade.tween_property(voice, "volume_linear", gain, 0.8)
	if gain <= 0:
		fade.tween_callback(voice.stop).set_delay(0.8)

func play(clip: String, speed := 1.0) -> void:
	var voice := effects[clip]
	voice.volume_linear = CLIPS[clip]
	voice.pitch_scale = speed
	voice.play()

func set_level(bus: String, value: int) -> void:
	var amount := clampi(value, 0, 100)
	levels[bus] = amount
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(index, amount == 0)
	AudioServer.set_bus_volume_linear(index, amount / 100.0)

func load_levels() -> void:
	var config := ConfigFile.new()
	var loaded := FileAccess.file_exists(settings_path) and config.load(settings_path) == OK
	for bus in DEFAULTS:
		var value: Variant = config.get_value("volume", bus, DEFAULTS[bus]) if loaded else DEFAULTS[bus]
		set_level(bus, value if value is int else DEFAULTS[bus])

func save_levels() -> Error:
	var config := ConfigFile.new()
	for bus in levels:
		config.set_value("volume", bus, levels[bus])
	return config.save(settings_path)

func _exit_tree() -> void:
	if not fade:
		return
	for voice: AudioStreamPlayer in get_children():
		voice.stop()
	# Godot releases looping WAV playbacks on the next mixer callback.
	# Only wait at shutdown, bounded even if the audio device was removed.
	OS.delay_msec(clampi(ceili(AudioServer.get_time_to_next_mix() * 1000.0) + 10, 10, 110))
