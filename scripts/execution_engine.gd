extends Node

var current_index: int = 0
var is_running: bool = false
var command_list: Array = []

var player: CharacterBody2D
var indicator: Sprite2D
var level_ref: Node  # reference to level_base

func start_execution(commands: Array, p_player: CharacterBody2D, p_indicator: Sprite2D, p_level: Node):
	if is_running:
		return
	command_list = commands
	if command_list.is_empty():
		return
	player = p_player
	indicator = p_indicator
	level_ref = p_level
	is_running = true
	GameManager.is_running = true
	current_index = 0
	execute_next()

func execute_next():
	if not is_running:
		return

	# Update indicator position
	indicator.show()
	indicator.global_position = command_list[current_index].global_position + Vector2(0, -20)

	var direction: Vector2i = command_list[current_index].get_direction_vector()
	var target_cell = player.grid_position + direction

	# Boundary check
	if level_ref.is_out_of_bounds(target_cell):
		terminate_and_reset()
		return

	# Wall check
	if level_ref.is_wall(target_cell):
		# Wall: skip command, don't move
		advance_to_next()
		return

	# Normal move
	player.move_to(target_cell)
	level_ref.check_collectible(target_cell)
	advance_to_next()

func advance_to_next():
	# Check if all collected
	if level_ref.all_collected():
		level_ref.show_congratulations()
		return

	# 0.5 second delay then execute next command
	await get_tree().create_timer(0.5).timeout

	if not is_running:
		return

	current_index = (current_index + 1) % command_list.size()
	execute_next()

func terminate_and_reset():
	stop()
	level_ref.reset_level()

func stop():
	is_running = false
	GameManager.is_running = false
	if indicator:
		indicator.hide()
