extends Resource 
class_name DayEvents

@export var day_num: int 
@export var tutorial_present: bool 
@export var moon_event: bool 
@export var computer_data_texture: Texture2D
@export var computer_data_hitboxes: PackedScene 
@export var tower_repaired_statuses: Array[bool]
@export var has_somni_audio: bool
@export var audio_pool: Array[AudioStream]
@export var somni_present: bool 
@export var hallucinations: bool 
@export var generator_working: bool
