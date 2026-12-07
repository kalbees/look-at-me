extends Node3D
class_name PuzzleManager

var is_solved: bool = false

func check_solution() -> void:
	if is_solved:
		return
	
	if not check_solution_validity():
		return
	

func check_solution_validity() -> bool:
	return false 
