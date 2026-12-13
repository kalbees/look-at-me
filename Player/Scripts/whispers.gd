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
	if audio_pool.is_empty():
		return 
		
	# Create randomized sound pool 
	for sound in audio_pool:
		audio_randomizer.add_stream(-1, sound)

	audio_randomizer.playback_mode = AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS
	audio_randomizer.random_pitch = 1.2
	audio_stream.stream = audio_randomizer

	timer.one_shot = true
	timer.timeout.connect(play_random_sound)
	timer.start(get_random_time())
	SignalBus.change_replay_time.connect(set_whisper_frequency)
	
func play_random_sound() -> void: 
	if audio_pool.is_empty():
		return
	
	var pos = get_random_position()
	audio_stream.global_position = player.global_position + pos 
	
	audio_stream.play()
	timer.start(get_random_time())

func set_audio_pool(audio: Array[AudioStream]) -> void: 
	while audio_randomizer.streams_count > 0:
		audio_randomizer.remove_stream(0)
	
	for sound in audio: 
		audio_randomizer.add_stream(-1, sound)
	
	audio_stream.stream = audio_randomizer 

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
	min_replay_time = min_freq 
	max_replay_time = max_freq
