extends PuzzleRotatable
class_name Dial

const STARTING_NUM: int = 1
const NUM_TOWERS: int = 5

@export var min_angle: float
@export var max_angle: float
@export var towers: Array[TowerEntry]
@export var audio_stream: AudioStreamPlayer3D
@export var dial: AudioStream
@export var calibrate: Calibrate

var curr_tower: TowerEntry
var curr_num: int
var unsnapped_rotation: float = 1.0

func _ready() -> void:
	curr_num = STARTING_NUM
	audio_stream.stream = dial 
	set_notch.call_deferred(curr_num)

func clamp_rotation(angle: float) -> float:
	return clampf(angle, deg_to_rad(min_angle), deg_to_rad(max_angle))

func get_notch() -> float:
	return deg_to_rad(max_angle - min_angle) / (NUM_TOWERS - 1)

func set_notch(num) -> void:
	var index = clampi(num, 1, NUM_TOWERS) - 1
	var target_angle = (deg_to_rad(max_angle) - index * get_notch())

	unsnapped_rotation = curr_angle
	rotate_by(target_angle - curr_angle)

	unsnapped_rotation = curr_angle

func snap_rotation(angle: float) -> float:
	# Get min angle and notch radian step 
	var min_num = deg_to_rad(min_angle)
	var step = get_notch()

	# Clamp rotation to min/max + snap to notch
	var snapped_angle = clamp_rotation(min_num + snappedf(clamp_rotation(angle) - min_num, step))
	audio_stream.play()
	return snapped_angle

func set_tower(num) -> void:
	var tower_num = clampi(num, 1, NUM_TOWERS) - 1
	var target_angle = (deg_to_rad(max_angle) - tower_num * get_notch())

	unsnapped_rotation = curr_angle
	rotate_by(target_angle - curr_angle)

	unsnapped_rotation = curr_angle

func rotate_by(angle) -> void:
	unsnapped_rotation = clamp_rotation(unsnapped_rotation + angle)
	var target_angle = unsnapped_rotation if is_rotating else snap_rotation(unsnapped_rotation)
	super(target_angle - curr_angle)
	var prev_num = curr_num
	curr_num = clampi(roundi((deg_to_rad(max_angle) - curr_angle) / get_notch()) + 1, 1, NUM_TOWERS)
	if curr_num <= towers.size():
		if curr_num != prev_num:
			if curr_tower != null:
				SignalBus.deselect_tower.emit(prev_num - 1)
			curr_tower = towers[curr_num - 1]
			SignalBus.select_tower.emit(curr_num - 1)
		if is_instance_valid(calibrate):
			calibrate.curr_tower = curr_tower

func on_released() -> void:
	super()
	rotate_by(0.0)

	unsnapped_rotation = curr_angle 
