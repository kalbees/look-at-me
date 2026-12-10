extends PuzzleRotatable
class_name Dial

const STARTING_NUM: int = 1 
const NUM_TOWERS: int = 5 

@export var min_angle: float
@export var max_angle: float 
@export var towers: Array[TowerEntry]

var curr_tower: TowerEntry
var curr_num: int 
var unsnapped_rotation: float 

func _ready() -> void:
	curr_num = STARTING_NUM

func clamp_rotation(angle: float) -> float:
	return clampf(angle, min_angle, max_angle)

func get_notch() -> float:
	return deg_to_rad(max_angle - min_angle) / (NUM_TOWERS - 1)

func set_notch(num) -> void:
	var index = clampi(num, 1, NUM_TOWERS) - 1
	var target_angle = (deg_to_rad(min_angle) + index * get_notch())

	rotate_by(target_angle - unsnapped_rotation)

	unsnapped_rotation = curr_angle

func snap_rotation(angle: float) -> float:
	# Get min angle and notch radian step 
	var min_num = deg_to_rad(min_angle)
	var step = get_notch()

	# Clamp rotation to min/max + snap to notch
	var snapped_angle = clamp_rotation(min_num + snappedf(clamp_rotation(angle) - min_num, step))
	return snapped_angle 

func set_tower(num) -> void:
	var tower_num = clampi(num, 1, NUM_TOWERS) - 1
	var target_angle = (deg_to_rad(min_angle) + tower_num * get_notch())

	rotate_by(target_angle - unsnapped_rotation)
	
	unsnapped_rotation = curr_angle

func on_released() -> void:
	super() 
	
	unsnapped_rotation = curr_angle 
