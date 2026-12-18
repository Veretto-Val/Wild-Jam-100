extends Node2D

var tile_map_layer: TileMapController
var tile_selected: bool
var target_tile: Vector2i
var moving_ui: bool

signal finish_move

func _ready() -> void:
	tile_map_layer = $TileMapLayer
	connect("finish_move", finish_ui)


func finish_ui(confirmed):
	moving_ui = false
	$"Camera2D/Move UI".visible = false
	tile_map_layer.moving_ui = false
	
	if confirmed:
		var cat = $"Camera2D/Move UI/Cats/Amount".curr_count
		var owl = $"Camera2D/Move UI/Owls/Amount".curr_count
		var raccoon = $"Camera2D/Move UI/Raccoons/Amount".curr_count
		var turtle = $"Camera2D/Move UI/Turtles/Amount".curr_count
		var rat = $"Camera2D/Move UI/Rats/Amount".curr_count
		
		
		tile_map_layer.move_troops(tile_map_layer.selected_tile, target_tile,
			cat, owl, raccoon, turtle, rat)
		tile_selected = false
		tile_map_layer.deselect_tile()
	tile_map_layer.hovered_tile = target_tile
	pass




func _input(event: InputEvent) -> void:
	if event.is_released() and event is InputEventMouseButton and not moving_ui:
		if event.button_index == 1:
			
			var pos = get_local_mouse_position()
			var tile: Vector2i = tile_map_layer.local_to_map(pos)
			
			if not tile_selected:
				tile_selected = tile_map_layer.select_tile(tile)
			else:
				if tile_map_layer.get_surrounding_cells(tile_map_layer.selected_tile).has(tile):
					moving_ui = true
					$"Camera2D/Move UI".visible = true
					tile_map_layer.moving_ui = true
					target_tile = tile
					
					## There is 100% a cleaner way to do this. I don't really care
					$"Camera2D/Move UI/Cats/Amount".reset()
					$"Camera2D/Move UI/Cats/Amount".give_data(
						tile_map_layer.get_data(tile_map_layer.selected_tile))
					$"Camera2D/Move UI/Owls/Amount".reset()
					$"Camera2D/Move UI/Owls/Amount".give_data(
						tile_map_layer.get_data(tile_map_layer.selected_tile))
					$"Camera2D/Move UI/Turtles/Amount".reset()
					$"Camera2D/Move UI/Turtles/Amount".give_data(
						tile_map_layer.get_data(tile_map_layer.selected_tile))
					$"Camera2D/Move UI/Raccoons/Amount".reset()
					$"Camera2D/Move UI/Raccoons/Amount".give_data(
						tile_map_layer.get_data(tile_map_layer.selected_tile))
					$"Camera2D/Move UI/Rats/Amount".reset()
					$"Camera2D/Move UI/Rats/Amount".give_data(
						tile_map_layer.get_data(tile_map_layer.selected_tile))
				
			
		if event.button_index == 2:
			tile_map_layer.deselect_tile()
			tile_selected = false
			


func _on_cancel_pressed() -> void:
	emit_signal("finish_move", false)


func _on_confirm_pressed() -> void:
	emit_signal("finish_move", true)
