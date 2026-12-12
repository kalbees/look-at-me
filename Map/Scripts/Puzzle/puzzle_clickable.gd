extends PuzzleInteractable
class_name PuzzleClickable

var clicked: bool = false 

func on_clicked() -> void:
	clicked = true 

func on_held() -> void:
	pass
