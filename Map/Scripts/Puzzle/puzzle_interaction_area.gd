extends Area3D
class_name PuzzleInteractionArea

@export var puzzle_camera: Camera3D
@export var camera_transform: Transform3D
@export var collision: CollisionShape3D
@export var transition_duration: float = 0.5
@export var ray_length: float = 5.0
@export_flags_3d_physics var puzzle_collision_mask: int = 8

var player: Player
var player_camera: Camera3D

var held_object: PuzzleInteractable
var clicked: bool = false
var can_interact: bool = true
var camera_moving: bool = false
var in_puzzle: bool = false

func _ready() -> void:
	camera_transform = puzzle_camera.global_transform
	SignalBus.puzzle_solved.connect(solve_puzzle)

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
			if collider is PuzzleDraggable or collider is PuzzleRotatable:
				collider.set_camera(puzzle_camera)
				collider.on_clicked()
				if (collider is PuzzleDraggable and collider.is_dragging) or (collider is PuzzleRotatable and collider.is_rotating):
					held_object = collider
			else:
				collider.on_clicked()

func interact(interactor: Player) -> void:
	if not can_interact:
		SignalBus.already_solved.emit()
		return

	if in_puzzle or camera_moving:
		return

	player = interactor
	player_camera = player.camera
	enter_puzzle()

func enter_puzzle() -> void:
	if in_puzzle:
		return

	# Disable collision from area
	collision.disabled = true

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
	SignalBus.puzzle_status.emit(true)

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
	query.collision_mask = puzzle_collision_mask
	query.hit_from_inside = true

	# Get ray intersections 
	var result = get_world_3d().direct_space_state.intersect_ray(query)
	return result

func exit_puzzle() -> void:
	if not in_puzzle or camera_moving or not is_instance_valid(player_camera):
		return

	# Block recursive exits when releasing an object completes the puzzle
	camera_moving = true
	if is_instance_valid(held_object):
		var released = held_object
		held_object = null
		released.on_released()

	collision.disabled = false

	# move_to_position() but backwards (puzzle -> player)
	await move_to_position(puzzle_camera, player_camera.global_transform)

	# Return player control 
	player_camera.make_current()
	SignalBus.toggle_movement.emit(true)
	in_puzzle = false
	SignalBus.puzzle_status.emit(false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func reset_puzzle() -> void:
	return

func solve_puzzle(puzzle) -> void:
	if puzzle != self:
		return

	can_interact = false
	if not in_puzzle or camera_moving:
		return

	exit_puzzle()
