extends Node

var current_day: int = 1
var day_data: Array[DayEvents]
var towers: Array[TowerManager]
var other_puzzles: Array[PuzzleManager]
var somni: Node3D
var scary_audio: AudioStreamPlayer

var active_puzzles: Array[PuzzleInteractionArea]
var completed_puzzles: Array[PuzzleInteractionArea] = []
var can_end_day: bool
var transitioning: bool = false
var day_ready: bool = false
var day_scene: Node
var scene_generation: int = 0

func _ready() -> void:
	SignalBus.puzzle_solved.connect(on_puzzle_solved)
	SignalBus.day_ended.connect(get_next_day)
	SignalBus.day_started.connect(read_day_events)

func register_scene(scene: Node, data: Array[DayEvents], scene_towers: Array[TowerManager], scene_puzzles: Array[PuzzleManager], scene_somni: Node3D) -> void:
	clear_scene()
	day_scene = scene
	day_data = data
	towers = scene_towers.duplicate()
	other_puzzles = scene_puzzles.duplicate()
	somni = scene_somni
	scene.tree_exiting.connect(unregister_scene.bind(scene), CONNECT_ONE_SHOT)
	transitioning = false
	start_day(scene_generation)

func unregister_scene(scene: Node) -> void:
	if scene == day_scene:
		clear_scene()

func clear_scene() -> void:
	scene_generation += 1
	day_ready = false
	can_end_day = false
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
	active_puzzles.clear()
	completed_puzzles.clear()
	
	# Register puzzles before configuring
	for i in range(towers.size()):
		var tower = towers[i]
		if not day.tower_repaired_statuses[i]:
			active_puzzles.append(tower.puzzle)

	for manager in other_puzzles:
		if manager.puzzle not in active_puzzles:
			active_puzzles.append(manager.puzzle)

	# Configure towers
	for i in range(towers.size()):
		towers[i].configure_day(day.tower_repaired_statuses[i], i in day.forced_broken_gears)
		if day.tower_repaired_statuses[i] and not towers[i].is_solved:
			active_puzzles.append(towers[i].puzzle)
			towers[i].puzzle.can_interact = true

	# Account for other puzzles that completed before registration
	for manager in other_puzzles:
		if manager.is_solved:
			on_puzzle_solved(manager.puzzle)

	# Handle visual/audio effects
	configure_events(day)
	day_ready = true
	check_day_completion.call_deferred()

func on_puzzle_solved(puzzle) -> void:
	if puzzle not in active_puzzles:
		return

	if puzzle in completed_puzzles:
		return

	completed_puzzles.append(puzzle)
	active_puzzles.erase(puzzle)

	check_day_completion()

func check_day_completion() -> void:
	if not day_ready or can_end_day:
		return

	if active_puzzles.size() == 0:
		can_end_day = true
		SignalBus.all_puzzles_complete.emit()

func get_next_day(day) -> void:
	if not day_ready or not can_end_day or transitioning or day != current_day or not is_instance_valid(day_scene):
		return

	transitioning = true
	if current_day >= day_data.size():
		return

	reload_day.call_deferred()

func reload_day() -> void:
	if not transitioning or not is_instance_valid(day_scene):
		return
	current_day += 1
	var err = get_tree().reload_current_scene()
	if err != OK:
		current_day -= 1
		transitioning = false
		SignalBus.all_puzzles_complete.emit()

func configure_events(day: DayEvents) -> void:
	if day.tutorial_present:
		pass
	if day.moon_event:
		pass
	if day.has_somni_audio:
		SignalBus.send_somni_audio.emit(day.audio_pool)
	if day.somni_present:
		somni.visible = true
	if day.hallucinations:
		pass

func trigger_hallucinations() -> void:
	pass

func trigger_moon_event() -> void:
	
	# Cutscene over, add evil effects 
	trigger_hallucinations()
