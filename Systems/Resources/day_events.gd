extends Resource
class_name DayEvents

@export var day_num: int
@export var tutorial_present: bool
@export var moon_event: bool
# @export var tower_repaired_statuses: Array[bool]
@export var has_somni_audio: bool
@export var audio_pool: Array[AudioStream]
@export var audio_frequency_level: int
@export var somni_present: bool
@export var hallucinations: bool
@export var hallucination_level: int
@export var generator_working: bool
@export var can_decrement_whispers: bool
@export var can_decrement_hallucinations: bool
@export var lake_time: bool