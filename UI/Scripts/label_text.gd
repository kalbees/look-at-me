extends RichTextLabel
class_name LabelText

var thought_timer: Timer

func _ready() -> void:
	text = ""
	
	thought_timer = Timer.new()
	thought_timer.one_shot = true
	add_child(thought_timer)
	thought_timer.timeout.connect(hide_thought_text)
	
	SignalBus.thought.connect(show_thought_text)
	SignalBus.can_interact_hover.connect(show_interact_text)
	SignalBus.stop_interact_hover.connect(hide_interact_text)
	SignalBus.already_solved.connect(show_solved_text)

func show_interact_text(_collider) -> void:
	text = "[i]Press [E] to interact[/i]"

func hide_interact_text() -> void:
	text = ""

func show_thought_text(message) -> void:
	text = message
	thought_timer.start(5.0)

func hide_thought_text() -> void:
	text = ""

func show_solved_text() -> void:
	text = "[i]You have already done this task for today.[/i]"
