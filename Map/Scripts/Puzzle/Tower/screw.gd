extends PuzzleClickable
class_name Screw

const ROTATION: float = 90.0

@export var loosened_depth: float
@export var rotation_duration: float = 0.3

var original_position: Vector3
var panel_loosened: bool
var is_loosened: bool 

func _ready() -> void:
	original_position = global_position
	# Parent is panel
	var tower_panel = get_parent()
	if tower_panel.is_loosened: 
		panel_loosened = true 
	
	if panel_loosened:
		is_loosened = true 
		# Start at altered depth + rotation 
		global_position += Vector3(0, 0, -loosened_depth)
		rotation_degrees.z += ROTATION 
	else:
		is_loosened = false 

func on_clicked() -> void:
	# Can't fix screws without fixing panel first 
	if panel_loosened: 
		return 

	if not is_loosened:
		return
	
	# Fix screw
	move_screw()
	is_loosened = false

func move_screw() -> void: 
	var tween = create_tween()
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(self, "rotation_degrees:y", rotation_degrees.y - ROTATION, rotation_duration)

	tween.tween_property(self, "position:z", position.z + loosened_depth, rotation_duration)
