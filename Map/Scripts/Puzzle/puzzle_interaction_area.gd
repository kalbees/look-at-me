extends Area3D
class_name PuzzleInteractionArea

@export var puzzle_camera: Camera3D 
@export var camera_transform: Transform3D
@export var transition_duration: float 
@export var ray_length: float = 5.0 
@export_flags_3d_physics var detection_mask: int = 8

var player: Player 
var player_camera: Camera3D 

var held_object: PuzzleDraggable
var clicked: bool = false 

var camera_moving: bool = false 
var in_puzzle: bool = false 

func _ready() -> void:
	camera_transform = puzzle_camera.global_transform

func _input(event: InputEvent) -> void:
	if not in_puzzle or camera_moving:
		return

	if event.is_action_pressed("escape"):
		exit_puzzle()

func _physics_process(_delta: float) -> void:
	if not in_puzzle or camera_moving:
		return
		
	var pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if not pressed:
		clicked = true 
		if is_instance_valid(held_object):
			var released = held_object
			held_object = null
			released.on_released()
		return
	if is_instance_valid(held_object):
		held_object.on_dragged()
		return
	if not clicked:
		return
	
	clicked = false 
	var result = raycast_mouse()
	if not result.is_empty():
		var collider = result.get("collider")
		if collider is PuzzleInteractable:
			if not collider.interactable:
				return
			if not is_ancestor_of(collider):
				return
			if collider is PuzzleDraggable:
				collider.set_camera(puzzle_camera)
				collider.on_clicked()
				if collider.is_dragging:
					held_object = collider
			else:
				collider.on_clicked()

func interact(interactor: Player) -> void:
	player = interactor 
	player_camera = player.camera
	enter_puzzle()

func enter_puzzle() -> void: 
	if in_puzzle:
		return
	
	# Start camera position at the player camera
	puzzle_camera.global_transform = player_camera.global_transform
	
	# Prevent player movement 
	SignalBus.toggle_movement.emit(false)
	
	# Make puzzle camera current camera, then move to position
	puzzle_camera.make_current()
	await move_to_position(puzzle_camera, camera_transform) 
	
	# Ensure all following puzzle items reference the same camera
	for child in get_children():
		if child is PuzzleInteractable:
			child.set_camera(puzzle_camera)
	
	# Start puzzle
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	clicked = not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	in_puzzle = true

func move_to_position(curr_camera, target_pos) -> void: 
	camera_moving = true
	var tween = create_tween()
	
	tween.tween_property(curr_camera, "global_transform", target_pos, transition_duration)
	tween.set_trans(tween.TRANS_SINE)
	tween.set_ease(tween.EASE_OUT)
	
	# Allow camera transition to play fully before starting puzzle
	await tween.finished 
	camera_moving = false 

func raycast_mouse() -> Dictionary: 
	# Create ray from mouse position 
	var mouse_position = get_viewport().get_mouse_position()
	var origin = puzzle_camera.project_ray_origin(mouse_position)
	var ray_end = origin + puzzle_camera.project_ray_normal(mouse_position) * ray_length
	var query = PhysicsRayQueryParameters3D.create(origin, ray_end)
	query.collide_with_areas = true 
	query.collide_with_bodies = false 
	query.exclude = [get_rid()]
	
	# Get ray intersections 
	var result = get_world_3d().direct_space_state.intersect_ray(query)
	return result

func exit_puzzle() -> void: 
	# move_to_position() but backwards (puzzle -> player)
	await move_to_position(puzzle_camera, player_camera.global_transform)
	
	# Return player control 
	player_camera.make_current()
	SignalBus.toggle_movement.emit(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	in_puzzle = false 

func reset_puzzle() -> void: 
	return 
