extends CharacterBody3D
class_name Player

@export var sensitivity: float = 0.005 
@export var walk_speed: float = 5.0
@export var run_speed: float = 10.0
@export var acceleration: float = 50.0 
@export var air_control = 5.0
@export var air_resistance = 2.0
@export var shadow_speed: float = 4.0

@export var head: Node3D
@export var camera: Camera3D
@export var ray: RayCast3D
@export var shadow: AnimatedSprite3D
@export var other_shadow: AnimatedSprite3D # copy of the first shadow and rotated for dimension 
@export var shadow_marker: Marker3D 

var curr_speed: float = 0.0
var movement_enabled: bool = true 
var in_puzzle: bool = false

var _last_collider = null

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	ray.collide_with_bodies = false
	
	# Set signals
	SignalBus.toggle_movement.connect(set_movement)
	SignalBus.puzzle_status.connect(set_puzzle_status)
	update_shadow_position()

func _unhandled_input(event: InputEvent) -> void:
	if not movement_enabled:
		return
	
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if movement_enabled:
			head.rotate_y(-event.relative.x * sensitivity)
			camera.rotate_x(-event.relative.y * sensitivity)
			camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-80), deg_to_rad(80))
			update_shadow_position()

func _physics_process(delta: float) -> void:
	# Stop all movement 
	if not movement_enabled:
		# On ground, stop all movement
		velocity.x = 0.0 
		velocity.z = 0.0 
		
		# In air, let player fall to the floor
		if not is_on_floor():
			velocity.y -= get_gravity().length() * delta 
		else: 
			velocity.y = 0.0
		
		move_and_slide()
		return 
	
	# Handle raycast
	var curr_collider = ray.get_collider()
	if curr_collider != _last_collider:
		if _last_collider == null and curr_collider != null:
			if not in_puzzle:
				SignalBus.can_interact_hover.emit()
		elif _last_collider != null and curr_collider == null:
			if not in_puzzle:
				SignalBus.stop_interact_hover.emit()
		_last_collider = curr_collider
	
	if Input.is_action_just_pressed("interact"):
		if ray.is_colliding():
			var collider = ray.get_collider()

			if collider is PuzzleInteractionArea:
				collider.interact(self)
				in_puzzle = true 
				SignalBus.stop_interact_hover.emit()
	
	# Handle gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Figure out if running or walking 
	if Input.is_action_pressed("run"):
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
	update_shadow_animation()
	update_shadow_position()

# Toggle if movement is available or not 
func set_movement(enabled: bool) -> void: 
	movement_enabled = enabled
	
	if not enabled:
		curr_speed = 0
		velocity = Vector3.ZERO

func set_puzzle_status(status: bool) -> void: 
	in_puzzle = status

# Change between idle/walking shadow 
func update_shadow_animation() -> void:
	var player_velocity = Vector2(velocity.x, velocity.z).length()
	
	if player_velocity > 0.1 and is_on_floor():
		pass
		if curr_speed == walk_speed:
			shadow.speed_scale = 1.0
		elif curr_speed == run_speed:
			shadow.speed_scale = 2.0
		shadow.play("walk")
		other_shadow.play("walk")
	else: 
		shadow.play("idle")
		other_shadow.play("idle")

func update_shadow_position() -> void:
	shadow_marker.global_rotation = Vector3(0.0,head.global_rotation.y,0.0)
