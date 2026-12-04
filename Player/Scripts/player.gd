extends CharacterBody3D
class_name Player

@export var sensitivity: float = 0.005 
@export var walk_speed: float = 5.0
@export var run_speed: float = 10.0 
@export var acceleration: float = 50.0 
@export var air_control = 5.0
@export var air_resistance = 2.0

@export var head: Node3D
@export var camera: Camera3D

var curr_speed: float = 0.0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		head.rotate_y(-event.relative.x * sensitivity)
		camera.rotate_x(-event.relative.y * sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-80), deg_to_rad(80))

func _physics_process(delta: float) -> void:
	# Handle gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Figure out if running or walking 
	if Input.is_action_just_pressed("run"):
		curr_speed = run_speed
	else: 
		curr_speed = walk_speed

	# Get input direction
	var input_direction = Input.get_vector("left", "right", "forward", "backward")
	var direction = (head.transform.basis * Vector3(input_direction.x, 0, input_direction.y)).normalized()
	
	# Calculate movement
	var target_velocity = direction * curr_speed
	var horizontal_velocity = Vector3(velocity.x, 0, velocity.z)
	
	# Handle ground vs air movement
	if is_on_floor():
		horizontal_velocity = horizontal_velocity.move_toward(target_velocity, acceleration * delta)
		velocity.x = horizontal_velocity.x
		velocity.z = horizontal_velocity.z
	else:
		if direction:
			horizontal_velocity = horizontal_velocity.move_toward(target_velocity, air_control * delta)
		
		horizontal_velocity = horizontal_velocity.move_toward(Vector3.ZERO, air_resistance * delta)
		velocity.x = horizontal_velocity.x
		velocity.z = horizontal_velocity.z
	
	move_and_slide()
