extends CanvasLayer

@export var color_rect: ColorRect

const TRANSPARENT: float = 0.0
const OPAQUE: float = 1.0

func _ready() -> void:
	color_rect.color.a = TRANSPARENT
	SignalBus.fade_to_black.connect(fade_in_out)
	
func fade_in_out() -> void: 
	fade_in()
	fade_out()

func fade_in(duration: float = 1.0) -> void:
	color_rect.color.a = TRANSPARENT
	var tween: Tween = get_tree().create_tween()
	tween.tween_property(color_rect, "color:a", OPAQUE, duration)
	await get_tree().create_timer(duration).timeout
	SignalBus.fade_start.emit()

func fade_out(duration: float = 1.0) -> void:
	color_rect.color.a = OPAQUE
	var tween: Tween = get_tree().create_tween()
	tween.tween_property(color_rect, "color:a", TRANSPARENT, duration)
	await get_tree().create_timer(duration).timeout
	SignalBus.fade_end.emit() 
