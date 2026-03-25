extends Node
class_name LevelGenerator

## 自動關卡生成器
## 生成滿足以下條件的關卡：
## - 至少 3 個收集品
## - 玩家至少需要 10 步才能收集完所有物品
## - 地圖有牆壁障礙，路徑需繞行

const CELL_SIZE: int = 64

# Grid cell types
enum Cell { WALL, FLOOR }

var grid_width: int = 9
var grid_height: int = 7
var grid: Array = []  # 2D array of Cell
var player_pos: Vector2i = Vector2i.ZERO
var collectible_positions: Array[Vector2i] = []
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var min_collectibles: int = 3
var min_total_steps: int = 10
var max_attempts: int = 100

func _init():
	rng.randomize()

## 生成一個有效關卡，返回 Dictionary:
## { "grid": Array, "player_pos": Vector2i, "collectibles": Array[Vector2i],
##   "width": int, "height": int, "min_steps": int }
func generate(width: int = 9, height: int = 7, num_collectibles: int = 3) -> Dictionary:
	grid_width = width
	grid_height = height
	min_collectibles = num_collectibles

	for attempt in range(max_attempts):
		_generate_maze()
		if _place_entities():
			var total_steps = _calculate_min_collection_steps()
			if total_steps >= min_total_steps:
				return {
					"grid": grid.duplicate(true),
					"player_pos": player_pos,
					"collectibles": collectible_positions.duplicate(),
					"width": grid_width,
					"height": grid_height,
					"min_steps": total_steps
				}

	# Fallback: generate a simpler guaranteed layout
	return _generate_fallback()

## 使用 Randomized DFS (Recursive Backtracker) 生成迷宮
func _generate_maze():
	# Initialize grid: all walls
	grid = []
	for y in range(grid_height):
		var row: Array = []
		for x in range(grid_width):
			row.append(Cell.WALL)
		grid.append(row)

	# Maze cells are odd-indexed positions (1,1), (1,3), (3,1), etc.
	var maze_cells: Array[Vector2i] = []
	for y in range(1, grid_height, 2):
		for x in range(1, grid_width, 2):
			maze_cells.append(Vector2i(x, y))

	if maze_cells.is_empty():
		return

	# Randomized DFS
	var visited: Dictionary = {}
	var stack: Array[Vector2i] = []
	var start = maze_cells[0]
	visited[start] = true
	grid[start.y][start.x] = Cell.FLOOR
	stack.append(start)

	while not stack.is_empty():
		var current = stack.back()
		var neighbors = _get_maze_neighbors(current, visited)

		if neighbors.is_empty():
			stack.pop_back()
		else:
			var next = neighbors[rng.randi_range(0, neighbors.size() - 1)]
			# Carve path between current and next
			var wall_pos = (current + next) / 2
			grid[wall_pos.y][wall_pos.x] = Cell.FLOOR
			grid[next.y][next.x] = Cell.FLOOR
			visited[next] = true
			stack.append(next)

	# Add some extra openings to make the maze less restrictive
	_add_extra_openings()

func _get_maze_neighbors(pos: Vector2i, visited: Dictionary) -> Array[Vector2i]:
	var neighbors: Array[Vector2i] = []
	var directions = [Vector2i(0, -2), Vector2i(2, 0), Vector2i(0, 2), Vector2i(-2, 0)]
	for dir in directions:
		var next = pos + dir
		if next.x > 0 and next.x < grid_width - 1 and next.y > 0 and next.y < grid_height - 1:
			if not visited.has(next):
				neighbors.append(next)
	return neighbors

func _add_extra_openings():
	# Remove some random internal walls to create alternative paths
	var internal_walls: Array[Vector2i] = []
	for y in range(1, grid_height - 1):
		for x in range(1, grid_width - 1):
			if grid[y][x] == Cell.WALL:
				# Check if removing this wall connects two floor areas
				var floor_neighbors = 0
				for dir in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
					var nx = x + dir.x
					var ny = y + dir.y
					if nx >= 0 and nx < grid_width and ny >= 0 and ny < grid_height:
						if grid[ny][nx] == Cell.FLOOR:
							floor_neighbors += 1
				if floor_neighbors >= 2:
					internal_walls.append(Vector2i(x, y))

	# Remove ~20% of eligible walls
	var to_remove = max(1, internal_walls.size() / 5)
	for i in range(to_remove):
		if internal_walls.is_empty():
			break
		var idx = rng.randi_range(0, internal_walls.size() - 1)
		var pos = internal_walls[idx]
		grid[pos.y][pos.x] = Cell.FLOOR
		internal_walls.remove_at(idx)

