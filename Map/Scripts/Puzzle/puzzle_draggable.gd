extends PuzzleInteractable
class_name PuzzleDraggable

@export var original_position: Vector3

var current_camera: Camera3D
var is_dragging: bool = false 
var drag_offset: Vector3 = Vector3.ZERO
var drag_plane: Plane

func _ready() -> void:
	original_position = global_position

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		pass

func set_camera(camera) -> void:
	current_camera = camera

func on_clicked() -> void: 
	if is_dragging or not interactable or not is_instance_valid(current_camera):
		return
		
	# Create a plane at the end of the length of the ray cast
	var normal = current_camera.global_transform.basis.z.normalized()
	drag_plane = Plane(normal, global_position)
	var intersection_point = get_intersection()
	if intersection_point == null:
		return
	drag_offset = global_position - intersection_point
	is_dragging = true

func on_dragged() -> void:
	if not is_dragging:
		return
	var intersection_point = get_intersection()
	if intersection_point != null:
		global_position = intersection_point + drag_offset

func on_released() -> void: 
	if not is_dragging:
		return
	cancel_drag()
	SignalBus.draggable_dropped.emit(self)

func get_intersection() -> Variant:
	if not is_instance_valid(current_camera):
		return null
	
	var mouse_position = get_viewport().get_mouse_position()
	var origin = current_camera.project_ray_origin(mouse_position)
	var direction = current_camera.project_ray_normal(mouse_position)
	var intersection_point = drag_plane.intersects_ray(origin, direction)
	
	return intersection_point

func cancel_drag() -> void:
	is_dragging = false

func reset_status() -> void:
	cancel_drag() 
	position = original_position
