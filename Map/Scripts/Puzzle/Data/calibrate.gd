extends PuzzleClickable
class_name Calibrate

@export var mesh: MeshInstance3D
@export var calibrate: AudioStream
@export var audio_stream: AudioStreamPlayer3D
@export var button_depth: float = -0.03
@export var animation_duration: float = 0.1 
@export var towers: Array[TowerEntry] 

var curr_tower: TowerEntry
var original_position: Vector3 

func _ready() -> void:
	original_position = mesh.position
	solved = false 

func on_clicked() -> void:
	if clicked:
		return

	if curr_tower != null: 
		if curr_tower.is_calibrated:
			return
		else:
			press_button()
			curr_tower.calibrate_tower()

func check_all_calibrated() -> bool:
	for tower in towers:
		if not tower.is_calibrated:
			return false 
	
	solved = true 
	interactable = false 
	return true

func press_button() -> void: 
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_SINE)
	
	tween.tween_property(mesh, "position:z", button_depth, animation_duration)
	tween.tween_property(mesh, "position:z", original_position, animation_duration)
	
