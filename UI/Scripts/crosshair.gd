extends Control
class_name Crosshair

var showing: bool = true 

func _ready() -> void:
	show()
	SignalBus.puzzle_status.connect(toggle_during_puzzle)
	SignalBus.fade_start.connect(toggle)
	SignalBus.fade_end.connect(toggle)
	SignalBus.cutscene_playing.connect(toggle)
	SignalBus.cutscene_not_playing.connect(toggle)

func _unhandled_input(event: InputEvent) -> void:
	# Hides/shows when the book is open or not 
	if event.is_action_pressed("book"):
		if visible:
			hide()
		else:
			show()
		
# Misleading function name, basically just hides/shows during puzzles 
func toggle_during_puzzle(status) -> void: 
	if status:
		hide()
	else:
		show()
		
# Hide/show during transition
func toggle() -> void:
	if showing: 
		hide() 
	else:
		show() 