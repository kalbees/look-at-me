extends Area3D
class_name MoonTrigger

@export var moon: Sprite3D 
@export var moon_destroyed: Texture
@export var moon_camera: Camera3D
@export var player_camera: Camera3D 
@export var blow_up_sound: AudioStream
@export var audio_stream: AudioStreamPlayer3D

var moon_event: bool = false

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		if moon_event:
			# Prevent player movement
			body.movement_enabled = false 
			body.curr_speed = 0.0 
			# Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			SignalBus.cutscene_playing.emit()
			
			# Shake player camera, switch to moon camera 
			var moon_pos = moon_camera.global_position
			move_to_position(player_camera, moon_pos)
			moon_camera.make_current()
			
			# Wait a bit for suspense reasons
			await get_tree().create_timer(3.0).timeout
			
			# Blow up the moon!
			audio_stream.stream = blow_up_sound
			audio_stream.play() 
			await get_tree().create_timer(3.9).timeout
			moon.texture = moon_destroyed
			await get_tree().create_timer(8.94).timeout
			
			# Return player movement/autonomy (sudden)
			player_camera.make_current()
			SignalBus.cutscene_not_playing.emit()
			body.movement_enabled = true 
			body.curr_speed = 10.0

func move_to_position(curr_camera, target_pos) -> void:
	var tween = create_tween()

	tween.tween_property(curr_camera, "global_transform", target_pos, 5.0)
	tween.set_trans(tween.TRANS_SINE)
	tween.set_ease(tween.EASE_OUT)

	# Allow camera transition to play fully before starting puzzle
	await tween.finished