extends PuzzleDropArea
class_name GearDropArea

@export var starting_gear: Gear 

var starting_gear_mesh_position: Vector3 
var installed_gear: Gear 

func _ready() -> void:
	super()

	SignalBus.remove_requested.connect(remove_gear)
	initialize_starting_gear.call_deferred()

func initialize_starting_gear() -> void:
	if starting_gear != null:
		installed_gear = starting_gear
		installed_gear.install()
		starting_gear_mesh_position = starting_gear.mesh.global_position
		
		solved = not installed_gear.is_broken

func can_accept(draggable) -> bool:
	if installed_gear != null:
		return false
	
	# Other requirements for dragging 
	return super(draggable)

func snap_draggable(draggable) -> void:
	if !can_accept(draggable):
		return
	
	# Get gear instanced and set it as installed 
	var gear: Gear = draggable as Gear
	installed_gear = gear 
	
	# Position the gear
	gear.global_position = starting_gear_mesh_position
	gear.install() 

	super(gear)
	solved = true 
	SignalBus.puzzle_piece_solved.emit()


func remove_gear(gear) -> void:
	if gear != installed_gear or not gear.is_broken:
		return

	installed_gear = null
	solved = false

	gear.uninstall()
	
