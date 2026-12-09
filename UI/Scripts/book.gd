extends Control 
class_name Book

const MAX_NUM_TOWERS: int = 5

@export var notes: RichTextLabel
@export var progress: RichTextLabel 

var num_towers_fixed: int = 0
var data_sent: bool = false
var generator_fixed: bool = false 

func _ready() -> void:
	hide() 
	
	SignalBus.puzzle_solved.connect(update_progress)
	progress.bbcode_enabled = true 
	notes.bbcode_enabled = true 
	update_progress(PuzzleManager.new()) 

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("book"):
		if visible:
			hide()
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			SignalBus.toggle_movement.emit(true)
		else:
			show()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			SignalBus.toggle_movement.emit(false)
		get_viewport().set_input_as_handled()

func update_progress(puzzle) -> void: 
	# Add tutorial if relevant 
	
	
	# Update tracking variables
	if puzzle is TowerManager:
		num_towers_fixed = clampi(num_towers_fixed + 1, 0, MAX_NUM_TOWERS)
	elif puzzle is DataManager:
		data_sent = true
	elif puzzle is GeneratorManager:
		generator_fixed = true
		
	# Update text content
	progress.text = ""
	progress.text = "Towers fixed: {num_towers_fixed}/5\n".format({"num_towers_fixed": num_towers_fixed})
	if data_sent:
		progress.append_text("Data sent\n")
	else:
		progress.append_text("Data not sent\n")
	
	if generator_fixed:
		progress.append_text("Generator working\n")
	else:
		progress.append_text("Generator stopped\n")
