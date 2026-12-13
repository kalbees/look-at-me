extends PuzzleClickable
class_name SendButton

@export var mesh: MeshInstance3D
@export var collision: CollisionShape3D 
@export var send: AudioStream
@export var audio_stream: AudioStreamPlayer3D

func _ready() -> void:
	solved = false
	audio_stream.stream = send

func on_clicked() -> void:
	if clicked or solved or not interactable:
		return

	clicked = true
	solved = true
	interactable = false
	audio_stream.play()
	hide()
	SignalBus.readings_sent.emit()
