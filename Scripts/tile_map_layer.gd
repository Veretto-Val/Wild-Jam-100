class_name TileMapController extends TileMapLayer

var hovered_tile: Vector2i
var selected_tile: Vector2i
var last_tile: Vector2i


var theme: Theme

class CustomTileData:
	enum Owner {
		CATS,
		DOGS,
		NOBODY,
	}
	
	enum Habitat {
		NONE,
		CAT,
		OWL,
		RACCOON,
		TURTLE,
		RAT,
		DOG,
	}
	
	var current_owner: Owner
	var cat_count: int
	var owl_count: int
	var raccoon_count: int
	var turtle_count: int
	var rat_count: int
	var food_tile: bool
	var habitat_type: Habitat
	var vbox: VBoxContainer
	
	
	
	
	func _init():
		current_owner = Owner.NOBODY
		cat_count = 0
		owl_count = 0
		raccoon_count = 0
		turtle_count = 0
		rat_count = 0
		food_tile = false
		habitat_type = Habitat.NONE



var cat_img_resource: Texture2D






## Cell coords as key, TileData class as value
var tile_data_dictionary: Dictionary[Vector2i, CustomTileData]




func _ready():
	theme = Theme.new()
	theme.set_font_size("Font Size", "Label", 8)
	
	cat_img_resource = load("res://Assets/Map_Cat_Temp.png")
	for i in get_used_cells():
		set_data(i, CustomTileData.new())
		if i == Vector2i(0, 0):
			var a: CustomTileData = get_data(i)
			a.cat_count = 1
			a.current_owner = CustomTileData.Owner.CATS
		
		if i == Vector2i(2, 2):
			var a: CustomTileData = get_data(i)
			a.cat_count = 1
			a.current_owner = CustomTileData.Owner.CATS
		
		tile_UI_update(i, false)


func tile_UI_update(coords: Vector2i, elevate: bool):
	if get_data(coords).vbox != null:
		get_data(coords).vbox.queue_free()
	
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.size = Vector2(32, 48)
	vbox.scale = Vector2(0.25, 0.25)
	
	get_data(coords).vbox = vbox
	
	if get_data(coords).cat_count > 0:
		
		
		var img: TextureRect = TextureRect.new()
		img.set_texture(cat_img_resource)
		img.expand_mode = TextureRect.EXPAND_FIT_HEIGHT
		
		var label: Label = Label.new()
		label.text = str(get_data(coords).cat_count)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		label.theme = theme
		
		
		
		vbox.add_child(img)
		vbox.add_child(label)
		
		
		var offset: Vector2
		if elevate:
			offset = Vector2(4, 9.7)
			vbox.z_index = 2
		else:
			offset = Vector2(4, 6.7)
			vbox.z_index = 0
			
		vbox.position = map_to_local(coords) - offset
		add_child(vbox)


func set_data(key: Vector2i, data: CustomTileData):
	tile_data_dictionary.set(key, data)


func get_data(key: Vector2i):
	return tile_data_dictionary.get(key)


func select_tile(tile: Vector2i) -> bool:
	var data: CustomTileData = get_data(tile)
	if (data.current_owner == CustomTileData.Owner.CATS and 
			data.cat_count > 0):
		selected_tile = tile
		set_cell(tile, 0, Vector2i(1, 0))
		print("Selected!")
		return true
		
	return false


func deselect_tile():
	if selected_tile != null and selected_tile != Vector2i(-99, -99):
		set_cell(selected_tile, 0, Vector2i(0, 0))
		selected_tile = Vector2i(-99, -99)


func move_troops(old_tile, new_tile, cats, owls, raccoons, turtles, rats):
	if fight:
		var data: CustomTileData = get_data(old_tile)
		data.cat_count -= cats
		data.owl_count -= owls
		data.raccoon_count -= raccoons
		data.turtle_count -= turtles
		data.rat_count -= rats
		tile_UI_update(old_tile, false)
		
		data = get_data(new_tile)
		data.cat_count += cats
		data.owl_count += owls
		data.raccoon_count += raccoons
		data.turtle_count += turtles
		data.rat_count += rats
		data.current_owner = CustomTileData.Owner.CATS
		tile_UI_update(new_tile, false)
		


func fight(cats, owls, raccoons, turtles, rats, target_tile):
	return true


## Tells the sysmem to update the current selected and 
## previously selected tile
func _use_tile_data_runtime_update(coords: Vector2i) -> bool:
	return coords == hovered_tile or coords == last_tile

## Lifts the tile up a little. Also resets the last tile that was lifted
func _tile_data_runtime_update(coords: Vector2i, tile_data: TileData) -> void:
	if coords == hovered_tile:
		tile_data.z_index = 1
		tile_data.texture_origin += Vector2i(0, 3)
		tile_UI_update(coords, true)
	else:
		tile_UI_update(coords, false)


func _process(delta: float) -> void:
	var pos = get_local_mouse_position()
	last_tile = hovered_tile
	hovered_tile = local_to_map(pos)
	notify_runtime_tile_data_update()
