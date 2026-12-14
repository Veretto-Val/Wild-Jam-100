extends TileMapLayer

var hovered_tile: Vector2i

func _use_tile_data_runtime_update(coords: Vector2i) -> bool:
	return true

func _tile_data_runtime_update(coords: Vector2i, tile_data: TileData) -> void:
	if coords == hovered_tile:
		tile_data.z_index = 1
		tile_data.texture_origin += Vector2i(0, 3)


func _process(delta: float) -> void:
	var pos = get_local_mouse_position()
	hovered_tile = local_to_map(pos)
	notify_runtime_tile_data_update()
