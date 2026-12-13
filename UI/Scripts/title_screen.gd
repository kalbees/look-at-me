extends Control

@export var main_scene: PackedScene

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_button_pressed() -> void:
	DayManager.reset_game()
	SignalBus.fade_to_black.emit()
	get_tree().change_scene_to_packed(main_scene)
