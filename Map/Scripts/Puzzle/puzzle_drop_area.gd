extends Area3D
class_name PuzzleDropArea

@export var accepted_draggable: PuzzleDraggable

var solved: bool = false

func _ready() -> void:
	SignalBus.draggable_dropped.connect(on_draggable_dropped)

func on_draggable_dropped(draggable: PuzzleDraggable) -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame

	if not is_instance_valid(draggable):
		return

	if can_accept(draggable) and overlaps_area(draggable):
		snap_draggable(draggable)

func _on_area_entered(_area) -> void:
	pass

func can_accept(draggable) -> bool:
	return draggable == accepted_draggable and not solved and not draggable.is_dragging

func snap_draggable(_draggable) -> void:
	# draggable.global_position = global_position
	# draggable.global_rotation = global_rotation

	solved = true
