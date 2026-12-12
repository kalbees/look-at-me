extends Node

@export var day_data: Array[DayEvents]
@export var towers: Array[TowerManager]
@export var other_puzzles: Array[PuzzleManager]
@export var somni: Node3D

func _ready() -> void:
	# Keep references fresh by re-registering the scene 
	DayManager.register_scene(self, day_data, towers, other_puzzles, somni)
