extends MeshInstance3D
class_name TowerEntry

@export var selection_shader: Shader
var is_calibrated: bool = false 

func _ready() -> void:
	is_calibrated = determine_if_calibrated()

func select_tower() -> void: 
	self.material.shader = selection_shader

func calibrate_tower() -> void:
	if is_calibrated:
		return
	
	is_calibrated = true
	var green_mat = StandardMaterial3D.new()
	green_mat.albedo_color = Color.GREEN
	mesh.material_override = green_mat

func determine_if_calibrated() -> bool:
	if randf() < 0.5:
		return false
	else:
		return true
