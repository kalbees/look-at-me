extends PuzzleClickable
class_name Calibrate

@export var mesh: MeshInstance3D
@export var calibrate: AudioStream
@export var audio_stream: AudioStreamPlayer3D
@export var button_depth: float = -0.005
@export var animation_duration: float = 0.1
@export var towers: Array[TowerEntry]

var curr_tower: TowerEntry
var original_position: Vector3

func _ready() -> void:
	original_position = mesh.position
	solved = false
	audio_stream.stream = calibrate
	
	for i in range(towers.size()):
		towers[i].tower_number = i
	
	if not towers.is_empty():
		curr_tower = towers[0]
	
	check_all_calibrated.call_deferred()

func on_clicked() -> void:
	if clicked or solved or not interactable:
		return

	if curr_tower != null:
		if curr_tower.is_calibrated:
			return
		else:
			press_button()
			curr_tower.calibrate_tower()
			check_all_calibrated()

func check_all_calibrated() -> bool:
	if solved:
		return true
	if towers.is_empty():
		return false
	for tower in towers:
		if not tower.is_calibrated:
			return false

	solved = true
	interactable = false
	SignalBus.puzzle_piece_solved.emit()
	return true

func press_button() -> void:
	clicked = true
	audio_stream.play()
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_SINE)

	tween.tween_property(mesh, "position:x", original_position.x + button_depth, animation_duration)
	tween.tween_property(mesh, "position:x", original_position.x, animation_duration)
	await tween.finished
	clicked = false
	