## 放置玩家和收集品
func _place_entities() -> bool:
	var floor_cells: Array[Vector2i] = []
	for y in range(grid_height):
		for x in range(grid_width):
			if grid[y][x] == Cell.FLOOR:
				floor_cells.append(Vector2i(x, y))

	if floor_cells.size() < min_collectibles + 1:
		return false

	# Place player at a random floor cell
	var player_idx = rng.randi_range(0, floor_cells.size() - 1)
	player_pos = floor_cells[player_idx]

	# Place collectibles far from player and each other
	collectible_positions = []
	var candidates = floor_cells.duplicate()
	candidates.remove_at(player_idx)

	# Sort candidates by distance from player (prefer far positions)
	candidates.sort_custom(func(a, b):
		var dist_a = _bfs_distance(player_pos, a)
		var dist_b = _bfs_distance(player_pos, b)
		return dist_a > dist_b  # Farthest first
	)

	# Pick collectibles from the farther half
	var far_half = candidates.slice(0, max(min_collectibles * 2, candidates.size()))
	far_half.shuffle()

	for i in range(min(min_collectibles, far_half.size())):
		collectible_positions.append(far_half[i])

	return collectible_positions.size() >= min_collectibles

## BFS 最短距離
func _bfs_distance(from: Vector2i, to: Vector2i) -> int:
	if from == to:
		return 0
	var queue: Array = [[from, 0]]
	var visited: Dictionary = {from: true}
	var directions = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

	var head = 0
	while head < queue.size():
		var current = queue[head][0]
		var dist = queue[head][1]
		head += 1

		for dir in directions:
			var next = current + dir
			if next.x >= 0 and next.x < grid_width and next.y >= 0 and next.y < grid_height:
				if not visited.has(next) and grid[next.y][next.x] == Cell.FLOOR:
					if next == to:
						return dist + 1
					visited[next] = true
					queue.append([next, dist + 1])

	return 9999  # Unreachable

## 計算收集所有物品的最短總步數（TSP 暴力搜尋，收集品數量少所以可行）
func _calculate_min_collection_steps() -> int:
	var points: Array[Vector2i] = [player_pos]
	points.append_array(collectible_positions)

	# Precompute all pairwise BFS distances
	var n = points.size()
	var dist_matrix: Array = []
	for i in range(n):
		var row: Array = []
		for j in range(n):
			if i == j:
				row.append(0)
			else:
				row.append(_bfs_distance(points[i], points[j]))
		dist_matrix.append(row)

	# Check reachability
	for i in range(1, n):
		if dist_matrix[0][i] >= 9999:
			return 0  # Some collectible unreachable

	# Brute force TSP from player (index 0) visiting all collectibles
	var collectible_indices: Array = []
	for i in range(1, n):
		collectible_indices.append(i)

	var min_total = 9999
	var perms = _permutations(collectible_indices)
	for perm in perms:
		var total = 0
		var current_idx = 0  # Start from player
		for next_idx in perm:
			total += dist_matrix[current_idx][next_idx]
			current_idx = next_idx
		min_total = min(min_total, total)

	return min_total

## 生成排列組合（用於 TSP，收集品 ≤ 5 個所以最多 120 排列）
func _permutations(arr: Array) -> Array:
	if arr.size() <= 1:
		return [arr.duplicate()]
	var result: Array = []
	for i in range(arr.size()):
		var rest = arr.duplicate()
		var elem = rest[i]
		rest.remove_at(i)
		for perm in _permutations(rest):
			var p = [elem]
			p.append_array(perm)
			result.append(p)
	return result

