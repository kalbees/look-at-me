extends Area3D
class_name LakeTrigger

@export var lake_sound: AudioStream
@export var audio_stream: AudioStreamPlayer3D

# Player can't get here until the lake event
func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		if DayManager.lake_time:
			# Prevent player movement
			body.movement_enabled = false
			body.curr_speed = 0.0
			var master_bus = AudioServer.get_bus_index("Master")
			AudioServer.set_bus_mute(master_bus, true)
			await FadeTransition.fade_in(5.0)
			audio_stream.stream = lake_sound
			audio_stream.play() 
			await audio_stream.finished
			get_tree().quit()
