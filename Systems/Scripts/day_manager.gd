extends Node

var current_day: int = 1
var day_data: Array[DayEvents]
var towers: Array[TowerManager]
var other_puzzles: Array[PuzzleManager]
var somni: Node3D
var scary_audio: AudioStreamPlayer
var moon_event_pending: bool = false

var active_puzzles: Array[PuzzleInteractionArea]
var completed_puzzles: Array[PuzzleInteractionArea] = []
var can_end_day: bool
var transitioning: bool = false
var day_ready: bool = false
var day_scene: Node
var can_fix_sanity: bool
var lake_time: bool = false 
var scene_generation: int = 0
var curr_intensity: HallucinationIntensity = HallucinationIntensity.NONE
var curr_frequency: WhisperFrequency = WhisperFrequency.NONE

enum HallucinationIntensity { NONE, LIGHT, MEDIUM, HEAVY, FULL }
enum WhisperFrequency { NONE, SPARSE, SOME, OFTEN, PERVASIVE }

func _ready() -> void:
	add_to_group("day_manager")
	SignalBus.puzzle_solved.connect(on_puzzle_solved)
	SignalBus.day_ended.connect(get_next_day)
	SignalBus.day_started.connect(read_day_events)
	SignalBus.decrease_insanity.connect(make_less_insane)

func register_scene(scene: Node, data: Array[DayEvents], scene_towers: Array[TowerManager], scene_puzzles: Array[PuzzleManager], scene_somni: Node3D) -> void:
	clear_scene()
	day_scene = scene
	day_data = data
	towers = scene_towers.duplicate()
	other_puzzles = scene_puzzles.duplicate()
	somni = scene_somni
	scene.tree_exiting.connect(unregister_scene.bind(scene), CONNECT_ONE_SHOT)
	transitioning = false
	start_day.call_deferred(scene_generation)

func unregister_scene(scene: Node) -> void:
	if scene == day_scene:
		clear_scene()

func clear_scene() -> void:
	scene_generation += 1
	day_ready = false
	can_end_day = false
	moon_event_pending = false
	lake_time = false
	active_puzzles.clear()
	completed_puzzles.clear()
	towers.clear()
	other_puzzles.clear()
	somni = null
	day_scene = null

func reset_game() -> void:
	clear_scene()
	current_day = 1
	transitioning = false

func start_day(generation: int) -> void:
	# For deferred puzzle initialization
	await get_tree().process_frame
	if generation != scene_generation or not is_instance_valid(day_scene):
		return
	if current_day < 1 or current_day > day_data.size():
		return

	var day = day_data[current_day - 1]
	if day == null or day.day_num != current_day:
		return

	SignalBus.day_started.emit(day)

func read_day_events(day) -> void:
	if day_scene == null or transitioning:
		return
	day_ready = false
	can_end_day = false
	moon_event_pending = false
	active_puzzles.clear()
	completed_puzzles.clear()

	# Account for "sanity"
	can_fix_sanity = day.can_decrement_whispers and day.can_decrement_hallucinations

	# On the final day, maintenance is no longer required
	if day.lake_time:
		can_fix_sanity = false
		configure_events(day)
		day_ready = true
		lake_time = true 
		SignalBus.progress_changed.emit()
		show_lake_thoughts.call_deferred(scene_generation)
		return

	# Everything active because time
	for tower in towers:
		active_puzzles.append(tower.puzzle)
		# if not day.tower_repaired_statuses[i]:
		# 	active_puzzles.append(tower.puzzle)

	for manager in other_puzzles:
		if manager.puzzle not in active_puzzles:
			active_puzzles.append(manager.puzzle)

	# # Configure towers
	# for i in range(towers.size()):
	# 	towers[i].configure_day(day.tower_repaired_statuses[i])
	# 	if day.tower_repaired_statuses[i] and not towers[i].is_solved:
	# 		active_puzzles.append(towers[i].puzzle)
	# 		towers[i].puzzle.can_interact = true

	# Account for towers that were already solved through randomization
	for tower in towers:
		tower.check_solution()
		if tower.is_solved:
			on_puzzle_solved(tower.puzzle)

	# Account for other puzzles that completed before registration
	for manager in other_puzzles:
		manager.check_solution()
		if manager.is_solved:
			on_puzzle_solved(manager.puzzle)

	# Handle visual/audio effects
	configure_events(day)
	day_ready = true
	SignalBus.progress_changed.emit()
	check_day_completion.call_deferred()

