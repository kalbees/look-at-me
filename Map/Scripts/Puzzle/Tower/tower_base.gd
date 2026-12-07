extends MeshInstance3D
class_name Tower

@export var tower: AudioStream
@export var audio_stream: AudioStreamPlayer3D

func _ready() -> void:
	audio_stream.stream = tower
	audio_stream.play()
