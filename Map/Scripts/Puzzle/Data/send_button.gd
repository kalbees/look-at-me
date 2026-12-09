extends PuzzleClickable
class_name SendButton

@export var mesh: MeshInstance3D
@export var send: AudioStream
@export var audio_stream: AudioStreamPlayer3D

func _ready() -> void:
	solved = false

func on_clicked() -> void:
	if clicked or solved or not interactable:
		return

	clicked = true
	solved = true
	interactable = false
	SignalBus.readings_sent.emit()