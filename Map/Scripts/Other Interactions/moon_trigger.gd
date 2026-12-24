extends Area3D
class_name MoonTrigger

@export var moon: Sprite3D
@export var moon_destroyed: Texture
@export var moon_camera: Camera3D
@export var player_camera: Camera3D
@export var blow_up_sound: AudioStream
@export var audio_stream: AudioStreamPlayer3D

var player_cam_transform = Transform3D.IDENTITY
var base_offset = Vector3.ZERO
var base_rotation = Vector3.ZERO
var max_offset = Vector3(0.12, 0.09, 0.05)
var noise_y = 0.0
var max_roll = 0.025
var trauma = 0.0
var trauma_power = 2
var noise = FastNoiseLite.new()

var moon_event: bool = false
var cutscene_running: bool = false

func _ready() -> void:
	noise.seed = randi()
	noise.frequency = 0.15
	noise.fractal_octaves = 2
	SignalBus.start_moon_event.connect(trigger_moon_event)

func _process(delta: float) -> void:
	if not cutscene_running:
		return
	if trauma > 0.0:
		noise_y += delta * 120.0
		moon_camera.position = base_offset + shake()
		moon_camera.rotation = base_rotation + Vector3(0.0, 0.0, max_roll * pow(trauma, trauma_power) * noise.get_noise_2d(300.0, noise_y))
	else:
		moon_camera.position = base_offset
		moon_camera.rotation = base_rotation

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		if moon_event and not cutscene_running:
			player_cam_transform = player_camera.transform
			cutscene_running = true
			base_offset = moon_camera.position
			base_rotation = moon_camera.rotation
			trauma = 0.0
			# Prevent player movement
			body.movement_enabled = false
			body.curr_speed = 0.0
			# Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			SignalBus.cutscene_playing.emit()

			# Shake player camera, switch to moon camera 
			var moon_pos = moon_camera.global_position
			var moon_rotation = moon_camera.global_basis.get_rotation_quaternion()
			await move_to_position(player_camera, moon_pos, moon_rotation)
			moon_camera.make_current()

			# Wait a bit for suspense reasons
			await get_tree().create_timer(3.0).timeout
			var tween = create_tween()
			tween.tween_property(self, "trauma", 2.0, 3.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

			# Blow up the moon!
			audio_stream.stream = blow_up_sound
			audio_stream.play()
			await get_tree().create_timer(3.9).timeout
			moon.texture = moon_destroyed
			var explosion_tween = create_tween()
			explosion_tween.tween_property(self, "trauma", 5.0, 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			explosion_tween.tween_property(self, "trauma", 0.0, 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			await get_tree().create_timer(8.94).timeout

			# Return player movement/autonomy (sudden)
			cutscene_running = false
			trauma = 0.0
			moon_camera.position = base_offset
			moon_camera.rotation = base_rotation
			player_camera.transform = player_cam_transform
			player_camera.make_current()
			SignalBus.cutscene_not_playing.emit()
			body.movement_enabled = true
			body.curr_speed = 10.0
			moon_event = false
			get_tree().call_group("day_manager", "trigger_moon_event")

func move_to_position(curr_camera, target_pos, target_rotation) -> void:
	var start_rotation = curr_camera.global_basis.get_rotation_quaternion()
	var tween = create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(curr_camera, "global_position", target_pos, 1.0)
	tween.tween_method(func(weight: float):
		curr_camera.global_basis = Basis(start_rotation.slerp(target_rotation, weight))
			, 0.0, 1.0, 1.0)

	# Allow camera transition to play fully before starting puzzle
	await tween.finished

func shake() -> Vector3:
	var amount = pow(trauma, trauma_power)
	var cam_offset_x = max_offset.x * amount * noise.get_noise_2d(0.0, noise_y)
	var cam_offset_y = max_offset.y * amount * noise.get_noise_2d(100.0, noise_y)
	var cam_offset_z = max_offset.z * amount * noise.get_noise_2d(200.0, noise_y)
	return Basis.from_euler(base_rotation) * Vector3(cam_offset_x, cam_offset_y, cam_offset_z)

func trigger_moon_event() -> void:
	moon_event = true
