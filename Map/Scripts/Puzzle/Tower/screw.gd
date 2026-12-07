extends PuzzleClickable
class_name Screw

const ROTATION: float = 90.0

@export var mesh: MeshInstance3D
@export var tower_panel: TowerPanel
@export var loosened_depth: float = 0.03
@export var rotation_duration: float = 0.3
@export var screw: AudioStream
@export var audio_stream: AudioStreamPlayer3D

var original_position: Vector3
var original_rotation: Vector3
var is_loosened: bool

func initialize_screw() -> void:
	original_position = mesh.position
	original_rotation = mesh.rotation_degrees

	if tower_panel.is_loosened:
		is_loosened = true
		solved = false

		# Start at altered depth + rotation
		mesh.position.z += loosened_depth
		mesh.rotation_degrees.z += ROTATION
	else:
		is_loosened = false
		solved = true

func on_clicked() -> void:
	# Can't fix screws without fixing panel first 
	if tower_panel.is_loosened: 
		return 

	if not is_loosened:
		return
	
	# Fix screw
	move_screw()
	audio_stream.stream = screw
	audio_stream.play()
	is_loosened = false
	solved = true
	SignalBus.puzzle_piece_solved.emit()

func move_screw() -> void: 
	var tween = create_tween()
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(mesh, "position",original_position, rotation_duration)
	tween.tween_property(mesh, "rotation_degrees", original_rotation, rotation_duration)