extends Area3D
class_name MoonTrigger

@export var moon_camera: Camera3D

var moon_event: bool = false

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		if moon_event:
			pass 
			# Prevent player movement
			body.movement_enabled = false 
			body.curr_speed = 0.0 
			# Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			SignalBus.cutscene_playing.emit()
			
			# Shake player camera, switch to moon camera 
			moon_camera.make_current()
			
			# Return player movement/autonomy
