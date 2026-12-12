extends InteractionArea
class_name Bed

var curr_day: int 
var can_sleep: bool

func _ready() -> void:
	SignalBus.all_puzzles_complete.connect(set_bed_interactable)
	SignalBus.day_started.connect(set_bed_stats)

func interact() -> void: 
	if not can_sleep:
		return
	
	# Fade to black transition
	SignalBus.fade_to_black.emit() 

	# Signal to day manager
	SignalBus.day_ended.emit(curr_day)

func set_bed_interactable() -> void: 
	can_sleep = true 

func set_bed_stats(day) -> void: 
	curr_day = day.day_num