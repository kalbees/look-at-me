extends PuzzleManager
class_name TowerManager

# All pieces of the tower that need to be interacted with 
@export var panel: TowerPanel
@export var lever: Lever
@export var gear: Gear
@export var gear_area: GearDropArea
@export var wires: Array[Wire]
@export var screws: Array[Screw]
@export var puzzle: PuzzleInteractionArea

# var configured: bool = false

func _ready() -> void:
	SignalBus.puzzle_piece_solved.connect(check_solution)
	# SignalBus.solve_tower.connect(solve_tower)
	SignalBus.puzzle_status.connect(toggle_gear)
	is_solved = false

	# Configure all objects to be on puzzle collision layer 
	# Might use the other layers for other stuff 
	panel.collision_layer = 1 << 3
	lever.collision_layer = 1 << 3
	gear.collision_layer = 1 << 3

	for wire in wires:
		wire.collision_layer = 1 << 3

	for screw in screws:
		screw.collision_layer = 1 << 3

	# Configure gear_area to be on different layer 
	gear_area.starting_gear.collision_layer = 1 << 3
	gear_area.collision_layer = 1 << 4
	gear_area.collision_mask = 1 << 3

	# Configure the gears 
	gear.is_randomized = false
	gear_area.starting_gear.is_randomized = true
	if not gear_area.starting_gear.is_broken:
		gear.queue_free()
	gear.hide()

# func configure_day(repaired: bool) -> void:
# 	configured = true
# 	var starting_gear = gear_area.starting_gear
# 	gear.stop_spinning()
# 	gear.is_randomized = false
# 	gear.is_broken = false
# 	gear.is_installed = false
# 	gear.solved = false

# 	if repaired:
# 		solve_tower(self)
# 		return

# 	gear_area.solved = not starting_gear.is_broken
# 	gear.interactable = starting_gear.is_broken
# 	gear.hide()
# 	puzzle.can_interact = true
# 	check_solution()


func check_solution() -> void:
	if is_solved:
		return

	if not check_solution_validity():
		return

	is_solved = true
	SignalBus.puzzle_solved.emit(puzzle)
	SignalBus.decrease_insanity.emit()

func check_solution_validity() -> bool:
	if not panel.solved:
		return false

	if not lever.solved:
		return false

	if not gear_area.solved:
		return false

	for wire in wires:
		if not wire.solved:
			return false

	for screw in screws:
		if not screw.solved:
			return false

	# Everything has been satisfied 
	# Completion is emitted by check_solution() using puzzle.
	return true

func toggle_gear(status) -> void:
	# Make gear show up or not depending on if a tower is being worked on 
	if is_instance_valid(gear) and not gear.is_queued_for_deletion():
		if status:
			gear.show()
		else:
			gear.hide()

# func solve_tower(tower) -> void:
# 	if tower != self or is_solved:
# 		return

# 	# Prevent pieces from solving the tower early 
# 	is_solved = true

# 	# Go through every component and override it with a solved version
# 	panel.on_clicked()
# 	for screw in screws:
# 		screw.on_clicked()
# 	for wire in wires:
# 		if not wire.solved:
# 			wire.on_clicked()

# 	if is_instance_valid(gear_area.starting_gear):
# 		gear_area.starting_gear.set_broken(false)
# 		gear_area.solved = true
# 	if is_instance_valid(gear) and not gear.is_installed:
# 		gear.interactable = false
# 		gear.hide()

# 	if not lever.solved:
# 		lever.on_clicked()

# 	is_solved = false
# 	check_solution()
