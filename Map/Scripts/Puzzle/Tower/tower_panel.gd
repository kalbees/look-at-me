extends PuzzleClickable
class_name TowerPanel

const ROTATION: float = 15.0

@export var mesh: MeshInstance3D
@export var panel: AudioStream
@export var collision: CollisionShape3D
@export var audio_stream: AudioStreamPlayer3D
@export var rotation_duration: float = 0.5
@export var screws: Array[Screw] 

var original_position: Vector3
var original_rotation: Vector3
var is_loosened: bool 

func _ready() -> void: 
	original_position = global_position
	original_rotation = mesh.rotation_degrees
	is_loosened = determine_if_loosened()
	solved = not is_loosened
	
	initialize_panel.call_deferred()

func initialize_panel() -> void: 
	for screw in screws:
		if screw != null: 
			screw.mesh.reparent(mesh, true)

	if is_loosened:
		solved = false 
		mesh.rotation_degrees.z -= ROTATION
	
	# Change screw status after determining whether the panel is loosened 
	for screw in screws: 
		if screw != null:
			screw.initialize_screw()

func determine_if_loosened() -> bool:
	if randf() < 0.5:
		return false
	else:
		return true

func on_clicked() -> void:
	if not is_loosened:
		return
	
	# Fix panel
	move_panel()
	is_loosened = false
	interactable = false
	collision.disabled = true
	solved = true
	SignalBus.puzzle_piece_solved.emit()

func move_panel() -> void:
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_parallel(true)
	
	tween.tween_property(mesh, "rotation_degrees:z", original_rotation.z, rotation_duration)
