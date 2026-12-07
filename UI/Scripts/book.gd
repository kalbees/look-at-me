extends Control 
class_name Book

func _ready() -> void:
	hide() 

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
