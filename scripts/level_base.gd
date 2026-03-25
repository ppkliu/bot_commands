extends Node2D

## 關卡通用邏輯基底
## 所有關卡場景的根節點應掛載此腳本（或繼承）

const CELL_SIZE: int = 64

@onready var player: CharacterBody2D = $Player
@onready var tilemap: TileMapLayer = $TileMapLayer
@onready var collectibles_node: Node2D = $Collectibles
@onready var execution_engine: Node = $ExecutionEngine
@onready var indicator: Sprite2D = $UI/Indicator
@onready var congratulations_label: Label = $UI/CongratulationsLabel

# UI Buttons
@onready var back_button: Button = $UI/TopBar/BackButton
@onready var reset_button: Button = $UI/TopBar/ResetButton
@onready var play_button: Button = $UI/TopBar/PlayButton
@onready var stop_button: Button = $UI/TopBar/StopButton

# Command palette buttons
@onready var cmd_north: TextureButton = $UI/CommandPalette/CmdNorth
@onready var cmd_east: TextureButton = $UI/CommandPalette/CmdEast
@onready var cmd_south: TextureButton = $UI/CommandPalette/CmdSouth
@onready var cmd_west: TextureButton = $UI/CommandPalette/CmdWest

# Command slots container
@onready var command_slots_container: HBoxContainer = $UI/CommandSlots

var collected_count: int = 0
var total_collectibles: int = 0
var collectibles: Array = []
var command_slots: Array = []

## 是否使用自動生成關卡（設為 true 則忽略手動配置的 TileMap 和收集品）
@export var auto_generate: bool = true
@export var gen_width: int = 9
@export var gen_height: int = 7
@export var gen_collectibles: int = 3

# Preload command block texture
var cmd_block_texture: Texture2D
var generated_data: Dictionary = {}

func _ready():
	# Load resources
	cmd_block_texture = load("res://assets/sprites/Command_Block.png")

	# Auto-generate level if enabled
	if auto_generate:
		await _auto_generate_level()
	else:
		_refresh_collectibles()

	command_slots = []
	for s in command_slots_container.get_children():
		command_slots.append(s)

	# Connect buttons
	back_button.pressed.connect(_on_back_pressed)
	reset_button.pressed.connect(_on_reset_pressed)
	play_button.pressed.connect(_on_play_pressed)
	stop_button.pressed.connect(_on_stop_pressed)

	# Connect command palette
	cmd_north.pressed.connect(func(): _spawn_command_block(CommandBlock.Direction.NORTH))
	cmd_east.pressed.connect(func(): _spawn_command_block(CommandBlock.Direction.EAST))
	cmd_south.pressed.connect(func(): _spawn_command_block(CommandBlock.Direction.SOUTH))
	cmd_west.pressed.connect(func(): _spawn_command_block(CommandBlock.Direction.WEST))

	# Initial state
	indicator.hide()
	congratulations_label.visible = false
	GameManager.reset_state()

func _auto_generate_level():
	var generator = LevelGenerator.new()
	generated_data = generator.generate(gen_width, gen_height, gen_collectibles)
	print("[LevelGenerator] Generated level: %dx%d, min_steps=%d" %
		[generated_data["width"], generated_data["height"], generated_data["min_steps"]])
	LevelGenerator.apply_to_level(self, generated_data, tilemap, player, collectibles_node)
	# Wait one frame for new collectible nodes to enter the tree
	await get_tree().process_frame
	_refresh_collectibles()

func _refresh_collectibles():
	collectibles = []
	for c in collectibles_node.get_children():
		collectibles.append(c)
	total_collectibles = collectibles.size()

func _spawn_command_block(dir: CommandBlock.Direction):
	if GameManager.is_running or GameManager.is_transitioning:
		return

	var block = CommandBlock.new()
	block.texture = cmd_block_texture
	block.setup(dir)
	block.scale = Vector2(2, 2)
	add_child(block)
	block.global_position = get_global_mouse_position()
	block.start_drag()

func _on_block_released(block: CommandBlock):
	var target_slot: CommandSlot = _find_nearest_empty_slot(block.global_position)
	if target_slot and _is_overlapping(block.global_position, target_slot.global_position):
		target_slot.attach_block(block)
	else:
		block.queue_free()

func _find_nearest_empty_slot(pos: Vector2) -> CommandSlot:
	var best_slot: CommandSlot = null
	var best_dist: float = INF
	for slot in command_slots:
		if slot.is_empty():
			var dist = pos.distance_to(slot.global_position)
			if dist < best_dist:
				best_dist = dist
				best_slot = slot
	return best_slot

func _is_overlapping(pos_a: Vector2, pos_b: Vector2) -> bool:
	return pos_a.distance_to(pos_b) < CELL_SIZE * 1.5

func _on_back_pressed():
	if GameManager.is_transitioning:
		return
	execution_engine.stop()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_reset_pressed():
	if GameManager.is_transitioning:
		return
	execution_engine.stop()
	reset_level()
	# Also clear command slots
	for slot in command_slots:
		slot.clear()

func _on_play_pressed():
	if GameManager.is_running or GameManager.is_transitioning:
		return
	var commands: Array = _get_ordered_commands()
	execution_engine.start_execution(commands, player, indicator, self)

func _on_stop_pressed():
	if GameManager.is_transitioning:
		return
	execution_engine.stop()
	reset_level()

func _get_ordered_commands() -> Array:
	var commands: Array = []
	for slot in command_slots:
		if not slot.is_empty():
			commands.append(slot.attached_block)
	return commands

func reset_level():
	execution_engine.stop()
	player.reset_to_start()
	for c in collectibles:
		c.visible = true
		c.set_meta("collected", false)
	indicator.hide()
	collected_count = 0

func is_wall(cell: Vector2i) -> bool:
	var tile_data = tilemap.get_cell_tile_data(cell)
	if tile_data == null:
		return false  # No tile = out of bounds (handled separately)
	# Check custom data "is_wall" set in TileSet
	return tile_data.get_custom_data("is_wall") == true

func is_out_of_bounds(cell: Vector2i) -> bool:
	return tilemap.get_cell_tile_data(cell) == null

func check_collectible(cell: Vector2i):
	for c in collectibles:
		if not is_instance_valid(c):
			continue
		if not c.get_meta("collected", false):
			var c_grid = Vector2i(
				int(c.position.x) / CELL_SIZE,
				int(c.position.y) / CELL_SIZE
			)
			if c_grid == cell:
				c.visible = false
				c.set_meta("collected", true)
				collected_count += 1

func all_collected() -> bool:
	return collected_count >= total_collectibles

func show_congratulations():
	execution_engine.stop()
	GameManager.is_transitioning = true
	indicator.hide()
	congratulations_label.text = "Congratulations!"
	congratulations_label.visible = true
	await get_tree().create_timer(1.0).timeout
	GameManager.is_transitioning = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
