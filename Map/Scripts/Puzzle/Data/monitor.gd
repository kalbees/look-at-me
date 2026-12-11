extends MeshInstance3D
class_name Monitor

@export var current_readings: PackedScene
@export var reading_marker: Marker3D
@export var readings: Array[Reading]
@export var send_button: SendButton
@export var map: Texture2D
@export var send: Texture2D

var cabin_day: bool = false
var single_day: bool = false
var land_day: bool = false 
var solved: bool = false
var ready_to_send: bool

func _ready() -> void:
	ready_to_send = false

	send_button.hide()
	send_button.collision.disabled = true 
	send_button.interactable = false

	if current_readings != null:
		var curr_readings = current_readings.instantiate()
		# Use marker to align the readings properly 
		reading_marker.add_child(curr_readings)
		curr_readings.transform = Transform3D.IDENTITY

		# Pick a random group of the available readings 
		var reading_groups = curr_readings.get_children()
		var available_groups = [] 
		for group in reading_groups:
			if not cabin_day and not single_day and not land_day:
				if group.is_in_group("normal_readings"):
					available_groups.append(group)
			elif cabin_day: 
				if group.is_in_group("cabin_readings"):
					available_groups.append(group)
			elif single_day:
				if group.is_in_group("single_reading"):
					available_groups.append(group)
			elif land_day:
				if group.is_in_group("land_reading"):
					available_groups.append(group)
		
		var num_groups = available_groups.size()

		if num_groups == 0:
			return

		var curr_group = randi_range(0, num_groups - 1)

		var selected_group = available_groups[curr_group]
		curr_readings.show()
		selected_group.show()
		for reading in selected_group.get_children():
			reading.show()

		# Get all the readings from the instantiated scene
		readings.assign(selected_group.get_children())
		for group in reading_groups:
			if group != selected_group:
				group.queue_free()

	SignalBus.puzzle_piece_solved.connect(check_readings)
	SignalBus.ready_to_send.connect(change_to_send)
	SignalBus.readings_sent.connect(send_readings)

func check_readings() -> bool:
	if ready_to_send or solved:
		return true
	if readings.is_empty():
		return false
	for reading in readings:
		if not reading.solved:
			return false

	ready_to_send = true
	for reading in readings:
		reading.hide() 
	SignalBus.ready_to_send.emit()
	return true

func change_to_send() -> void:
	send_button.show()
	send_button.collision.disabled = false 
	send_button.interactable = true

func send_readings() -> void:
	solved = true
	# Get current texture of the monitor 
	var material = get_active_material(0) as StandardMaterial3D

	if material:
		material.albedo_texture = send
	
	SignalBus.puzzle_piece_solved.emit()
	
