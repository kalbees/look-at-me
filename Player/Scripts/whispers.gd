extends Node3D
class_name Whispers

@export var audio_pool: Array[AudioStream]
@export var audio_randomizer: AudioStreamRandomizer
@export var audio_stream: AudioStreamPlayer3D

@export var timer: Timer

@export var min_replay_time: float
@export var max_replay_time: float

@export var min_distance: float
@export var max_distance: float
@export var height_max: float
@export var player: Player

func _ready() -> void:
	if audio_randomizer == null:
		audio_randomizer = AudioStreamRandomizer.new()
	else:
		audio_randomizer = audio_randomizer.duplicate()

	# Create randomized sound pool 
	audio_randomizer.playback_mode = AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS
	audio_randomizer.random_pitch = 1.2
	audio_stream.stream = audio_randomizer

	timer.one_shot = true
	timer.stop()
	if not timer.timeout.is_connected(play_random_sound):
		timer.timeout.connect(play_random_sound)
	if not SignalBus.change_replay_time.is_connected(set_whisper_frequency):
		SignalBus.change_replay_time.connect(set_whisper_frequency)
	if not SignalBus.send_somni_audio.is_connected(set_audio_pool):
		SignalBus.send_somni_audio.connect(set_audio_pool)
	set_audio_pool(audio_pool)

func play_random_sound() -> void:
	if not can_play_whispers():
		return

	if not audio_stream.playing:
		var pos = get_random_position()
		audio_stream.global_position = player.global_position + pos
		audio_stream.play()
	timer.start(maxf(0.01, get_random_time()))

func set_audio_pool(audio: Array[AudioStream]) -> void:
	audio_pool = audio.duplicate()
	audio_stream.stop()
	while audio_randomizer.streams_count > 0:
		audio_randomizer.remove_stream(0)

	for sound in audio_pool:
		if sound != null:
			audio_randomizer.add_stream(-1, sound)

	audio_stream.stream = audio_randomizer
	update_timer()

func get_random_position() -> Vector3:
	# Random angle
	var angle = randf() * TAU

	# Random position away from the player 
	var distance = randf_range(min_distance, max_distance)
	var pos = Vector3(cos(angle) * distance, randf_range(-0.5, height_max), sin(angle) * distance)

	return pos

func get_random_time() -> float:
	return randf_range(min_replay_time, max_replay_time)

func set_whisper_frequency(min_freq, max_freq) -> void:
	min_replay_time = maxf(0.0, min_freq)
	max_replay_time = maxf(min_replay_time, max_freq)
	update_timer()

func can_play_whispers() -> bool:
	return max_replay_time > 0.0 and audio_randomizer.streams_count > 0 and is_instance_valid(player)

func update_timer() -> void:
	timer.stop()
	if can_play_whispers():
		timer.start(maxf(0.01, get_random_time()))
	else:
		audio_stream.stop()
