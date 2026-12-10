extends CanvasLayer

@export var color_rect: ColorRect

const TRANSPARENT = 0.0
const  OPAQUE = 1.0

func fade_in(duration: float = 1.0) -> void:
	color_rect.color.a = TRANSPARENT
	var tween: Tween = get_tree().create_tween()
	tween.tween_property(color_rect, "color:a", OPAQUE, duration)
	await get_tree().create_timer(duration).timeout

func fade_out(duration: float = 1.0) -> void:
	color_rect.color.a = OPAQUE
	var tween: Tween = get_tree().create_tween()
	tween.tween_property(color_rect, "color:a", TRANSPARENT, duration)
	await get_tree().create_timer(duration).timeout
