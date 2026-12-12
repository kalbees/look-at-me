extends PuzzleClickable
class_name Lever

const ROTATION: float = 90.0

@export var mesh: MeshInstance3D
@export var lever: AudioStream 
@export var audio_stream: AudioStreamPlayer3D 
@export var rotation_duration: float = 1.5 

var original_position: Vector3 

func _ready() -> void:
	original_position = global_position
	solved = false 

func on_clicked() -> void:
	if clicked or solved or not interactable:
		return
	
	clicked = true 
	solved = true
	interactable = false
	SignalBus.puzzle_piece_solved.emit()
	rotate_lever()

func rotate_lever() -> void: 
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(mesh, "rotation_degrees:y", rotation_degrees.y + ROTATION, rotation_duration)
