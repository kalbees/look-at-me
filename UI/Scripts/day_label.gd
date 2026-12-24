extends RichTextLabel
class_name DayLabel

func _ready() -> void:
	SignalBus.day_started.connect(change_day_text)

func change_day_text(day) -> void: 
	if day.day_num == 1:
		text = "Day 1"
	if day.day_num == 2:
		text = "Month 6"
	if day.day_num == 3:
		text = "Month 12"
	if day.day_num == 4:
		text = "Month 18"
	if day.day_num == 5:
		text = "Month 24"
	if day.day_num == 6:
		text = "Month 30"
	if day.day_num == 7:
		text = "Month 36"
	if day.day_num == 8:
		text = "Month 42"
		# At this point in time I remembered what a match statement was. Oh well
	if day.day_num == 9:
		text = "Month 48"
	if day.day_num == 10: 
		text = "Month 60" 
