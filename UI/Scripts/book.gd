extends Control
class_name Book

const MAX_NUM_TOWERS: int = 5

@export var notes: RichTextLabel
@export var progress: RichTextLabel

var num_towers_fixed: int = 0
var data_sent: bool = false
var generator_fixed: bool = false

var prev_mouse_mode: Input.MouseMode = Input.MOUSE_MODE_CAPTURED
var in_puzzle: bool = false
var fading: bool = false
var in_cutscene: bool = false

func _ready() -> void:
	hide()

	SignalBus.progress_changed.connect(update_progress)
	SignalBus.puzzle_status.connect(set_puzzle_status)
	SignalBus.fade_start.connect(on_fade_start)
	SignalBus.fade_end.connect(on_fade_end)
	SignalBus.cutscene_playing.connect(on_cutscene_start)
	SignalBus.cutscene_not_playing.connect(on_cutscene_end)
	progress.bbcode_enabled = true
	notes.bbcode_enabled = true
	update_progress()

func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("book"):
		return
	if in_puzzle or fading or in_cutscene or DayManager.transitioning:
		return

	if visible:
		hide()
		SignalBus.toggle_movement.emit(true)
		Input.mouse_mode = prev_mouse_mode
	else:
		prev_mouse_mode = Input.mouse_mode
		if prev_mouse_mode != Input.MOUSE_MODE_CAPTURED:
			return
		show()
		SignalBus.toggle_movement.emit(false)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_viewport().set_input_as_handled()

func set_puzzle_status(status: bool) -> void:
	in_puzzle = status
	if status:
		hide()

func on_fade_start() -> void:
	fading = true
	hide()

func on_fade_end() -> void:
	fading = false

func on_cutscene_start() -> void:
	in_cutscene = true
	hide()

func on_cutscene_end() -> void:
	in_cutscene = false

func update_progress() -> void:
	# Update tracking variables 
	num_towers_fixed = 0
	data_sent = false
	generator_fixed = false

	for tower in DayManager.towers:
		if is_instance_valid(tower) and tower.puzzle in DayManager.completed_puzzles:
			num_towers_fixed += 1

	for manager in DayManager.other_puzzles:
		if not is_instance_valid(manager):
			continue
		if manager.puzzle not in DayManager.completed_puzzles:
			continue
		if manager is DataManager:
			data_sent = true
		elif manager is GeneratorManager:
			generator_fixed = true

	# Update text content
	progress.text = ""
	progress.text = "Towers fixed: %d/%d\n" % [num_towers_fixed, DayManager.towers.size() if DayManager.day_ready else MAX_NUM_TOWERS]
	if data_sent:
		progress.append_text("Data sent\n")
	else:
		progress.append_text("Data not sent\n")

	#if generator_fixed:
	#progress.append_text("Generator working\n")
	#else:
	#progress.append_text("Generator stopped\n")

	# Appended no matter what
	progress.append_text("\nTower repair instructions:\n")
	progress.append_text("Fix any broken wires\nReplace any stopped gears\nScrew in any loose panels (Adjust panel, then screw in)\n")

	progress.append_text("\nData collection instructions:\n")
	progress.append_text("Use the dial to select a tower for calibration. If the light is green, move to the next one. If the light is red, press the button next to the dial to calibrate the tower. All towers must be calibrated to continue.")

func update_notes(note_text) -> void:
	notes.text = note_text 
