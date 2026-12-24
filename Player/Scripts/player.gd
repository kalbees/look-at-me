extends CharacterBody3D
class_name Player

const STEP_FRAMES: Dictionary[String, Array] = {"walk" : [1, 4]}

@export var sensitivity: float = 0.005
@export var walk_speed: float = 10.0
@export var run_speed: float = 15.0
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
@export var footsteps: AudioStreamPlayer3D
@export var material_ray: RayCast3D
@export var surface_streams: Dictionary[String, AudioStreamRandomizer] = {}
@export var default_stream: AudioStreamRandomizer

var curr_speed: float = 0.0
var movement_enabled: bool = true
var in_puzzle: bool = false
var fading: bool = false
var in_cutscene: bool = false

const LAKE_THOUGHTS = ["I don't care.", "It doesn't matter anymore.", "I need to go to the lake.", "No one's going to care.", "I'm going to the lake."]

var _last_collider = null

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	ray.collide_with_bodies = false
	ray.collide_with_areas = true

	# Set signals
	SignalBus.toggle_movement.connect(set_movement)
	SignalBus.puzzle_status.connect(set_puzzle_status)
	SignalBus.fade_start.connect(on_fade_start)
	SignalBus.fade_end.connect(on_fade_end)
	SignalBus.cutscene_playing.connect(on_cutscene_start)
	SignalBus.cutscene_not_playing.connect(on_cutscene_end)
	SignalBus.change_player_movement.connect(change_speed)
	update_shadow_position()

func _unhandled_input(event: InputEvent) -> void:
	if not movement_enabled or fading or in_cutscene or DayManager.transitioning:
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if movement_enabled:
			head.rotate_y(-event.relative.x * sensitivity)
			camera.rotate_x(-event.relative.y * sensitivity)
			camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-80), deg_to_rad(80))
			update_shadow_position()

func _physics_process(delta: float) -> void:
	# Stop all movement 
	if not movement_enabled or fading or in_cutscene or DayManager.transitioning:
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
	var curr_collider = ray.get_collider() if ray.is_colliding() else null
	var looking_at_lake: bool = is_instance_valid(curr_collider) and curr_collider.is_in_group("restricted_lake")
	if not (curr_collider is PuzzleInteractionArea or curr_collider is InteractionArea or looking_at_lake):
		curr_collider = null

	if DayManager.lake_time:
		if _last_collider != null:
			_last_collider = null
			SignalBus.stop_interact_hover.emit()
	elif not in_puzzle and curr_collider != _last_collider:
		_last_collider = curr_collider
		if looking_at_lake:
			SignalBus.stop_interact_hover.emit()
			SignalBus.thought.emit("I'm not allowed to go there.")
		elif is_instance_valid(curr_collider):
			SignalBus.can_interact_hover.emit(curr_collider)
		else:
			SignalBus.stop_interact_hover.emit()

	if not in_puzzle and Input.is_action_just_pressed("interact"):
		if DayManager.lake_time:
			if is_instance_valid(curr_collider):
				SignalBus.thought.emit("[shake rate=20.0 level=5 connected=1]" + LAKE_THOUGHTS.pick_random() + "[/shake]")
		elif curr_collider is PuzzleInteractionArea:
			curr_collider.interact(self)
		elif curr_collider is InteractionArea:
			curr_collider.interact()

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

	var anim = shadow.animation
	if anim in STEP_FRAMES and shadow.frame in STEP_FRAMES[anim]:
		footsteps.stream = get_surface_audio()
		footsteps.play()

# Toggle if movement is available or not 
func set_movement(enabled: bool) -> void:
	movement_enabled = enabled
	_last_collider = null

	if not enabled:
		SignalBus.stop_interact_hover.emit()
		curr_speed = 0
		velocity = Vector3.ZERO
	else:
		restore_mouse.call_deferred()

func restore_mouse() -> void:
	if movement_enabled and not in_puzzle and not fading and not in_cutscene and not DayManager.transitioning:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func on_fade_start() -> void:
	fading = true
	SignalBus.stop_interact_hover.emit()

func on_fade_end() -> void:
	fading = false
	_last_collider = null
	restore_mouse.call_deferred()

func on_cutscene_start() -> void:
	in_cutscene = true
	SignalBus.stop_interact_hover.emit()

func on_cutscene_end() -> void:
	in_cutscene = false
	_last_collider = null
	restore_mouse.call_deferred()

func set_puzzle_status(status: bool) -> void:
	in_puzzle = status
	_last_collider = null
	if status:
		SignalBus.stop_interact_hover.emit()
	else:
		restore_mouse.call_deferred()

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

# Change audio depending on the surface the player is walking on
func get_surface_audio() -> AudioStreamRandomizer:
	if material_ray.is_colliding():
		var collider = material_ray.get_collider()
		if collider:
			for surface_name in surface_streams:
				if collider.is_in_group("snow"):
					return surface_streams["snow"]
				if collider.is_in_group("cabin"):
					return surface_streams["cabin"]
				if collider.is_in_group("lake"):
					return surface_streams["lake"]
	return default_stream

func change_speed(speed) -> void:
	walk_speed = speed
	run_speed = speed 