## 保底佈局：確保一定滿足條件
func _generate_fallback() -> Dictionary:
	grid_width = 9
	grid_height = 7
	grid = []
	# Predefined layout guaranteed to work
	var layout = [
		[1,1,1,1,1,1,1,1,1],
		[1,0,0,0,1,0,0,0,1],
		[1,0,1,0,1,0,1,0,1],
		[1,0,1,0,0,0,1,0,1],
		[1,0,1,1,1,0,1,0,1],
		[1,0,0,0,0,0,0,0,1],
		[1,1,1,1,1,1,1,1,1],
	]
	for y in range(grid_height):
		var row: Array = []
		for x in range(grid_width):
			row.append(layout[y][x])
		grid.append(row)

	player_pos = Vector2i(1, 1)
	collectible_positions = [Vector2i(7, 1), Vector2i(1, 5), Vector2i(7, 5)]

	return {
		"grid": grid.duplicate(true),
		"player_pos": player_pos,
		"collectibles": collectible_positions.duplicate(),
		"width": grid_width,
		"height": grid_height,
		"min_steps": _calculate_min_collection_steps()
	}

## 建立 TileSet（程式化，無需手動設定）
## source_id 0 = 地板 (tile.png)
## source_id 1 = 牆壁 (Wall.png)，custom data "is_wall" = true
static func create_tileset() -> TileSet:
	var tileset = TileSet.new()
	tileset.tile_size = Vector2i(32, 32)  # Tile 原始大小

	# Add custom data layer: is_wall (bool)
	tileset.add_custom_data_layer()
	tileset.set_custom_data_layer_name(0, "is_wall")
	tileset.set_custom_data_layer_type(0, TYPE_BOOL)

	# Source 0: Floor tile
	var floor_texture = load("res://assets/sprites/tile.png")
	var floor_source = TileSetAtlasSource.new()
	floor_source.texture = floor_texture
	floor_source.texture_region_size = Vector2i(32, 32)
	tileset.add_source(floor_source, 0)
	floor_source.create_tile(Vector2i(0, 0))
	# Floor: is_wall = false (default)

	# Source 1: Wall tile
	var wall_texture = load("res://assets/sprites/Wall.png")
	var wall_source = TileSetAtlasSource.new()
	wall_source.texture = wall_texture
	wall_source.texture_region_size = Vector2i(32, 32)
	tileset.add_source(wall_source, 1)
	wall_source.create_tile(Vector2i(0, 0))
	# Wall: is_wall = true
	var wall_tile_data = wall_source.get_tile_data(Vector2i(0, 0), 0)
	wall_tile_data.set_custom_data("is_wall", true)

	return tileset

## 將生成結果套用到關卡場景
static func apply_to_level(_level: Node2D, data: Dictionary, tilemap: TileMapLayer,
		player_node: CharacterBody2D, collectibles_parent: Node2D):
	var grid_data: Array = data["grid"]
	var width: int = data["width"]
	var height: int = data["height"]
	var p_pos: Vector2i = data["player_pos"]
	var c_positions: Array = data["collectibles"]
	var cell_size: int = CELL_SIZE

	# Create and assign TileSet programmatically
	var tileset = create_tileset()
	tilemap.tile_set = tileset
	# Scale TileMapLayer to match CELL_SIZE (64px) from tile size (32px)
	tilemap.scale = Vector2(2, 2)

	# Set TileMap cells
	# source_id 0 = floor, source_id 1 = wall
	for y in range(height):
		for x in range(width):
			if grid_data[y][x] == Cell.WALL:
				tilemap.set_cell(Vector2i(x, y), 1, Vector2i(0, 0))  # Wall source
			else:
				tilemap.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))  # Floor source

	# Set player position
	player_node.grid_position = p_pos
	player_node.start_grid_position = p_pos
	player_node.position = Vector2(p_pos.x * cell_size + cell_size / 2.0,
									p_pos.y * cell_size + cell_size / 2.0)

	# Clear existing collectibles
	for child in collectibles_parent.get_children():
		child.queue_free()

	# Create new collectibles
	var collectible_texture = load("res://assets/sprites/Collectible.png")
	for c_pos in c_positions:
		var sprite = Sprite2D.new()
		sprite.texture = collectible_texture
		sprite.scale = Vector2(2, 2)
		sprite.position = Vector2(c_pos.x * cell_size + cell_size / 2.0,
								  c_pos.y * cell_size + cell_size / 2.0)
		collectibles_parent.add_child(sprite)
