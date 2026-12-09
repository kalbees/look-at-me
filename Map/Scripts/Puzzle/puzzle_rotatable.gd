extends PuzzleInteractable
class_name PuzzleRotatable

@export var original_position: Vector3
@export var rotation_direction: Vector3 = Vector3.FORWARD 
@export var rotation_sensitivity: float 
@export var rotating_pivot: Node3D

var current_camera: Camera3D
var is_rotating: bool = false
var rotation_plane: Plane
var prev_direction: Vector3 
var curr_direction: Vector3 
var global_direction_vector: Vector3

var curr_angle: float = 0.0 

func set_camera(camera) -> void:
	current_camera = camera

func on_clicked() -> void:
	if is_rotating or not interactable or not is_instance_valid(current_camera):
		return

	# Pivot = any node that determines the origin of rotation 
	var pivot = rotating_pivot.global_position
	global_direction_vector = (rotating_pivot.global_transform.basis * rotation_direction.normalized()).normalized()

	rotation_plane = Plane(global_direction_vector, pivot)
	var intersection_point = get_intersection()
	if intersection_point == null:
		return

	var direction = intersection_point - pivot

	prev_direction = direction.normalized() 
	is_rotating = true

func get_intersection() -> Variant:
	if not is_instance_valid(current_camera):
		return null

	var mouse_position = get_viewport().get_mouse_position()
	var origin = current_camera.project_ray_origin(mouse_position)
	var direction = current_camera.project_ray_normal(mouse_position)
	var intersection_point = rotation_plane.intersects_ray(origin, direction)

	return intersection_point

func on_dragged() -> void:
	if not is_rotating:
		return

	var intersection_point = get_intersection() 
	if intersection_point == null:
		return

	var direction = intersection_point - rotating_pivot.global_position
	curr_direction = direction.normalized() 

	var angle = prev_direction.signed_angle_to(curr_direction, global_direction_vector)
	angle *= rotation_sensitivity
	
	rotate_by(angle)

	prev_direction = curr_direction

func rotate_by(angle) -> void:
	rotating_pivot.rotate_object_local(rotation_direction.normalized(), angle)
	curr_angle += angle

func on_released() -> void:
	is_rotating = false 
