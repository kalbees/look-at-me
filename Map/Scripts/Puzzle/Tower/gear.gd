extends PuzzleDraggable
class_name Gear

@export var spin: AudioStream
@export var place: AudioStream
@export var mesh: MeshInstance3D
@export var audio_stream: AudioStreamPlayer3D
@export var spin_speed: float = 10.0
@export var is_randomized: bool = true
@export var loosened_depth: float = 0.3
@export var transition_duration: float = 0.3

var is_broken: bool = false
var is_installed: bool = false
var is_spinning: bool
var tween: Tween

func _ready() -> void:
	is_spinning = false

	if is_randomized:
		is_broken = determine_if_broken()
		is_spinning = !is_broken
		if not is_broken:
			start_spinning()
			solved = true
			is_installed = true
		else:
			solved = false
			is_installed = true

	# Audio signal for looping forever
	audio_stream.finished.connect(on_audio_finished)

func on_clicked() -> void:
	if is_installed:
		if is_broken:
			SignalBus.remove_requested.emit(self)
		return
	super()

func install() -> void:
	is_installed = true
	is_dragging = false

	audio_stream.stream = place
	audio_stream.play()

	if is_broken:
		stop_spinning()
	else:
		start_spinning()
		solved = true

func uninstall() -> void:
	is_installed = false
	solved = false
	interactable = false
	stop_spinning()

	audio_stream.stream = place
	audio_stream.play()

	tween = create_tween()
	tween.tween_property(mesh,"position:z",mesh.position.z + loosened_depth,transition_duration)

	await tween.finished
	mesh.queue_free()
	queue_free()

func determine_if_broken() -> bool:
	if randf() < 0.5:
		return false
	else:
		return true

# # Override gear state
# func set_broken(status: bool) -> void:
# 	is_broken = status
# 	solved = not is_broken and is_installed
# 	if is_broken:
# 		stop_spinning()
# 	elif is_installed:
# 		start_spinning()

func start_spinning() -> void:
	if tween:
		stop_spinning()

	# Handle spin audio
	audio_stream.stream = spin
	audio_stream.play()

	# Spin forever unless stopped 
	tween = create_tween()
	tween.set_loops()
	tween.tween_property(mesh, "rotation:z", TAU, spin_speed).as_relative()
	is_spinning = true

func stop_spinning() -> void:
	audio_stream.stop()

	if tween:
		tween.kill()
		tween = null
		is_spinning = false

func on_audio_finished() -> void:
	audio_stream.stream_paused = false
	audio_stream.play()
