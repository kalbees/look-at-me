extends Control
class_name Crosshair

func _ready() -> void:
	show()
	SignalBus.puzzle_status.connect(toggle_during_puzzle)

func _unhandled_input(event: InputEvent) -> void:
	# Hides/shows when the book is open or not 
	if event.is_action_pressed("book"):
		if visible:
			hide()
		else:
			show()
		get_viewport().set_input_as_handled()
		
# Misleading function name, basically just hides/shows during puzzles 
func toggle_during_puzzle(status) -> void: 
	if status:
		hide()
	else:
		show()