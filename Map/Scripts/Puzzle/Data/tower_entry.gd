extends Node3D
class_name TowerEntry

var is_calibrated: bool = false 

func _ready() -> void:
	is_calibrated = determine_if_calibrated()

func calibrate_tower() -> void:
	if is_calibrated:
		return
	
	is_calibrated = true 

func determine_if_calibrated() -> bool:
	if randf() < 0.5:
		return false
	else:
		return true