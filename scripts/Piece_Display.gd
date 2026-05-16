extends Node2D

@onready var board = get_parent()

func _draw() -> void:
	for id in Gv.pieces:
		var piece = Gv.pieces[id]
		if not piece.has("coords"):
			continue

		var texture: Texture2D = board.get_piece_texture(piece)
		if texture == null:
			continue

		var center: Vector2 = board.get_tile_draw_center(piece["coords"])
		var texture_size: Vector2 = texture.get_size()
		var draw_size: Vector2 = board.get_piece_draw_size(piece)

		if texture_size.x > 0 and texture_size.y > 0:
			var scale_factor: float = min(draw_size.x / texture_size.x, draw_size.y / texture_size.y)
			draw_size = texture_size * scale_factor

		draw_texture_rect(texture, Rect2(center - draw_size / 2.0, draw_size), false)
