extends Node
class_name DayManager

var current_day: int 
var day_data: Array[DayEvents]

var active_puzzles: Array[PuzzleInteractionArea]
var completed_puzzles: Array[PuzzleInteractionArea] = [] 
var can_end_day: bool 

func _ready() -> void:
	SignalBus.puzzle_solved.connect(on_puzzle_solved)
	SignalBus.day_ended.connect(get_next_day)
	SignalBus.day_started.connect(read_day_events)

func read_day_events(day) -> void:
	# Configure towers
	for status in day.tower_repaired_statuses:
		# TODO: figure out how to talk to towers i guess
		pass

	# Set computer texture
	SignalBus.change_computer_data.emit(day.computer_data_texture)

	# Handle visual/audio effects
	if day.somni_present:
		pass # TODO: make the guy exist i guess 

	

func on_puzzle_solved(puzzle) -> void:
	if puzzle in completed_puzzles:
		return
	
	completed_puzzles.append(puzzle)
	active_puzzles.erase(puzzle)
	
	check_day_completion()

func check_day_completion() -> void:
	if can_end_day:
		return
	
	if active_puzzles.size() == 0:
		can_end_day = true 
		SignalBus.all_puzzles_complete.emit()

func get_next_day(day) -> void: 
	current_day = day + 1
	
	# Day instead of day + 1 because of 0-indexed arr 
	SignalBus.day_started.emit(day_data[day])