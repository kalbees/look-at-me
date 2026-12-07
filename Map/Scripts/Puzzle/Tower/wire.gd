extends PuzzleClickable
class_name Wire 

@export var broken_wire: MeshInstance3D 
@export var fixed_wire: MeshInstance3D 
@export var wire: AudioStream
@export var audio_stream: AudioStreamPlayer3D

var is_broken: bool 

func _ready() -> void:
	broken_wire.hide() 
	
	is_broken = determine_if_broken()
	
	if is_broken: 
		fixed_wire.hide()
		broken_wire.show()
		solved = false
		return
	
	solved = true 

func determine_if_broken() -> bool:
	if randf() < 0.5:
		return false
	else:
		return true

func on_clicked() -> void:
	if not is_broken:
		return 
	
	audio_stream.stream = wire
	audio_stream.play() 
	
	broken_wire.hide() 
	fixed_wire.show()
	is_broken = false 
	solved = true
	SignalBus.puzzle_piece_solved.emit()
