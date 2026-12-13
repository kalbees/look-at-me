extends MeshInstance3D
class_name TowerEntry

@export var selection_shader: ShaderMaterial

var tower_number: int
var is_calibrated: bool = false

func _ready() -> void:
	if determine_if_calibrated():
		calibrate_tower()
	SignalBus.select_tower.connect(select_tower)
	SignalBus.deselect_tower.connect(deselect_tower)

func select_tower(tower) -> void:
	if tower == tower_number:
		var current_material = get_active_material(0).duplicate() as Material
		current_material.next_pass = selection_shader
		material_override = current_material

func deselect_tower(tower) -> void:
	if tower == tower_number:
		if material_override != null:
			material_override.next_pass = null

func calibrate_tower() -> void:
	if is_calibrated:
		return

	is_calibrated = true
	var green_mat = get_active_material(0).duplicate() as StandardMaterial3D
	var glow = $OmniLight3D
	green_mat.albedo_color = Color.GREEN
	material_override = green_mat
	glow.light_color = Color.GREEN

func determine_if_calibrated() -> bool:
	if randf() < 0.5:
		return false
	else:
		return true
