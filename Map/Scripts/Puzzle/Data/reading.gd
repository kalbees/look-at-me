extends PuzzleClickable
class_name Reading

@export var mesh: MeshInstance3D
@export var reading: AudioStream
@export var audio_stream: AudioStreamPlayer3D

func _ready() -> void:
	clicked = false 
	solved = false
	audio_stream.stream = reading 

func on_clicked() -> void:
	if clicked or solved or not interactable:
		return

	clicked = true
	solved = true
	interactable = false
	SignalBus.puzzle_piece_solved.emit()
	audio_stream.play() 
	select_reading() 

func select_reading() -> void:
	# Turn the selected reading green 
	var green_mat = StandardMaterial3D.new()
	green_mat.albedo_color = Color.GREEN 
	green_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material_override = green_mat
