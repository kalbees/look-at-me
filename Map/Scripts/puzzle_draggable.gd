extends Area3D
class_name PuzzleDraggable

@export var original_position: Vector3

var current_camera: Camera3D = get_viewport().get_camera_3d()
var drag_plane: Plane
var is_dragging: bool = false 
var drag_offset: Vector3 = Vector3.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		pass 

func on_clicked() -> void: 
	pass 
	# Create a plane at the end of the length of the ray cast
	var normal = -current_camera.global_transform.basis.z.normalized()
	
	# TODO: ADD THE DAMN POSITION 
	drag_plane = Plane(normal, )

	# Plane will be used to essentially clamp all 3D movement to 2D

func on_dragged() -> void:
	if not is_dragging: 
		return 
	
	var mouse_position = get_viewport().get_mouse_position()
	var current_camera = get_viewport().get_camera_3d()
	
	var origin = current_camera.project_ray_origin(mouse_position)
	var direction  = current_camera.project_ray_normal(mouse_position)
	
	
