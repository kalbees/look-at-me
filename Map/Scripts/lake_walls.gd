extends StaticBody3D

@export var barrier: CollisionShape3D

func _ready() -> void:
	SignalBus.day_started.connect(on_day_started)
	if DayManager.day_ready:
		set_barrier(DayManager.lake_time)

func on_day_started(day) -> void:
	set_barrier(day.lake_time)

func set_barrier(lake_time: bool) -> void:
	if not is_instance_valid(barrier):
		return
	barrier.set_deferred("disabled", lake_time)
