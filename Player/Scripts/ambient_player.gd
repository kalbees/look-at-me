extends AudioStreamPlayer3D

@export var wind: AudioStream
@export var somni_ambient: AudioStream

func _ready() -> void:
	SignalBus.change_somni_ambient.connect(change_to_somni)
	SignalBus.change_wind_ambient.connect(change_to_wind)

func change_to_somni() -> void:
	stream = somni_ambient
	play()

func change_to_wind() -> void:
	stream = wind
	play()
