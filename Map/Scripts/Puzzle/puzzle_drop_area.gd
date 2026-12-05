extends Area3D
class_name PuzzleDropArea

@export var accepted_draggable: PuzzleDraggable

var solved: bool = false 

func _ready() -> void:
	return

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if not solved:
			for area in get_overlapping_areas():
				if area == accepted_draggable:
					snap_draggable(area)
					break

func _on_area_entered(area) -> void:
	if area == accepted_draggable and not solved:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			snap_draggable(area)
			solved = true 

func snap_draggable(draggable) -> void: 
	draggable.global_position = global_position
	draggable.global_rotation = global_rotation
