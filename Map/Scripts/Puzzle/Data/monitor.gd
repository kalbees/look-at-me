extends MeshInstance3D
class_name Monitor

@export var current_readings: PackedScene
@export var readings: Array[Reading]
@export var send_button: SendButton
@export var map: Texture2D
@export var send: Texture2D

var solved: bool = false
var ready_to_send: bool 

func _ready() -> void:
	ready_to_send = false
	
	send_button.hide() 

	if current_readings != null:
		var curr_readings = current_readings.instantiate()
		add_child(curr_readings)
	
	# Pick a random group of the available readings 
		var reading_groups = curr_readings.get_children()
		var num_groups = reading_groups.size()

		var curr_group = randi_range(0, num_groups - 1)
		
		var selected_group = reading_groups[curr_group]
	
	# Get all the readings from the instantiated scene
		readings = selected_group.get_children() as Array[Reading]

	SignalBus.puzzle_piece_solved.connect(check_readings)
	SignalBus.ready_to_send.connect(change_to_send)
	SignalBus.readings_sent.connect(send_readings)

func check_readings() -> bool:
	for reading in readings: 
		if not reading.solved:
			return false 
	
	SignalBus.ready_to_send.emit()
	return true 

func change_to_send() -> void:
	# Get current texture of the monitor 
	var material = get_active_material(0) as StandardMaterial3D

	if material:
		material.albedo_texture = send
	
	send_button.show() 

func send_readings() -> void:
	solved = true 
	
