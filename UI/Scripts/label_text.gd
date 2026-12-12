extends RichTextLabel
class_name LabelText

func _ready() -> void:
	text = ""
	SignalBus.can_interact_hover.connect(show_interact_text)
	SignalBus.stop_interact_hover.connect(hide_interact_text)
	SignalBus.already_solved.connect(show_solved_text)

func show_interact_text() -> void:
	text = "[i]Press [E] to interact[/i]"

func hide_interact_text() -> void:
	text = ""

func show_solved_text() -> void:
	text = "You have already done this task for today."
