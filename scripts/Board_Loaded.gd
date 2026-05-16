extends TileMapLayer

@export var default_piece_texture: Texture2D = preload("res://assets/stone.png")
const STONE = preload("res://assets/stone.png")
const STONE_FlP = preload("res://assets/stone_flp.png")
@export var piece_draw_size: Vector2 = Vector2(396, 1596)
@export var tile_visual_center_offset: Vector2 = Vector2(0, 75)
@export var camera_fit_padding: float = 0.82

@onready var pieces_layer: Node2D = $Pieces
@onready var camera: Camera2D = $Camera2D

@export var players: Dictionary = {1:[STONE],2:[STONE_FlP]}

@export var Side = 1 ## current player's turn

var game_started: bool = false
var board_tiles: Array[Vector2i] = []

func _ready() -> void:
	pieces_layer.z_index = 1
	camera.make_current()
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	
	
func start_game(size):
	clear()
	Gv.pieces.clear()
	board_tiles.clear()
	generate_random_board(size)
	game_started = true
	update_piece_display()
	fit_camera_to_board()
	
func quit_to_main_menu() -> void:
	clear()
	Gv.pieces.clear()
	board_tiles.clear()
	game_started = false
	Side = 1
	update_piece_display()
	camera.position = Vector2.ZERO
	camera.zoom = Vector2.ONE
	

func generate_random_board(size):
	var init: = Vector2i(0,0)
	var all_tiles: Array[Vector2i] = []
	var outer_tiles: Array[Vector2i] = [init]
	var future_tiles: Array[Vector2i] = []
	for loop in range(size):
		for tile in outer_tiles:
			for neighbor in get_surrounding_cells(tile):
				if neighbor not in outer_tiles and neighbor not in all_tiles and neighbor not in future_tiles:
					future_tiles.append(neighbor)
		for tile in outer_tiles:
			all_tiles.append(tile)
		outer_tiles.clear()
		for tile in future_tiles:
			outer_tiles.append(tile)
		future_tiles.clear()

	for tile in outer_tiles:
		all_tiles.append(tile)
	outer_tiles.clear()
	
	for tile in all_tiles:
		fill_with_random_tile(tile)
	board_tiles = all_tiles
	
func fill_with_random_tile(tile):
	var random_tile = randi_range(0,4)
	set_cell(tile,0,Vector2i(random_tile,0))
	
func place_piece(id, tile):
	Gv.pieces[id]["coords"] = tile
	update_piece_display()

func update_piece_display():
	pieces_layer.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not game_started:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var tile: Vector2i = get_tile_at_global_position(get_global_mouse_position())
		if get_cell_source_id(tile) == -1:
			return
		if has_piece_at_tile(tile):
			return
		place_piece(create_piece_for_current_side(), tile)
	elif event is InputEventKey and event.keycode == KEY_E and event.pressed and not event.echo:
		advance_side()

func has_piece_at_tile(tile: Vector2i) -> bool:
	for id in Gv.pieces:
		var piece = Gv.pieces[id]
		if piece.get("coords") == tile:
			return true
	return false

func create_piece_for_current_side():
	var id = create_piece()
	apply_player_piece_attributes(id, Side)
	return id

func apply_player_piece_attributes(id, side):
	Gv.pieces[id]["side"] = side

	var player = players.get(side)
	if player is Array and not player.is_empty():
		Gv.pieces[id]["texture"] = player[0]
	elif player is Dictionary:
		for attribute in player:
			Gv.pieces[id][attribute] = player[attribute]

func advance_side() -> void:
	var sides: Array = players.keys()
	if sides.is_empty():
		return

	sides.sort()
	var side_index: int = sides.find(Side)
	if side_index == -1 or side_index == sides.size() - 1:
		Side = sides[0]
	else:
		Side = sides[side_index + 1]

func fit_camera_to_board() -> void:
	if board_tiles.is_empty():
		camera.position = Vector2.ZERO
		camera.zoom = Vector2.ONE
		return

	var board_rect: Rect2 = Rect2(get_tile_draw_center(board_tiles[0]), Vector2.ZERO)
	for tile in board_tiles:
		board_rect = board_rect.expand(get_tile_draw_center(tile))

	var tile_size: Vector2 = Vector2(tile_set.tile_size) if tile_set != null else Vector2(385, 331)
	board_rect = board_rect.grow(max(tile_size.x, tile_size.y))
	camera.position = board_rect.get_center()

	var viewport_size: Vector2 = get_viewport_rect().size
	if viewport_size.x <= 0 or viewport_size.y <= 0 or board_rect.size.x <= 0 or board_rect.size.y <= 0:
		return

	var fit_zoom: float = min(viewport_size.x / board_rect.size.x, viewport_size.y / board_rect.size.y)
	fit_zoom = clamp(fit_zoom * camera_fit_padding, 0.05, 3.0)
	camera.zoom = Vector2(fit_zoom, fit_zoom)

func _on_viewport_size_changed() -> void:
	if game_started:
		fit_camera_to_board()

func get_tile_draw_center(tile: Vector2i) -> Vector2:
	return map_to_local(tile) + tile_visual_center_offset

func get_tile_at_global_position(global_position: Vector2) -> Vector2i:
	var local_position: Vector2 = to_local(global_position)
	var nearest_tile: Vector2i = local_to_map(local_position - tile_visual_center_offset)
	var nearest_distance: float = INF

	for tile in get_tile_pick_candidates(nearest_tile):
		if get_cell_source_id(tile) == -1:
			continue

		var distance: float = local_position.distance_squared_to(get_tile_draw_center(tile))
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_tile = tile

	return nearest_tile

func get_tile_pick_candidates(tile: Vector2i) -> Array[Vector2i]:
	var candidates: Array[Vector2i] = [tile]
	for neighbor in get_surrounding_cells(tile):
		candidates.append(neighbor)
	return candidates

func get_piece_texture(piece: Dictionary) -> Texture2D:
	var texture = piece.get("texture", default_piece_texture)
	if texture is Texture2D:
		return texture
	if texture is String:
		var loaded_texture = load(texture)
		if loaded_texture is Texture2D:
			return loaded_texture
	return default_piece_texture

func get_piece_draw_size(piece: Dictionary) -> Vector2:
	var draw_size = piece.get("draw_size", piece_draw_size)
	if draw_size is Vector2:
		return draw_size
	return piece_draw_size

func create_piece():
	var pieces = Gv.pieces
	var id = first_blank_in_dict(pieces)
	Gv.pieces[id] = {}
	return id
	
func first_blank_in_dict(dict):
	var i = 0
	while dict.has(i):
		i += 1
	return i
	
