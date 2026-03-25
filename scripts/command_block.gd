extends Sprite2D
class_name CommandBlock

enum Direction { NORTH, EAST, SOUTH, WEST }

const DIRECTION_VECTORS: Dictionary = {
	Direction.NORTH: Vector2i(0, -1),
	Direction.EAST: Vector2i(1, 0),
	Direction.SOUTH: Vector2i(0, 1),
	Direction.WEST: Vector2i(-1, 0),
}

# 128x32 spritesheet: 4 frames, each 32x32
# Frame order: NORTH=0, EAST=1, SOUTH=2, WEST=3
const FRAME_MAP: Dictionary = {
	Direction.NORTH: 0,
	Direction.EAST: 1,
	Direction.SOUTH: 2,
	Direction.WEST: 3,
}

var direction: Direction = Direction.NORTH
var is_dragging: bool = false
var current_slot = null  # CommandSlot reference

func _ready():
	_update_frame()

func setup(dir: Direction):
	direction = dir
	_update_frame()

func _update_frame():
	# Use region_rect to select the correct 32x32 portion from the 128x32 spritesheet
	var frame_index = FRAME_MAP[direction]
	region_enabled = true
	region_rect = Rect2(frame_index * 32, 0, 32, 32)

func get_direction_vector() -> Vector2i:
	return DIRECTION_VECTORS[direction]

func start_drag():
	is_dragging = true
	z_index = 10

func stop_drag():
	is_dragging = false
	z_index = 0

func _process(_delta):
	if is_dragging:
		global_position = get_global_mouse_position()

func _input(event):
	if not is_dragging:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		stop_drag()
		# Find the level root (has _on_block_released method)
		var node = get_parent()
		while node and not node.has_method("_on_block_released"):
			node = node.get_parent()
		if node:
			node._on_block_released(self)
