extends Control
class_name Crosshair

var showing: bool = true
var in_puzzle: bool = false
var fading: bool = false
var in_cutscene: bool = false
var movement_enabled: bool = true

func _ready() -> void:
	SignalBus.puzzle_status.connect(toggle_during_puzzle)
	SignalBus.fade_start.connect(on_fade_start)
	SignalBus.fade_end.connect(on_fade_end)
	SignalBus.cutscene_playing.connect(on_cutscene_start)
	SignalBus.cutscene_not_playing.connect(on_cutscene_end)
	SignalBus.toggle_movement.connect(set_movement)
	update_visibility()

func _process(_delta: float) -> void:
	update_visibility()

func toggle_during_puzzle(status: bool) -> void:
	in_puzzle = status
	update_visibility()

func set_movement(enabled: bool) -> void:
	movement_enabled = enabled
	update_visibility()

func on_fade_start() -> void:
	fading = true
	update_visibility()

func on_fade_end() -> void:
	fading = false
	update_visibility()

func on_cutscene_start() -> void:
	in_cutscene = true
	update_visibility()

func on_cutscene_end() -> void:
	in_cutscene = false
	update_visibility()

func update_visibility() -> void:
	showing = movement_enabled and not in_puzzle and not fading and not in_cutscene and not DayManager.transitioning and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	visible = showing
