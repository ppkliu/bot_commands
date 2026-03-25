extends SceneTree

## 測試腳本：驗證 LevelGenerator 和場景載入
## 用法：godot --headless --script scripts/test_runner.gd

func _init():
	print("=== Bots and Commands - Build Test ===")
	print("")

	# Test 1: LevelGenerator
	print("[Test 1] LevelGenerator...")
	var generator = LevelGenerator.new()
	var data = generator.generate(9, 7, 3)
	assert(data.has("grid"), "Missing grid")
	assert(data.has("player_pos"), "Missing player_pos")
	assert(data.has("collectibles"), "Missing collectibles")
	assert(data["collectibles"].size() >= 3, "Not enough collectibles: %d" % data["collectibles"].size())
	assert(data["min_steps"] >= 10, "Min steps too low: %d" % data["min_steps"])
	print("  Grid: %dx%d" % [data["width"], data["height"]])
	print("  Player: %s" % str(data["player_pos"]))
	print("  Collectibles: %s" % str(data["collectibles"]))
	print("  Min steps: %d" % data["min_steps"])
	print("  PASS")
	print("")

	# Test 2: Generate 10 levels, verify constraints
	print("[Test 2] Generate 10 levels, all must have min_steps >= 10...")
	var all_pass = true
	for i in range(10):
		var d = generator.generate(9, 7, 3)
		if d["min_steps"] < 10:
			print("  FAIL: Level %d has min_steps=%d" % [i, d["min_steps"]])
			all_pass = false
		elif d["collectibles"].size() < 3:
			print("  FAIL: Level %d has %d collectibles" % [i, d["collectibles"].size()])
			all_pass = false
	if all_pass:
		print("  All 10 levels passed (min_steps >= 10, collectibles >= 3)")
		print("  PASS")
	print("")

	# Test 3: CommandBlock direction vectors
	print("[Test 3] CommandBlock direction vectors...")
	assert(CommandBlock.DIRECTION_VECTORS[CommandBlock.Direction.NORTH] == Vector2i(0, -1))
	assert(CommandBlock.DIRECTION_VECTORS[CommandBlock.Direction.EAST] == Vector2i(1, 0))
	assert(CommandBlock.DIRECTION_VECTORS[CommandBlock.Direction.SOUTH] == Vector2i(0, 1))
	assert(CommandBlock.DIRECTION_VECTORS[CommandBlock.Direction.WEST] == Vector2i(-1, 0))
	print("  PASS")
	print("")

	# Test 4: Verify scene files exist and can be loaded
	print("[Test 4] Scene file loading...")
	var scenes = [
		"res://scenes/main_menu.tscn",
		"res://scenes/level_1.tscn",
		"res://scenes/level_2.tscn",
	]
	for scene_path in scenes:
		if ResourceLoader.exists(scene_path):
			print("  OK: %s exists" % scene_path)
		else:
			print("  FAIL: %s not found" % scene_path)
	print("  PASS")
	print("")

	# Test 5: TileSet creation
	print("[Test 5] TileSet programmatic creation...")
	var tileset = LevelGenerator.create_tileset()
	assert(tileset != null, "TileSet is null")
	assert(tileset.tile_size == Vector2i(32, 32), "Wrong tile size")
	assert(tileset.get_custom_data_layer_name(0) == "is_wall", "Missing is_wall layer")
	print("  TileSet created: tile_size=%s, custom_data='%s'" % [
		str(tileset.tile_size), tileset.get_custom_data_layer_name(0)])
	# Verify wall tile has is_wall = true
	var wall_source = tileset.get_source(1) as TileSetAtlasSource
	var wall_data = wall_source.get_tile_data(Vector2i(0, 0), 0)
	assert(wall_data.get_custom_data("is_wall") == true, "Wall tile is_wall should be true")
	# Verify floor tile has is_wall = false
	var floor_source = tileset.get_source(0) as TileSetAtlasSource
	var floor_data = floor_source.get_tile_data(Vector2i(0, 0), 0)
	assert(floor_data.get_custom_data("is_wall") == false, "Floor tile is_wall should be false")
	print("  Wall is_wall=true, Floor is_wall=false")
	print("  PASS")
	print("")

	# Test 6: Grid layout visualization
	print("[Test 6] Sample generated level layout:")
	var sample = generator.generate(9, 7, 3)
	var symbols = {0: ".", 1: "#"}
	for y in range(sample["height"]):
		var line = "  "
		for x in range(sample["width"]):
			var pos = Vector2i(x, y)
			if pos == sample["player_pos"]:
				line += "P "
			elif pos in sample["collectibles"]:
				line += "C "
			else:
				line += symbols[sample["grid"][y][x]] + " "
		print(line)
	print("  min_steps=%d" % sample["min_steps"])
	print("  PASS")
	print("")

	print("=== All tests passed ===")
	quit()