func on_puzzle_solved(puzzle) -> void:
	if not is_instance_valid(puzzle) or not puzzle is PuzzleInteractionArea:
		return

	if puzzle not in active_puzzles:
		return

	if puzzle in completed_puzzles:
		return

	completed_puzzles.append(puzzle)
	active_puzzles.erase(puzzle)
	SignalBus.progress_changed.emit()

	check_day_completion()

func check_day_completion() -> void:
	if lake_time or not day_ready or can_end_day:
		return

	if active_puzzles.size() == 0:
		can_end_day = true
		SignalBus.all_puzzles_complete.emit()

func get_next_day(day) -> void:
	if lake_time or not day_ready or not can_end_day or transitioning or day != current_day or not is_instance_valid(day_scene):
		return

	transitioning = true
	if current_day >= day_data.size():
		SignalBus.game_completed.emit()
		return

	reload_day.call_deferred()

func reload_day() -> void:
	if not transitioning or not is_instance_valid(day_scene):
		return
	current_day += 1
	var err = get_tree().reload_current_scene()
	if err != OK:
		current_day -= 1
		print("Could not reload day scene: " + str(err))
		transitioning = false
		SignalBus.all_puzzles_complete.emit()

func configure_events(day: DayEvents) -> void:
	if day.tutorial_present:
		show_tutorial_intro.call_deferred(scene_generation)
	moon_event_pending = day.moon_event
	curr_frequency = WhisperFrequency.NONE
	change_audio_frequency(curr_frequency)
	if day.moon_event:
		SignalBus.start_moon_event.emit()
	elif day.has_somni_audio:
		SignalBus.send_somni_audio.emit(day.audio_pool)
		curr_frequency = day.audio_frequency_level as WhisperFrequency
		change_audio_frequency(curr_frequency)
	if is_instance_valid(somni):
		somni.visible = day.somni_present
	if day.hallucinations:
		curr_intensity = day.hallucination_level as HallucinationIntensity
		change_hallucination_intensity(curr_intensity)
	if day.lake_time:
		SignalBus.change_player_movement.emit(5.0)
		SignalBus.change_lake_cracked.emit()

func trigger_hallucinations() -> void:
	pass

func make_less_insane() -> void:
	if can_fix_sanity:
		curr_intensity = decrease_intensity(curr_intensity as HallucinationIntensity)
		change_hallucination_intensity(curr_intensity as HallucinationIntensity)

		curr_frequency = decrease_frequency(curr_frequency as WhisperFrequency)
		change_audio_frequency(curr_frequency as WhisperFrequency)

func decrease_intensity(intensity) -> int:
	var curr = clampi(intensity - 1, 0, HallucinationIntensity.FULL)
	return curr

func decrease_frequency(frequency) -> int:
	var curr = clampi(frequency - 1, 0, WhisperFrequency.PERVASIVE)
	return curr

func change_hallucination_intensity(intensity) -> void:
	match intensity:
		HallucinationIntensity.NONE:
			pass
		HallucinationIntensity.LIGHT:
			pass
		HallucinationIntensity.MEDIUM:
			pass
		HallucinationIntensity.HEAVY:
			pass
		HallucinationIntensity.FULL:
			pass

func change_audio_frequency(frequency) -> void:
	match frequency:
		WhisperFrequency.NONE:
			SignalBus.change_replay_time.emit(0.0, 0.0)
		WhisperFrequency.SPARSE:
			SignalBus.change_replay_time.emit(15.0, 30.0)
		WhisperFrequency.SOME:
			SignalBus.change_replay_time.emit(10.0, 20.0)
		WhisperFrequency.OFTEN:
			SignalBus.change_replay_time.emit(4.0, 8.0)
		WhisperFrequency.PERVASIVE:
			SignalBus.change_replay_time.emit(1.0, 5.0)

func trigger_moon_event() -> void:
	if not moon_event_pending or not is_instance_valid(day_scene):
		return
	if current_day < 1 or current_day > day_data.size():
		return
	var day = day_data[current_day - 1]
	if day == null:
		return
	moon_event_pending = false
	# Cutscene over, add evil effects 
	SignalBus.change_somni_ambient.emit()
	SignalBus.send_somni_audio.emit(day.audio_pool)
	curr_frequency = WhisperFrequency.PERVASIVE
	change_audio_frequency(curr_frequency)
	SignalBus.change_lake_color.emit()

func show_tutorial_intro(generation: int) -> void:
	if generation != scene_generation or not day_ready or can_end_day:
		return
	SignalBus.thought.emit("I have to do my work. I should check my notes for today.")

func show_lake_thoughts(generation: int) -> void:
	if generation != scene_generation or not day_ready or can_end_day or not lake_time:
		return
	SignalBus.thought.emit("[shake rate=20.0 level=5 connected=1]I have to go to the lake.[/shake]")
