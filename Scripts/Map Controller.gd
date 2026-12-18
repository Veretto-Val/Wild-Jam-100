extends Node2D

var tile_map_layer: TileMapController
var tile_selected: bool

func _ready() -> void:
	tile_map_layer = $TileMapLayer



func _input(event: InputEvent) -> void:
	if event.is_released() and event is InputEventMouseButton:
		if event.button_index == 1:
			
			var pos = get_local_mouse_position()
			var tile: Vector2i = tile_map_layer.local_to_map(pos)
			
			if not tile_selected:
				tile_selected = tile_map_layer.select_tile(tile)
			else:
				tile_map_layer.move_troops(tile_map_layer.selected_tile, tile,
					1, 0, 0, 0, 0)
				tile_selected = false
				tile_map_layer.deselect_tile()
			
		if event.button_index == 2:
			tile_map_layer.deselect_tile()
			tile_selected = false
