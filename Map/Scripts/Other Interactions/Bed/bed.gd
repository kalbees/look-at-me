extends InteractionArea
class_name Bed

var curr_day: int
var can_sleep: bool

func _ready() -> void:
	SignalBus.all_puzzles_complete.connect(set_bed_interactable)
	SignalBus.day_started.connect(set_bed_stats)

func interact() -> void:
	if DayManager.transitioning:
		return
	if not DayManager.day_ready or not DayManager.can_end_day:
		SignalBus.thought.emit("I'm not done with my work for today.")
		return

	# Fade to black transition
	SignalBus.fade_to_black.emit()

	# Signal to day manager
	SignalBus.day_ended.emit(DayManager.current_day)

func set_bed_interactable() -> void:
	can_sleep = true

func set_bed_stats(day) -> void:
	curr_day = day.day_num
	can_sleep = false

func get_interaction_text() -> String:
	if DayManager.day_ready and DayManager.can_end_day and not DayManager.transitioning:
		return "[i]Press [E] to sleep.[/i]"
	return "I still have work to do."
