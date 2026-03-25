extends CharacterBody2D

const CELL_SIZE: int = 64
const MOVE_SPEED: float = 256.0  # pixels per second

@export var grid_position: Vector2i = Vector2i.ZERO
var start_grid_position: Vector2i = Vector2i.ZERO
var is_moving: bool = false
var target_world_pos: Vector2 = Vector2.ZERO

signal move_finished

func _ready():
	start_grid_position = grid_position
	position = grid_to_world(grid_position)

func grid_to_world(grid_pos: Vector2i) -> Vector2:
	return Vector2(grid_pos.x * CELL_SIZE + CELL_SIZE / 2.0, grid_pos.y * CELL_SIZE + CELL_SIZE / 2.0)

func move_to(target_cell: Vector2i):
	grid_position = target_cell
	target_world_pos = grid_to_world(target_cell)
	is_moving = true

func _physics_process(delta):
	if not is_moving:
		return
	var diff = target_world_pos - position
	if diff.length() < 2.0:
		position = target_world_pos
		is_moving = false
		move_finished.emit()
		return
	position += diff.normalized() * MOVE_SPEED * delta

func reset_to_start():
	grid_position = start_grid_position
	position = grid_to_world(start_grid_position)
	is_moving = false
