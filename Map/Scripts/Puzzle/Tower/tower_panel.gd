extends PuzzleClickable
class_name TowerPanel

const ROTATION: float = 60.0

@export var rotation_duration: float = 0.5

var original_position: Vector3
var is_loosened: bool 

func _ready() -> void: 
	original_position = global_position
	is_loosened = determine_if_loosened()
	if is_loosened:
		pass 

func determine_if_loosened() -> bool:
	if randf() < 0.5:
		return false
	else:
		return true

func on_clicked() -> void:
	if not is_loosened:
		return
	
	# Fix screw
	move_panel()
	is_loosened = false

func move_panel() -> void:
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(self, "rotation_degrees:y", rotation_degrees.y - ROTATION, rotation_duration)
