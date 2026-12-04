extends Area3D
class_name PuzzleInteractionArea

@export var puzzle_camera: Camera3D 
@export var camera_position: Vector3
@export var transition_duration: float 

var player: Player 
var player_camera: Camera3D 

var camera_moving: bool = false 

func _ready() -> void:
	SignalBus.puzzle_interacted.connect(interact)

func interact(interactor: Player) -> void:
	player = interactor 
	player_camera = player.camera

func enter_puzzle() -> void: 
	# Start camera position at the player camera
	puzzle_camera.global_transform = player_camera.global_transform
	
	# Prevent player movement 
	SignalBus.toggle_movement.emit(false)
	
	# Make puzzle camera current camera, then move to position
	puzzle_camera.make_current()
	move_to_position() 
	
	# Start puzzle

func move_to_position() -> void: 
	var tween = create_tween()
	
	tween.tween_property(self, "global_transform", camera_position, transition_duration)
	tween.set_trans(tween.TRANS_SINE)
	tween.set_ease(tween.EASE_OUT)
	
	# Allow camera transition to play fully before starting puzzle
	await tween.finished 
