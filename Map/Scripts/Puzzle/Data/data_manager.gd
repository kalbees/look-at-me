extends PuzzleManager
class_name DataManager 

# All pieces of the computer that need to be interacted with 
@export var monitor: Monitor
@export var calibrate: Calibrate
@export var puzzle: PuzzleInteractionArea

func _ready() -> void:
	SignalBus.puzzle_piece_solved.connect(check_solution)
	is_solved = false 

	# Note: no code collision layer stuff. Implemented in editor this time

func check_solution() -> void:
	if is_solved: 
		return 
	
	if not check_solution_validity():
		return

	is_solved = true
	SignalBus.puzzle_solved.emit(puzzle) 
	
func check_solution_validity() -> bool:
	if not calibrate.solved:
		return false
	
	if not monitor.solved:
		return false 
	
	# Everything has been satisfied 
	SignalBus.puzzle_solved.emit(self) 
	return true
