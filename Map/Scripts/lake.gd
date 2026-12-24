extends MeshInstance3D

func _ready() -> void:
	SignalBus.change_lake_color.connect(change_lake)
	SignalBus.change_lake_cracked.connect(change_cracks)

func change_lake() -> void:
	var shader_material = material_override as ShaderMaterial
	if shader_material:
		shader_material.set_shader_parameter("color", Color.RED)
		shader_material.set_shader_parameter("rim_color", Color.RED)

func change_cracks() -> void:
	var shader_overlay = material_overlay as ShaderMaterial
	if shader_overlay:
		shader_overlay.set_shader_parameter("enabled", true)
